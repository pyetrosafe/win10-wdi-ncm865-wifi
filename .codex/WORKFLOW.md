# Fluxo de trabalho do Codex

Aplique este fluxo quando a tarefa for executar os itens pendentes de `PLAN.md`, inclusive nas retomadas de `.scripts/continuous-work.ps1`.

1. Leia `PLAN.md` e o handoff de `PORT.md`. Confira o que já foi comprovado e retome o primeiro item pendente. Repita essa leitura após reinício ou compactação.
2. Trabalhe de forma autônoma. Diante de ambiguidades reversíveis, tome a decisão técnica mais segura, registre-a em `PORT.md` e prossiga.
3. Implemente, compile e valide a etapa completa. Se algo falhar, depure antes de avançar. Evite verificações em loop quando a recuperação depender de uma mudança de estado.
4. Marque e registre cada item assim que o critério passar, mesmo quando uma etapa posterior depender de outra ferramenta ou de uma ação externa. Continue até completar o plano ou identificar um bloqueio concreto. Crie `FINISHED.md` com o conteúdo `FINISHED` somente quando todos os itens do plano estiverem marcados e toda a suíte de testes passar.

Quando a única etapa pendente depender de uma mudança externa que não possa ser executada neste ciclo, registre em `PORT.md` a condição para retomada. Na resposta final, informe o que o usuário precisa fazer e como retomar. Na execução agendada, termine com uma linha de texto simples contendo exatamente `O trabalho depende de uma etapa externa.`. A tarefa encerra o ciclo e mantém a instrução no terminal interativo até o usuário pressionar Enter. Um novo logon ou uma execução manual pode iniciar outro ciclo.

## Reinício para testes do driver

Quando for necessário reiniciar o Windows para carregar, recuperar ou validar o driver, registre em `PORT.md` a evidência deste boot e a primeira ação no próximo. Confirme o driver carregado após o boot, antes de instalar outro pacote. Faça o commit local do registro e execute `.scripts/restart-driver-cycle.ps1` a partir da raiz. O script exige um handoff registrado neste boot, verifica se o Ghidra MCP encerrou e agenda o reinício em 30 segundos. Após o comando retornar sucesso, encerre o turno com uma linha de texto simples contendo exatamente `Reiniciando para o ciclo seguinte.`.

Se uma consulta, edição, commit ou tentativa de agendamento falhar, corrija o comando e continue no mesmo turno. Código PnP 10 ou WLAN indisponível exigem diagnóstico do boot atual. Quando houver uma sequência de reinícios no plano, registre o progresso e aplique o intervalo exigido. Conte cada boot validado uma vez. Se uma das verificações falhar, interrompa a contagem, investigue e inicie uma nova sequência após validar ambas novamente.

Se um turno registrar novo progresso em commit de `PORT.md`, `PLAN.md` ou `src/` e o plano continuar aberto, a automação retoma na mesma sessão. Dois turnos seguidos sem progresso registrado ou condição de encerramento explícita devolvem código 2 à tarefa agendada.
