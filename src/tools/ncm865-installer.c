#include <windows.h>
#include <shellapi.h>
#include <wchar.h>

int WINAPI wWinMain(HINSTANCE instance, HINSTANCE previous, LPWSTR commandLine, int show)
{
    wchar_t directory[MAX_PATH], path[MAX_PATH], pnputil[MAX_PATH], arguments[MAX_PATH + 40];
    const wchar_t *files[] = {L"ncm865-diag.inf", L"ncm865-diag.sys", L"ncm865-diag.cat",
        L"wlanfw20.mbn", L"regdb.bin", L"bdwlan_wcn785x_2p0_ncm865.elf", L"phy_ucode20.elf"};
    const wchar_t *title = L"NCM865 Wi-Fi Driver Installer";
    SHELLEXECUTEINFOW process = {0};
    DWORD result = 1;
    UINT length;
    wchar_t *separator;
    size_t i;

    (void)instance;
    (void)previous;
    (void)commandLine;
    (void)show;

    length = GetModuleFileNameW(NULL, directory, ARRAYSIZE(directory));
    if (!length || length >= ARRAYSIZE(directory))
        return 1;
    separator = wcsrchr(directory, L'\\');
    if (!separator)
        return 1;
    *separator = L'\0';
    for (i = 0; i < ARRAYSIZE(files); ++i) {
        DWORD attributes;
        if (swprintf_s(path, ARRAYSIZE(path), L"%s\\%s", directory, files[i]) < 0)
            return 1;
        attributes = GetFileAttributesW(path);
        if (attributes == INVALID_FILE_ATTRIBUTES || (attributes & FILE_ATTRIBUTE_DIRECTORY)) {
            MessageBoxW(NULL, L"Extract all files from the ZIP before running the installer.",
                        title, MB_OK | MB_ICONERROR);
            return 2;
        }
    }

    length = GetSystemDirectoryW(pnputil, ARRAYSIZE(pnputil));
    if (!length || length >= ARRAYSIZE(pnputil) ||
        wcscat_s(pnputil, ARRAYSIZE(pnputil), L"\\pnputil.exe") ||
        swprintf_s(arguments, ARRAYSIZE(arguments), L"/add-driver \"%s\\ncm865-diag.inf\" /install",
                   directory) < 0)
        return 1;

    process.cbSize = sizeof(process);
    process.fMask = SEE_MASK_NOCLOSEPROCESS | SEE_MASK_NOASYNC;
    process.lpVerb = L"runas";
    process.lpFile = pnputil;
    process.lpParameters = arguments;
    process.nShow = SW_HIDE;
    if (ShellExecuteExW(&process) && process.hProcess) {
        if (WaitForSingleObject(process.hProcess, INFINITE) == WAIT_OBJECT_0)
            GetExitCodeProcess(process.hProcess, &result);
        CloseHandle(process.hProcess);
    } else {
        result = GetLastError();
    }
    if (result == ERROR_SUCCESS || result == ERROR_SUCCESS_REBOOT_REQUIRED) {
        MessageBoxW(NULL, result == ERROR_SUCCESS_REBOOT_REQUIRED
            ? L"Windows accepted the driver package. Restart Windows to finish."
            : L"Windows accepted the driver package. Check Device Manager for the active driver version.",
            title, MB_OK | MB_ICONINFORMATION);
    } else {
        wchar_t message[200];
        swprintf_s(message, ARRAYSIZE(message), L"Windows could not install the driver package (error %lu).",
                   result);
        MessageBoxW(NULL, message, title, MB_OK | MB_ICONERROR);
    }
    return (int)result;
}
