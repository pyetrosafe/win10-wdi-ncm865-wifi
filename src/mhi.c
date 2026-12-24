#include "mhi.h"

// Read a fixed set of boot registers; no user-supplied offsets. Both BHI and
// BHIe offsets are relative to BAR0, not to each other.
_IRQL_requires_(PASSIVE_LEVEL)
NDIS_STATUS NcmReadTransferState(NDIS_HANDLE adapter, NcmTransferState *state)
{
    PHYSICAL_ADDRESS base;
    ULONGLONG length;
    PUCHAR bar;
    SIZE_T mapped;
    NcmTransferState result;
    NDIS_STATUS status = NcmLocateBar0(adapter, &base, &length);
    RtlZeroMemory(state, sizeof(*state));
    if (status != NDIS_STATUS_SUCCESS)
        return status;
    // The direct register aperture includes the boot registers on WCN7850.
    mapped = (SIZE_T)min(length, PAGE_SIZE);
    if (mapped < 0x4c)
        return NDIS_STATUS_RESOURCE_CONFLICT;
    bar = MmMapIoSpaceEx(base, mapped, PAGE_READONLY | PAGE_NOCACHE);
    if (!bar)
        return NDIS_STATUS_RESOURCES;
    result.bhiOffset = READ_REGISTER_ULONG((PULONG)(bar + 0x28));
    result.bhieVectorLow = READ_REGISTER_ULONG((PULONG)(bar + 0x2c));
    if (!result.bhiOffset || ((result.bhiOffset) & 3) ||
        result.bhiOffset > mapped - 0x30) {
        status = NDIS_STATUS_DEVICE_FAILED;
    } else {
        result.mhiStatus = READ_REGISTER_ULONG((PULONG)(bar + 0x48));
        result.executionEnvironment = READ_REGISTER_ULONG((PULONG)(bar + result.bhiOffset + 0x28));
        result.bhiStatus = READ_REGISTER_ULONG((PULONG)(bar + result.bhiOffset + 0x2c));
        result.bhieVectorDoorbell = READ_REGISTER_ULONG((PULONG)(bar + result.bhiOffset + 0x160));
        if (result.mhiStatus == MAXULONG || result.executionEnvironment == MAXULONG ||
            result.bhiStatus == MAXULONG || result.bhieVectorDoorbell == MAXULONG)
            status = NDIS_STATUS_DEVICE_FAILED;
        else
            *state = result;
    }
    MmUnmapIoSpace(bar, mapped);
    return status;
}

static NTSTATUS NcmWaitSocResetClear(PULONG reg, volatile LONG *removed,
                                     PULONG value)
{
    // Reads can return all ones while PCIe recovers from the reset pulse.
    const ULONG intervalUs = 10000;
    const ULONGLONG timeout = 500ULL * 10000;
    ULONGLONG started = KeQueryInterruptTime();

    for (;;) {
        if (InterlockedCompareExchange(removed, 0, 0))
            return STATUS_DEVICE_REMOVED;
        *value = READ_REGISTER_ULONG(reg);
        if (*value != MAXULONG && !(*value & 1u))
            return STATUS_SUCCESS;
        if (KeQueryInterruptTime() - started >= timeout)
            return *value == MAXULONG ? STATUS_DEVICE_NOT_CONNECTED : STATUS_IO_TIMEOUT;
        NdisMSleep(intervalUs);
    }
}

_IRQL_requires_(PASSIVE_LEVEL)
NDIS_STATUS NcmPulseSocReset(NDIS_HANDLE adapter, volatile LONG *removed,
                             PULONG before, PULONG after)
{
    const ULONG offset = 0x3008;
    PHYSICAL_ADDRESS address;
    ULONGLONG length;
    PULONG reg;
    NDIS_STATUS status;

    *before = *after = MAXULONG;
    if (InterlockedCompareExchange(removed, 0, 0))
        return (NDIS_STATUS)STATUS_DEVICE_REMOVED;
    status = NcmLocateBar0(adapter, &address, &length);
    if (status != NDIS_STATUS_SUCCESS)
        return status;
    if (length < offset + sizeof(ULONG))
        return NDIS_STATUS_RESOURCE_CONFLICT;
    address.QuadPart += offset;
    reg = MmMapIoSpaceEx(address, sizeof(ULONG), PAGE_READWRITE | PAGE_NOCACHE);
    if (!reg)
        return NDIS_STATUS_RESOURCES;
    status = (NDIS_STATUS)NcmWaitSocResetClear(reg, removed, before);
    if (status == NDIS_STATUS_SUCCESS && InterlockedCompareExchange(removed, 0, 0))
        status = (NDIS_STATUS)STATUS_DEVICE_REMOVED;
    if (status == NDIS_STATUS_SUCCESS) {
        WRITE_REGISTER_ULONG(reg, *before | 1u);
        (void)READ_REGISTER_ULONG(reg); // Drain the posted host write before timing.
        NdisMSleep(10000);
        if (InterlockedCompareExchange(removed, 0, 0)) {
            status = (NDIS_STATUS)STATUS_DEVICE_REMOVED;
        } else {
            WRITE_REGISTER_ULONG(reg, *before & ~1u);
            (void)READ_REGISTER_ULONG(reg);
            NdisMSleep(10000);
            status = (NDIS_STATUS)NcmWaitSocResetClear(reg, removed, after);
        }
    }
    MmUnmapIoSpace(reg, sizeof(ULONG));
    return status;
}

enum {
    MhiBhiOffset = 0x28,
    MhiHardwareVersion = 0x224,
    BhiExecutionEnvironment = 0x28
};

_IRQL_requires_(PASSIVE_LEVEL)
NDIS_STATUS
NcmReadBootState(NDIS_HANDLE adapter, NcmBootState *state)
{
    PHYSICAL_ADDRESS bar, registerAddress;
    ULONGLONG length, executionOffset;
    ULONG bhiOffset, version, environment;
    PUCHAR header;
    PULONG executionRegister;
    NDIS_STATUS status;
    const SIZE_T headerBytes = MhiHardwareVersion + sizeof(ULONG);

    RtlZeroMemory(state, sizeof(*state));
    status = NcmLocateBar0(adapter, &bar, &length);
    if (status != NDIS_STATUS_SUCCESS) {
        return status;
    }
    if (length < headerBytes) {
        return NDIS_STATUS_RESOURCE_CONFLICT;
    }

    // NcmLocateBar0 returns the translated CPU physical address.
    header = MmMapIoSpaceEx(bar, headerBytes, PAGE_READONLY | PAGE_NOCACHE);
    if (!header) {
        return NDIS_STATUS_RESOURCES;
    }
    bhiOffset = READ_REGISTER_ULONG((PULONG)(header + MhiBhiOffset));
    version = READ_REGISTER_ULONG((PULONG)(header + MhiHardwareVersion));
    MmUnmapIoSpace(header, headerBytes);

    executionOffset = (ULONGLONG)bhiOffset + BhiExecutionEnvironment;
    if (bhiOffset == 0 || (bhiOffset & 3) || version == MAXULONG ||
        executionOffset > length - sizeof(ULONG)) {
        return NDIS_STATUS_DEVICE_FAILED;
    }
    registerAddress.QuadPart = (ULONGLONG)bar.QuadPart + executionOffset;
    executionRegister = MmMapIoSpaceEx(registerAddress, sizeof(ULONG),
                                       PAGE_READONLY | PAGE_NOCACHE);
    if (!executionRegister) {
        return NDIS_STATUS_RESOURCES;
    }
    environment = READ_REGISTER_ULONG(executionRegister);
    MmUnmapIoSpace(executionRegister, sizeof(ULONG));
    if (environment == MAXULONG) {
        return NDIS_STATUS_DEVICE_FAILED;
    }
    state->bhiOffset = bhiOffset;
    state->majorVersion = (UCHAR)(version >> 8);
    state->minorVersion = (UCHAR)version;
    state->executionEnvironment = environment;
    return NDIS_STATUS_SUCCESS;
}
