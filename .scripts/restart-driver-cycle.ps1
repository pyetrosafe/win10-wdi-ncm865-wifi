[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$handoffChanges = git -C $projectPath status --porcelain -- PORT.md
if ($LASTEXITCODE -ne 0 -or $handoffChanges) {
    throw 'Registre e faça o commit local do handoff em PORT.md antes de reiniciar.'
}

$commitTime = git -C $projectPath log -1 --format=%ct -- PORT.md
if ($LASTEXITCODE -ne 0 -or !$commitTime -or
    [DateTimeOffset]::FromUnixTimeSeconds([long]$commitTime).UtcDateTime -lt $boot.ToUniversalTime()) {
    throw 'O handoff de PORT.md precisa de um commit deste boot antes de reiniciar.'
}

function Find-CodexOwner($process, [hashtable]$processes) {
    while ($process) {
        if ($process.Name -eq 'codex.exe') {
            return $process.ProcessId
        }
        $parent = $processes[[int]$process.ParentProcessId]
        # A parent PID may have been reused after its original process exited.
        if (!$parent -or $parent.CreationDate -ge $process.CreationDate) {
            return
        }
        $process = $parent
    }
}

if ($PSCmdlet.ShouldProcess('Windows', 'Agendar reinício em 30 segundos')) {
    $processes = @{}
    Get-CimInstance Win32_Process | ForEach-Object {
        $processes[[int]$_.ProcessId] = $_
    }
    $active = @($processes.Values | Where-Object {
        $_.ProcessId -ne $PID -and
        $_.CommandLine -match 'pyghidra_mcp|ghidra_mcp_shim'
    })
    if ($active.Count -gt 0) {
        $currentCli = Find-CodexOwner $processes[$PID] $processes
        $own = @($active | Where-Object {
            $currentCli -and (Find-CodexOwner $_ $processes) -eq $currentCli
        }).Count
        $external = $active.Count - $own
        $message = "Reinício bloqueado pelo Ghidra MCP. Processos deste CLI do Codex: $own. Processos externos ou de origem não confirmada: $external."
        if ($own -gt 0) {
            $message += ' Saia deste CLI com /exit para o MCP encerrar normalmente.'
        }
        if ($external -gt 0) {
            $message += ' Aguarde também o encerramento normal dos processos externos.'
        }
        throw $message
    }

    & (Join-Path $env:SystemRoot 'System32\shutdown.exe') /r /t 30
    if ($LASTEXITCODE -ne 0) {
        throw "O Windows recusou o agendamento do reinício (código $LASTEXITCODE)."
    }
}
