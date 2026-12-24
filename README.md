# Qualcomm NCM865 no Windows 10

Port experimental do driver Wi-Fi **Qualcomm FastConnect 7800 / NCM865** para **Windows 10 x64, build 19045**, usando a interface de driver WDI. O projeto reúne o código do miniport, as ferramentas de diagnóstico e os testes usados para verificar inicialização, associação, conectividade e desempenho.

## Requisito de instalação

**O pacote atual só funciona com o Modo de Teste do Windows (`TESTSIGNING`) habilitado.** O driver roda no kernel e o pacote usa um certificado de desenvolvimento. Com o Modo de Teste desativado, o Windows 10 x64 exige uma assinatura de kernel aceita pela política normal. Confiar localmente no certificado de desenvolvimento ou executar o instalador como administrador não substitui essa assinatura. [Política de assinatura do kernel](https://learn.microsoft.com/windows-hardware/drivers/install/kernel-mode-code-signing-policy--windows-vista-and-later-)

Em um terminal elevado, use `bcdedit.exe /set TESTSIGNING ON` e reinicie. O modo vale para a inicialização do Windows inteira, permite carregar outros drivers com assinatura de teste e exibe uma marca d’água. O Secure Boot pode bloquear essa alteração. Se for necessário desativá-lo no UEFI, isso reduz a proteção da inicialização e pode fazer o BitLocker solicitar a chave de recuperação. Antes de alterar o UEFI, tenha a chave disponível e siga o procedimento de suspensão temporária do BitLocker. Com Integridade de Memória (HVCI) ativa, o binário ainda precisa ter assinatura de teste. [Modo de Teste e HVCI](https://learn.microsoft.com/windows-hardware/drivers/install/the-testsigning-boot-configuration-option) · [Secure Boot e BitLocker](https://learn.microsoft.com/windows-hardware/drivers/install/whql-test-signature-program)

Para sair do modo, execute `bcdedit.exe /set TESTSIGNING OFF` em terminal elevado e reinicie. Sem um pacote assinado para o modo normal, conte com outra interface para acessar a rede após o reinício.

## Estado do port

A [pré-release v0.100.203](https://github.com/pyetrosafe/win10-wdi-ncm865-wifi/releases/tag/v0.100.203) é a versão mais recente validada em hardware. No Windows 10 x64 build 19045, a NCM865 iniciou com PnP 0 e encontrou cinco redes. Após uma queda na primeira conexão, a reconexão em **5 GHz, 802.11ac, canal 149, WPA2-CCMP** passou em cinco sondas HTTPS pela própria placa. O build e os 29 testes automatizados passaram. Esta versão solicita recuperação ao Windows se o worker IPCR encerrar inesperadamente com a porta ativa e registra o evento ETW `session-worker-exit`. [Validação e histórico](PORT.md)

### Diferenças em relação ao driver original

O driver original usa **WiFiCx**, disponível a partir do Windows 11. O port usa **WDI** no Windows 10 e implementa um subconjunto das capacidades da placa. A tabela compara o port com as capacidades publicadas para o FastConnect 7800. O suporte efetivo no driver original também depende da versão do Windows, do ponto de acesso e das regras regionais. [Modelos de driver do Windows](https://learn.microsoft.com/windows-hardware/drivers/ddi/_netvista) · [Especificações do FastConnect 7800](https://www.qualcomm.com/wi-fi/products/fastconnect/fastconnect-7800)

| Recurso | Port WDI no Windows 10 | FastConnect 7800 com o driver original |
| --- | --- | --- |
| Bandas e padrões | 2,4 e 5 GHz. 802.11n e 802.11ac verificados em hardware. | 2,4, 5 e 6 GHz, com Wi-Fi 6, 6E e 7 além dos padrões anteriores. |
| Largura de canal e múltiplos enlaces | Até 80 MHz em 5 GHz, sujeito às regras regionais. MLO indisponível. | Até 320 MHz e MLO em configurações compatíveis. |
| Segurança Wi-Fi | WPA2-Personal com CCMP validado. WPA3 e proteção de quadros de gerenciamento indisponíveis no port atual. | WPA3-Personal, WPA3-Enterprise e proteção de quadros de gerenciamento constam das capacidades da plataforma. |

O projeto cobre apenas a função Wi-Fi. Bluetooth fica fora do escopo.

### Problemas conhecidos

- **Inicialização intermitente com Código 10.** A negociação do firmware pode parar antes de `memReady` com `0xC0000185` e três respostas QMI para quatro mensagens enviadas. A tentativa interna de recuperação funcionou na instalação da v0.100.203, mas a falha já persistiu após reiniciar o dispositivo.
- **Varredura vazia após falha do worker.** A v0.100.203 solicita recuperação via WDI. Ainda falta reproduzir a saída inesperada em hardware e confirmar que a varredura volta automaticamente.
- **Quedas de conexão.** A primeira associação da validação da v0.100.203 caiu após uma sonda HTTPS bem-sucedida. A reconexão funcionou, mas a causa da queda continua aberta.
- **Desempenho variável.** O download e a latência sob carga variam entre rodadas e navegadores. A meta foi atingida no ensaio com Firefox. O ensaio pareado no Chromium ficou acima da referência em latência sob upload. [Histórico](PORT.md) · [Critérios de desempenho](PLAN.md)

### Desempenho

A **v0.100.203 atingiu a meta de desempenho no Firefox 162.0.1**. O ensaio usou Speedtest Web Multi em Life Tecnologia (Marília), pela mesma rede Wi-Fi, com três rodadas válidas por interface e saída conferida por rota e conexões TCP.

| Mediana | NCM865 | Tethering USB |
| --- | ---: | ---: |
| Download | **415,23 Mbps** | 337,78 Mbps |
| Upload | **324,04 Mbps** | 260,89 Mbps |
| Latência ociosa | **4 ms** | 5 ms |
| Latência sob download | **12 ms** | 86 ms |
| Latência sob upload | **64 ms** | 77 ms |

A placa atingiu **122,9% da referência em download** e **124,2% em upload**, com latências menores nas três condições. Em outro ensaio, com o Chromium, a latência sob upload ficou em **178 ms na NCM865** e **129 ms no USB**. Uma comparação separada somente na placa, com três rodadas por navegador, mediu **64 ms no Firefox** e **206 ms no Chrome**. O resultado de aprovação refere-se ao Firefox e às condições registradas. [Rodadas](tests/SPEEDTEST_RESULTS.md) · [Métricas](METRICS.md) · [Critérios](PLAN.md)

## Estrutura do workspace

| Caminho | Conteúdo |
| --- | --- |
| [`src/`](src/) | Código C, scripts de build e empacotamento, testes unitários e licença do port. |
| [`src/wdi/`](src/wdi/) | Miniport WDI e INF do pacote de teste. |
| [`src/tools/`](src/tools/) | Leitores de rastreio, sondas de conectividade e ferramentas de validação. |
| [`src/tests/`](src/tests/) | Stubs usados em testes sem o driver carregado. |
| [`tests/`](tests/) | Evidências de teste revisadas para versionamento. |
| `Qualcomm NCM865 WIFI Drivers_3.1.0.1430/` (pasta local) | Pacote original do Windows 11 usado como referência e como origem de arquivos necessários ao empacotamento. |
| [`PLAN.md`](PLAN.md) e [`PORT.md`](PORT.md) | Plano de trabalho, estado atual e histórico técnico. |
| [`.scripts/`](.scripts/) | Automação local de desenvolvimento. |

### Organização do driver

- **Inicialização e transporte.** Os módulos PCI, BHI/BHIe e MHI em `src/` localizam o adaptador, carregam o firmware e gerenciam recursos DMA. O código QMI/WMI acompanha a inicialização e a configuração do rádio.
- **Wi-Fi e Windows.** `src/wdi/`, `src/wdiconnect.c` e os módulos de associação conectam as tarefas do Windows à varredura, à seleção de canal e ao estado da estação. O firmware fornece as regras aplicadas à seleção de frequência e largura.
- **Caminho de dados.** `src/tal.c`, `src/dpplan.c` e `src/rxplan.c` tratam filas, descritores e conclusões de transmissão e recepção.

## Compilar e testar

O build usa **MSVC x64** e **Windows SDK/WDK 10.0.19041.0**. O script localiza o Visual Studio ou Build Tools com `vswhere.exe`. Os testes Python também precisam de Python 3 no `PATH`.

Para compilar a partir da raiz do workspace:

```powershell
.\src\build.cmd
```

O binário é gerado em `src/build/ncm865-diag.sys`. A compilação pode ser validada sem instalar o driver ou reiniciar o Windows.

Para executar a suíte disponível nesta cópia:

```powershell
Push-Location .\src
try {
    foreach ($test in Get-ChildItem -File -Filter 'test-*.cmd') {
        & $test.FullName
        if ($LASTEXITCODE -ne 0) { throw "Falha em $($test.Name)" }
    }
    foreach ($test in Get-ChildItem .\tools -File -Filter 'test-*.py') {
        python $test.FullName
        if ($LASTEXITCODE -ne 0) { throw "Falha em $($test.Name)" }
    }
} finally {
    Pop-Location
}
```

A suíte cobre, entre outros pontos, serialização WDI/WMI, associação e RSN, descritores DMA, recuperação e remoção de dados sensíveis dos diagnósticos. A validação física confere detecção, varredura, WPA2, acesso à internet pela própria placa e desempenho.

[`measure-ncm865-speedtest.ps1`](src/tools/measure-ncm865-speedtest.ps1) usa o Speedtest CLI da Ookla para medir download, upload e latência ociosa, sob download e sob upload. Informe `-ServerId` para fixar o servidor. Com `-ReferenceInterfaceIndex`, o script mede primeiro o adaptador de referência e depois a NCM865 no mesmo servidor. Cada resultado informa o índice do adaptador. O script confere o IPv4 de origem e só publica o par depois que as duas medições passam nas verificações. Use `Get-NetAdapter` para identificar o índice do tethering USB e `-SpeedtestPath` quando o executável estiver fora do `PATH`.

[`measure-ncm865-performance.ps1`](src/tools/measure-ncm865-performance.ps1) executa três rodadas por interface. O modo `Firefox` usa Selenium e abre o Speedtest Web Multi em Life Tecnologia (Marília) sem janela. Use Firefox e Selenium instalados, ou informe o diretório do Selenium com `-SeleniumPath`. Em `Cfbench`, o script usa Cloudflare em IPv4 e aceita `-CfbenchPath`. Execute em PowerShell elevado, com a NCM865 e o tethering ativos. O script confere rota e conexões TCP e restaura as métricas IPv4 ao terminar.

```powershell
.\src\tools\measure-ncm865-performance.ps1 -ReferenceInterfaceIndex $indiceUsb -Tool Firefox
.\src\tools\measure-ncm865-performance.ps1 -ReferenceInterfaceIndex $indiceUsb -Tool Cfbench
```

### Empacotamento de teste

[`src/package.cmd`](src/package.cmd) reúne o binário, o INF, o firmware WLAN, os dados da placa, o microcódigo PHY e a base regulatória PCI. O modo `test` usa um certificado de desenvolvimento e escreve por padrão em `src/build/current-test/`.

O empacotador lê os dois arquivos ELF na pasta do pacote original. Para reproduzir um pacote já validado, execute o comando abaixo a partir da raiz com o thumbprint do certificado local e os caminhos do firmware WLAN validado e da base regulatória PCI. O quarto argumento é obrigatório. Se o terceiro argumento ficar vazio, o script usa o firmware WLAN do pacote original, que pode diferir do de um pacote já validado.

```powershell
.\src\package.cmd test $thumbprint $firmwareValidado $regdbPci
```

Um quinto argumento opcional define outra pasta de saída. Caminhos relativos de saída são interpretados a partir de `src/`.

### Instalação e publicação

A [pré-release v0.100.203](https://github.com/pyetrosafe/win10-wdi-ncm865-wifi/releases/tag/v0.100.203) disponibiliza o código-fonte. O ZIP completo fica local enquanto a autorização para redistribuir o firmware, os dados da placa, o microcódigo e a base regulatória estiver pendente.

Com um pacote de teste preparado localmente, crie o instalador gráfico a partir da raiz. Informe o caminho absoluto do diretório do pacote em `$pacote` e o diretório de saída em `$saida`.

```powershell
.\src\tools\build-installer.cmd unsigned $pacote $saida
```

O argumento `unsigned` deixa apenas o **executável do instalador** sem assinatura. O driver e seu catálogo conservam as assinaturas do pacote de origem. Mantenha o executável junto aos sete arquivos do driver ao criar o ZIP. Para instalar, extraia todos os arquivos e execute `NCM865 Wi-Fi Driver Installer.exe`. Ele solicita elevação e chama o PnPUtil. Confira a versão ativa no Gerenciador de Dispositivos, pois o Windows pode manter outro driver com classificação superior. O executável foi compilado e o conteúdo do ZIP foi conferido por hash. A instalação pelo executável ainda precisa de validação de ponta a ponta.

Para preparar uma submissão de assinatura, gere o pacote com os mesmos insumos da versão validada.

```powershell
.\src\package.cmd unsigned unused $firmwareValidado $regdbPci
```

A instalação no modo normal depende de assinatura aceita pelo kernel. A Microsoft descreve os fluxos de assinatura por atestação para testes e de compatibilidade com HLK para distribuição. Depois de receber o pacote assinado, verifique o catálogo e o binário antes de instalar em terminal elevado. [Opções de assinatura da Microsoft](https://learn.microsoft.com/windows-hardware/drivers/dashboard/driver-signing-offerings)

```powershell
signtool.exe verify /kp /c .\pacote\ncm865-diag.cat .\pacote\ncm865-diag.sys
.\src\tools\install-ncm865.cmd .\pacote
```

Depois de desativar o Modo de Teste e reiniciar, confirme a versão carregada, o estado PnP, a varredura, a associação WPA2 e o acesso HTTPS pela própria placa.

## Automação e continuidade

- **Regras comuns.** [`AGENTS.md`](AGENTS.md) fica na raiz e reúne as regras do projeto, como validação, registro de evidências, segurança de DMA e privacidade.
- **Codex.** Em um workspace confiável, [`.codex/config.toml`](.codex/config.toml) direciona o Codex para [`.codex/WORKFLOW.md`](.codex/WORKFLOW.md), que define a execução autônoma do plano e o procedimento de reinício. [`continuous-work.ps1`](.scripts/continuous-work.ps1) retoma esse fluxo a partir da raiz. Para uso manual, informe `-SessionId`. Para a tarefa agendada, salve o ID em `.scripts/codex-session.local`, ignorado pelo Git. [`continuous-work-task-schedule.ps1`](.scripts/continuous-work-task-schedule.ps1) registra a tarefa configurada no script ou atualiza apenas sua ação. A tarefa dispara no logon e executa o script diretamente no PowerShell. A retomada depende de uma sessão válida do Codex e de internet disponível. Use `-WhatIf` para conferir a operação sem aplicá-la.
- **OpenCode.** [`opencode.json`](opencode.json) carrega [`.opencode/AGENTS.md`](.opencode/AGENTS.md) junto às regras comuns desde o início da sessão. [Documentação de instruções do OpenCode](https://opencode.ai/docs/instructions/).
- **Rotação de modelos.** [`rotate-agents.ps1`](.scripts/rotate-agents.ps1) coordena sessões OpenCode e pode chamar o Antigravity conforme a fila configurada. Usa [`PORT.md`](PORT.md) para o handoff e mantém o estado local em `.scripts/agent-cooldowns.json`. As instruções do Antigravity estão em [`.gemini/GEMINI.md`](.gemini/GEMINI.md).

O `continuous-work.ps1` coleta a hora do boot, a presença PCIe, o código PnP e a versão da NCM865 antes de chamar o Codex. Com o plano em aberto, um novo commit em `PORT.md`, `PLAN.md` ou `src/` leva a outro turno na mesma sessão. Se dois turnos seguidos terminarem sem novo commit nem sinal de término do fluxo, a tarefa sai com código 2 e o Agendador pode aplicar sua política de retentativa. Após erro do processo Codex, o script tenta novamente até o quinto erro consecutivo. O Ghidra MCP fica desabilitado no subprocesso que retoma o plano. O `.scripts/restart-driver-cycle.ps1` confere o commit do handoff deste boot e exige que as sessões externas do Ghidra tenham sido encerradas normalmente antes de permitir o reinício.

## Licença e dados locais

O código do port usa a licença MIT descrita em [`src/LICENSE`](src/LICENSE). Mantenha os arquivos originais do fornecedor na pasta indicada na estrutura do workspace. O Git ignora essa pasta, e ela precisa ser preenchida localmente para o empacotamento.

Antes de versionar diagnósticos ou capturas, remova identificadores de máquina, dados de rede e credenciais. Mantenha builds, pacotes assinados, logs, certificados e estado de execução local fora do Git. Qualquer alteração na inicialização do driver deve preservar a regra de liberar memória DMA apenas após a confirmação de que o dispositivo deixou de usá-la.
