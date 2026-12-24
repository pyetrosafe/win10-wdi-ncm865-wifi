O Driver do WiFi feito nesse projeto está inconsistente. Após reiniciar o sistema o adaptador WiFi não foi detectado.
Investigue a causa do problema, corrija, teste. Repita o fluxo até não ter mais problemas.

Objetivo: Corrigir instabalidade na detecção do adaptador e de redes Wi-Fi, após reiniciar o sistema.

Lista de subtarefas:

- [x] Corrigir instabilidade de detecção do dispositivo NCM865 após reinicio do sistema.
- [x] Corrigir instabilidade de detecção das redes WiFi após reinicio do sistema.
- [ ] Validar velocidade da conexão conforme `METRICS.md` e com arquivo auxiliar `PLAN_FINISHED_20261220_000115.md`.

Fluxo do teste:
  - Reinicie o sistema, verifique se o adaptador foi detectado, verifique se as redes foram detectadas.
  - Caso uma das duas verificações falhe, investigue, corrija, reinicie novamente.
  - Para aferição consistente, após validar as duas detecções, fazer uma bateria de 5 reinicios do sistema, com tempo de espera de 2 minutos entre cada reinicio.
  - Validar se não teve perda de velocidade, usando as métricas salvas e comparando com as novas. Testar com `cfbench`.
