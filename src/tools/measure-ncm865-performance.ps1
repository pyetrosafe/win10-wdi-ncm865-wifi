[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateRange(1, 2147483647)][int]$ReferenceInterfaceIndex,
    [ValidateSet('Firefox', 'Cfbench')][string]$Tool = 'Firefox',
    [ValidateRange(1, 20)][int]$Rounds = 3,
    [string]$CfbenchPath = (Join-Path $env:LOCALAPPDATA 'Ncm865Bench\cfbench-v0.4.0\cfbench.exe'),
    [string]$SeleniumPath
)

$ErrorActionPreference = 'Stop'
$device = @(Get-PnpDevice -PresentOnly -ErrorAction Stop |
    Where-Object { $_.InstanceId -like 'PCI\VEN_17CB&DEV_1107*' -and $_.Status -eq 'OK' })
if ($device.Count -ne 1) { throw 'Expected one healthy NCM865 PCIe device.' }
$wifi = Get-CimInstance Win32_NetworkAdapter -ErrorAction Stop |
    Where-Object PNPDeviceID -eq $device[0].InstanceId | Select-Object -First 1
$targets = @([int]$wifi.InterfaceIndex, $ReferenceInterfaceIndex)
if (!$wifi.InterfaceIndex -or $targets[0] -eq $targets[1]) {
    throw 'Specify an active reference interface other than the NCM865.'
}

$routes = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -PolicyStore ActiveStore)
$interfaces = @(Get-NetIPInterface -AddressFamily IPv4 -PolicyStore ActiveStore |
    Where-Object { $_.ConnectionState -eq 'Connected' -and $_.InterfaceIndex -in $routes.InterfaceIndex })
foreach ($target in $targets) {
    if ($target -notin $interfaces.InterfaceIndex) {
        throw "Interface $target needs an active IPv4 default route."
    }
}

$runner = Join-Path $PSScriptRoot 'measure-ncm865-performance.py'
$python = Get-Command python -CommandType Application | Select-Object -First 1
$arguments = @($runner, '--rounds', $Rounds)
if ($Tool -eq 'Cfbench') {
    $arguments += @('--cfbench', (Resolve-Path -LiteralPath $CfbenchPath).Path)
}
$savedPythonPath = $env:PYTHONPATH
$failure = $false
try {
    if ($Tool -eq 'Firefox' -and $SeleniumPath) {
        $selenium = (Resolve-Path -LiteralPath $SeleniumPath).Path
        $env:PYTHONPATH = (@($selenium, $savedPythonPath) | Where-Object { $_ }) -join ';'
    }
    foreach ($target in $targets) {
        foreach ($interface in $interfaces) {
            $metric = if ($interface.InterfaceIndex -eq $target) { 1 } else { 5000 }
            Set-NetIPInterface -InterfaceIndex $interface.InterfaceIndex -AddressFamily IPv4 -PolicyStore ActiveStore `
                -AutomaticMetric Disabled -InterfaceMetric $metric
        }
        & $python.Source @arguments --interface-index $target
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Interface $target did not produce $Rounds valid rounds."
            $failure = $true
        }
    }
} finally {
    $env:PYTHONPATH = $savedPythonPath
    foreach ($interface in $interfaces) {
        $restore = @{
            InterfaceIndex = $interface.InterfaceIndex
            AddressFamily = 'IPv4'
            PolicyStore = 'ActiveStore'
            AutomaticMetric = $interface.AutomaticMetric
            ErrorAction = 'Continue'
        }
        if ($interface.AutomaticMetric -eq 'Disabled') { $restore.InterfaceMetric = $interface.InterfaceMetric }
        Set-NetIPInterface @restore
    }
}
if ($failure) { exit 2 }
