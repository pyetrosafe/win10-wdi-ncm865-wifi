param([string]$SessionId)

# Os arquivos do projeto ficam um nível acima de .scripts.
$ProjectPath = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $ProjectPath -ErrorAction Stop
$FinishedPath = Join-Path $ProjectPath 'FINISHED.md'
$LastMessagePath = Join-Path $ProjectPath 'last-message-codex-exec.txt'
$BlockedLine = 'O trabalho depende de uma etapa externa.'
$RestartLine = 'Reiniciando para o ciclo seguinte.'

# Impede o Windows de suspender enquanto o script roda
if (-not (Test-Path -LiteralPath $FinishedPath -PathType Leaf)) {
    if (-not $SessionId) {
        $sessionFile = Join-Path $PSScriptRoot 'codex-session.local'
        if (Test-Path -LiteralPath $sessionFile -PathType Leaf) {
            $SessionId = (Get-Content -LiteralPath $sessionFile -Raw).Trim()
        }
    }
    $parsedSession = [guid]::Empty
    if (-not [guid]::TryParse($SessionId, [ref]$parsedSession)) {
        throw 'Informe -SessionId ou salve um ID de sessao em .scripts/codex-session.local.'
    }
    $codexCommand = Get-Command codex.cmd, codex -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $codexCommand) {
        throw 'Codex CLI não encontrado no PATH da conta da tarefa.'
    }
    powercfg /change standby-timeout-ac 0
}

function Wait-ForInternet {
    param (
        [int]$RetryIntervalSeconds = 10
    )

    $attempts = 0
    while ($true) {
        # Testa conexão real via TCP/443
        $connected = (Test-NetConnection -ComputerName "openai.com" -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue) -or
                     (Test-NetConnection -ComputerName "1.1.1.1" -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue)

        if ($connected) {
            return $true
        }

        $attempts++
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sem rede (verifique o Vínculo USB no Poco X3 Pro). Tentando em ${RetryIntervalSeconds}s..." -ForegroundColor Red

        # Se passar de ~1 minuto sem internet (6 tentativas), emite um bipe para avisar você
        if ($attempts -ge 6) {
            [console]::beep(800, 400)
        }

        # Se passar de ~5 minutos, encerra o Processo
        if ($attempts -ge 30) {
            return $false
        }

        Start-Sleep -Seconds $RetryIntervalSeconds
    }
}

function Get-BootState {
    try {
        $boot = (Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime
        $devices = @(Get-PnpDevice -PresentOnly -ErrorAction Stop |
            Where-Object InstanceId -like 'PCI\VEN_17CB&DEV_1107&SUBSYS_E0F7105B*')
        $summary = @(
            "Último boot: $($boot.ToString('o'))."
            "Endpoints PCIe NCM865 presentes: $($devices.Count)."
        )
        foreach ($device in $devices) {
            $properties = Get-PnpDeviceProperty -InstanceId $device.InstanceId -ErrorAction Stop `
                -KeyName 'DEVPKEY_Device_ProblemCode','DEVPKEY_Device_DriverVersion'
            $problem = ($properties | Where-Object KeyName -eq 'DEVPKEY_Device_ProblemCode').Data
            $version = ($properties | Where-Object KeyName -eq 'DEVPKEY_Device_DriverVersion').Data
            $summary += "NCM865: Código PnP $problem, versão $version."
        }
        return $summary -join ' '
    } catch {
        return 'A coleta inicial de PnP falhou. Verifique presença PCIe, Código PnP e versão diretamente.'
    }
}

$errors = 0
$followUp = $false
while (-not (Test-Path -LiteralPath $FinishedPath -PathType Leaf)) {

    # Aguarda a rede antes de chamar o Codex
    if (-not (Wait-ForInternet -RetryIntervalSeconds 10)) {
        exit 1
    }

    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Rede OK! Iniciando/retomando ciclo do Codex..." -ForegroundColor Cyan

    if (Test-Path -LiteralPath $LastMessagePath -PathType Leaf) {
        Remove-Item -LiteralPath $LastMessagePath -ErrorAction Stop
    }

    $bootState = Get-BootState
    Write-Host $bootState
    $prompt = @(
        'Continue executando as tarefas pendentes de PLAN.md conforme AGENTS.md e .codex/WORKFLOW.md.'
        "Estado coletado pela automação: $bootState"
        'Siga da coleta até a próxima ação autorizada. Se o endpoint estiver presente com erro de PnP, leia as métricas de abertura do driver e diagnostique a falha antes de avaliar a WLAN.'
        'Se o plano exigir um reinício, registre o handoff e use .scripts/restart-driver-cycle.ps1 conforme o fluxo. Se um comando falhar, corrija e retome a etapa. Se houver dependência externa comprovada, registre-a em PORT.md, diga na resposta o que o usuário precisa fazer e use a linha de encerramento exata do fluxo.'
    ) -join ' '
    if ($followUp) {
        $prompt += ' O último turno terminou com o plano em aberto sem indicar o reinício ou uma dependência externa. Retome a partir do diagnóstico anterior e execute a próxima ação autorizada, ou registre o bloqueio concreto.'
    }
    $checkpoint = git log -1 --format=%H -- PORT.md PLAN.md src
    if ($LASTEXITCODE -ne 0) { $checkpoint = $null }
    # Como você está compilando/instalando driver, note o uso de danger-full-access se o Codex precisar rodar pnputil/devcon
    # Toda saída, pensamento, comandos, etc, incluindo erro, vão para saída 2
    # O próprio subprocesso não pode abrir o Ghidra e bloquear o reinício.
    & $codexCommand exec --dangerously-bypass-approvals-and-sandbox `
        -c 'mcp_servers.ghidra.enabled=false' resume $SessionId `
        --output-last-message $LastMessagePath `
        $prompt
        # 1>$null  2>output.log

    if ($LASTEXITCODE -ne 0) {
        $errors++

        if ($errors -ge 5) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Codex encerrou com erro 5x (código $LASTEXITCODE). Processo encerrado..." -ForegroundColor Yellow
            exit $LASTEXITCODE
        }

        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Codex encerrou com erro (código $LASTEXITCODE). Aguardando 30s antes de retomar..." -ForegroundColor Yellow
        Start-Sleep -Seconds 30
    } else {
        $errors = 0
        if (Test-Path -LiteralPath $FinishedPath -PathType Leaf) {
            break
        }

        if (Test-Path -LiteralPath $LastMessagePath -PathType Leaf) {
            $lastMessage = Get-Content -Encoding utf8 -LiteralPath $LastMessagePath
            $lastLine = $lastMessage |
                Where-Object { $_.Trim() } | Select-Object -Last 1

            if ($lastLine -and $lastLine.Trim() -ceq $BlockedLine) {
                $hasConsole = [Environment]::UserInteractive -and
                    ![Console]::IsInputRedirected -and ![Console]::IsOutputRedirected
                if ($hasConsole) {
                    Clear-Host
                }
                Write-Host ($lastMessage -join [Environment]::NewLine) -ForegroundColor Yellow
                if ($hasConsole) {
                    [void](Read-Host 'Pressione Enter para fechar')
                }
                exit 0
            }

            if ($lastLine -and $lastLine.Trim() -ceq $RestartLine) {
                Write-Host $RestartLine -ForegroundColor Green
                exit 0
            }
        }

        $updatedCheckpoint = git log -1 --format=%H -- PORT.md PLAN.md src
        if ($LASTEXITCODE -eq 0 -and $checkpoint -and $updatedCheckpoint -and
            $updatedCheckpoint -ne $checkpoint) {
            $followUp = $false
            Write-Host 'O turno registrou progresso em commit. Continuando na mesma sessão.' -ForegroundColor Cyan
            continue
        }
        if ($followUp) {
            Write-Warning 'Dois turnos seguidos sem novo commit, conclusão, reinício ou dependência externa. O Agendador pode tentar novamente.'
            exit 2
        }
        Write-Warning 'O turno terminou com o plano em aberto. Retomando uma vez na mesma sessão.'
        $followUp = $true
    }
}

Write-Host "Todas as tarefas de PLAN.md foram concluídas!" -ForegroundColor Green
