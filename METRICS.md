# Métricas de teste — tethering e NCM865

Registro compacto conforme os itens 4 e 7 do `PLAN.md`. Medições padrão: Speedtest Web **Multi** no servidor **Life Tecnologia (Marília)**, interfaces alternadas em contextos separados, rota e conexões TCP comprovadas; NCM865 em 5 GHz, 802.11ac, canal 149, salvo indicado. Decimais com vírgula; campos separados por `|`.

## Log de tethering

Calcule a referência a partir de três rodadas novas do ensaio em avaliação, com o mesmo navegador, versão e condições usados para medir a NCM865. As entradas antigas sem navegador identificado ficam como histórico.

`data_hora | download_mbps | upload_mbps | idle_ms | download_ms | upload_ms | servidor | navegador e versão | banda/PHY/canal`

2026-12-18 01:13:39 | 335,10 | 320,88 | 4 | 108 | 171 | Life Tecnologia (Marília) | 5 GHz/802.11ac/149
2026-12-18 01:21:54 | 337,90 | 319,53 | 4 | 97 | 173 | Life Tecnologia (Marília) | 5 GHz/802.11ac/149
2026-12-18 01:28:42 | 339,42 | 321,65 | 11 | 105 | 157 | Life Tecnologia (Marília) | 5 GHz/802.11ac/149

2026-12-18 01:34:26 | 333,44 | 317,92 | 5 | 104 | 164 | Life Tecnologia (Marília) | 5 GHz/802.11ac/149

2026-12-19 23:40:43 | 330,12 | 321,22 | 5 | 81 | 151 | Life Tecnologia (Marília) | mesma rede Wi-Fi; rádio do telefone não aferido
2026-12-19 23:42:25 | 329,39 | 302,89 | 5 | 83 | 129 | Life Tecnologia (Marília) | mesma rede Wi-Fi; rádio do telefone não aferido
2026-12-19 23:44:16 | 337,87 | 299,21 | 4 | 85 | 114 | Life Tecnologia (Marília) | mesma rede Wi-Fi; rádio do telefone não aferido

**Referência do ensaio Chromium em 19/12:** 330,12/302,89 Mbps e 5/83/129 ms, mediana de três rodadas. A NCM865 chegou a 354,46/295,60 Mbps e 3/9/178 ms nesse ensaio.

2026-12-19 23:57:56 | 337,78 | 259,43 | 5 | 90 | 78 | Life Tecnologia (Marília) | Firefox 162.0.1 | mesma rede Wi-Fi; rádio do telefone não aferido
2026-12-19 23:58:38 | 336,75 | 260,89 | 4 | 86 | 77 | Life Tecnologia (Marília) | Firefox 162.0.1 | mesma rede Wi-Fi; rádio do telefone não aferido
2026-12-19 23:59:21 | 337,82 | 263,92 | 5 | 85 | 72 | Life Tecnologia (Marília) | Firefox 162.0.1 | mesma rede Wi-Fi; rádio do telefone não aferido

**Referência do ensaio Firefox em 19/12:** 337,78/260,89 Mbps e 5/86/77 ms, mediana de três rodadas feitas após o bloco da NCM865.

2026-12-23 23:34:34 | 337,09 | 311,67 | 5 | 80 | 65 | Life Tecnologia (Marília) | Firefox 162.0.2 | rádio do telefone não aferido
2026-12-23 23:35:17 | 336,57 | 309,86 | 5 | 82 | 64 | Life Tecnologia (Marília) | Firefox 162.0.2 | rádio do telefone não aferido
2026-12-23 23:36:00 | 337,13 | 306,95 | 5 | 83 | 65 | Life Tecnologia (Marília) | Firefox 162.0.2 | rádio do telefone não aferido

**Referência do ensaio Firefox em 23/12:** 337,09/309,86 Mbps e 5/82/65 ms. Três rodadas imediatamente após o bloco da NCM865, com saída verificada por rota e conexões TCP.

## Versões -> métricas da NCM865

`versão | data | download_mbps | upload_mbps | idle_ms | download_ms | upload_ms | rodadas | servidor | navegador e versão | observação`

v0.100.133 | 2026-12-16 | 0,93 | 0,27 | 1409 | 2191 | 4111 | 1 | Life Tecnologia (Marília) | linha de base; triagem
v0.100.160 | 2026-12-17 | 57,05 | 44,18 | 3 | 5 | 412 | 1 | Life Tecnologia (Marília) | referência inicial do PLAN.md; triagem
v0.100.162 | 2026-12-17 | 80,65 | 63,71 | 3 | 5 | 378 | 1 | Life Tecnologia (Marília) | triagem
v0.100.163 | 2026-12-17 | 65,43 | 121,72 | 3 | 6 | 322 | 1 | Life Tecnologia (Marília) | triagem
v0.100.164 | 2026-12-17 | 31,65 | 176,20 | 3 | 7 | 268 | 2 | Life Tecnologia (Marília) | 2ª rodada: 92,31/174,96 e 3/6/252 ms
v0.100.165 | 2026-12-17 | 49,69 | 172,34 | 3 | 6 | 72 | 1 | Life Tecnologia (Marília) | triagem
v0.100.166 | 2026-12-17 | 43,12 | 174,13 | 3 | 8 | 267 | 1 | Life Tecnologia (Marília) | triagem
v0.100.167 | 2026-12-17 | 54,93 | 173,94 | 3 | 8 | 229 | 1 | Life Tecnologia (Marília) | triagem
v0.100.168 | 2026-12-17 | 116,63 | 173,95 | 3 | 7 | 238 | 1 | Life Tecnologia (Marília) | triagem
v0.100.169 | 2026-12-17 | 177,69 | 164,13 | 3 | 11 | 259 | 2 | Life Tecnologia (Marília) | 2ª: 188,83/159,30 e 3/13/254; reteste: 79,69/175,98 e 3/7/320; QoS: 131,63/150,58 e 3/10/223
v0.100.170 | 2026-12-17 | 116,42 | 179,50 | 3 | 8 | 253 | 1 | Life Tecnologia (Marília) | triagem
v0.100.171 | 2026-12-17 | 79,74 | 135,56 | 3 | 6 | 305 | 1 | Life Tecnologia (Marília) | triagem
v0.100.172 | 2026-12-17 | 57,17 | 171,32 | 3 | 9 | 230 | 1 | Life Tecnologia (Marília) | triagem
v0.100.173 | 2026-12-17 | 74,60 | 159,62 | 3 | 6 | 265 | 1 | Life Tecnologia (Marília) | triagem
v0.100.174 | 2026-12-17 | 24,03 | 145,03 | 14 | 20 | 19 | 2 | Life Tecnologia (Marília) | 2ª rodada: 19,41/150,87 e 14/18/18 ms
v0.100.175 | 2026-12-17 | 22,11 | 152,26 | 11 | 19 | 20 | 1 | Life Tecnologia (Marília) | triagem
v0.100.176 | 2026-12-17 | 29,41 | 136,74 | 14 | 26 | 17 | 1 | Life Tecnologia (Marília) | triagem
v0.100.177 | 2026-12-17 | 49,65 | 120,02 | 14 | 40 | 18 | 1 | Life Tecnologia (Marília) | triagem
v0.100.178 | 2026-12-17 | 34,29 | 123,30 | 14 | 24 | 15 | 1 | Life Tecnologia (Marília) | triagem; exploratória fora do protocolo: 33,74/127,86 e 23/23/18 ms
v0.100.179 | 2026-12-17 | 15,60 | 172,85 | 20 | 20 | 252 | 1 | Internet Way (Marília) | triagem; Life Tecnologia falhou na latência
v0.100.180 | 2026-12-17 | 50,97 | 165,51 | 3 | 11 | 241 | 2 | Life Tecnologia (Marília) | 1ª rodada sem tethering: 21,21/165,81 e 3/11/301 ms; rodada pareada
v0.100.182 | 2026-12-17 | 43,46 | 171,19 | 3 | 10 | 186 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.183 | 2026-12-17 | 48,71 | 172,84 | 3 | 8 | 198 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.184 | 2026-12-17 | 94,01 | 173,97 | 3 | 8 | 263 | 1 | Life Tecnologia (Marília) | triagem pareada; controle v0.100.169 na mesma sessão: 79,69/175,98 e 3/7/320 ms
v0.100.185 | 2026-12-17 | 48,60 | 195,79 | 3 | 9 | 204 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.186 | 2026-12-17 | 34,08 | 211,26 | 3 | 11 | 241 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.187 | 2026-12-17 | 48,83 | 215,75 | 3 | 10 | 243 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.188 | 2026-12-17 | 33,18 | 213,27 | 3 | 12 | 214 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.189 | 2026-12-18 | 66,73 | 216,99 | 3 | 10 | 244 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.190 | 2026-12-18 | 48,53 | 206,26 | 3 | 11 | 226 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.191 | 2026-12-18 | 56,13 | 214,87 | 3 | 8 | 229 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.192 | 2026-12-18 | 66,95 | 209,62 | 3 | 10 | 275 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.193 | 2026-12-18 | 237,11 | 207,98 | 3 | 13 | 157 | 3 | Life Tecnologia (Marília) | mediana de 3 rodadas pareadas
v0.100.194 | 2026-12-18 | 106,84 | 212,37 | 3 | 8 | 251 | 2 | Life Tecnologia (Marília) | 2ª rodada: 152,30/213,58 e 3/9/187 ms
v0.100.195 | 2026-12-18 | 287,94 | 230,12 | 3 | 19 | 211 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.196 | 2026-12-18 | 54,58 | 232,78 | 3 | 12 | 182 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.197 | 2026-12-18 | 214,72 | 223,28 | 3 | 7 | 228 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.198 | 2026-12-18 | 173,33 | 230,34 | 3 | 5 | 178 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.199 | 2026-12-18 | 208,48 | 228,09 | 3 | 6 | 223 | 1 | Life Tecnologia (Marília) | triagem pareada
v0.100.200 | 2026-12-18 | 205,73 | 247,81 | 3 | 6 | 179 | 1 | Life Tecnologia (Marília) | triagem pareada

Sem linha: v0.100.181 (falhou na validação WPA2/HTTPS). Quando há mais de uma rodada sem mediana publicada, a linha usa a primeira rodada do protocolo e registra as demais em `observação`. A `data` indica o dia da medição quando disponível. Parte das entradas antigas usa a data do commit em `PORT.md`. Sondas HTTPS e versões anteriores à v0.100.160 não são incluídas por usarem metodologia não comparável ao Speedtest Web; consulte `PORT.md` se necessário.

v0.100.201 | 2026-12-18 | 171,77 | 304,38 | 3 | 6 | 216,5 | 2 | Life Tecnologia (Marília) | mediana de triagem de duas rodadas
v0.100.203 | 2026-12-19 | 354,46 | 295,60 | 3 | 9 | 178 | 3 | Life Tecnologia (Marília) | Chromium automatizado | mediana de rodadas novas pareadas; 107,4%/97,6% da vazão USB; latência sob upload acima dos 129 ms da referência

v0.100.203 | 2026-12-19 | 415,23 | 324,04 | 4 | 12 | 64 | 3 | Life Tecnologia (Marília) | Firefox 162.0.1 | meta atingida; 122,9%/124,2% da vazão USB; latências abaixo da referência
v0.100.203 | 2026-12-19 | 432,93 | 307,70 | 3 | 16 | 206 | 3 | Life Tecnologia (Marília) | Chrome 159.0.8154.108 | comparação de navegadores somente na NCM865
v0.100.212 | 2026-12-23 | 334,28 | 326,33 | 3 | 8 | 64 | 3 | Life Tecnologia (Marília) | Firefox 162.0.2 | 99,2%/105,3% da vazão USB; latências abaixo da referência pareada

## Melhores resultados por métrica (entre as linhas acima)

- **Download:** 432,93 Mbps — v0.100.203 no Chrome (mediana de 3 rodadas na placa). No ensaio com referência USB, 415,23 Mbps no Firefox.
- **Upload:** 324,04 Mbps — v0.100.203 no Firefox (mediana de 3 rodadas).
- **Latência ociosa:** 3 ms — várias versões (ex.: v0.100.198, v0.100.199, v0.100.200).
- **Latência sob download:** 5 ms — v0.100.162 e v0.100.198 (triagem de 1 rodada).
- **Latência sob upload:** 15 ms — v0.100.178 (triagem de 1 rodada; throughput menor). Melhor valor das versões recentes: 157 ms — v0.100.193 (mediana de 3 rodadas).

Atenção: quase todos os extremos acima vêm de triagem de 1 rodada; use-os para orientar a investigação, não como prova de regressão. Compare sempre no mesmo servidor, navegador e modo e prefira medianas de 3 rodadas para concluir.

## Diagnóstico complementar com cfbench

20/12/2026 · cfbench 0.4.0 · Cloudflare, IPv4/HTTP 1.1 · NCM865 v0.100.203.0 · três rodadas completas por interface. A rota e as conexões TCP do processo confirmaram a interface. Uma sonda HTTP separada respondeu em GRU.

| Interface | Download (Mbps) | Upload (Mbps) | Ociosa (ms) | Sob download (ms) | Sob upload (ms) |
| --- | ---: | ---: | ---: | ---: | ---: |
| NCM865 | 532,07 | 257,02 | 23,04 | 41,99 | 54,50 |
| Tethering USB | 309,56 | 214,66 | 15,97 | 34,38 | 54,26 |

A latência sob upload na NCM865 foi **194,43 / 54,50 / 50,43 ms** nas três rodadas. Este ensaio tem metodologia e destino diferentes do Speedtest Web. Consulte as [rodadas individuais](tests/SPEEDTEST_RESULTS.md).

23/12/2026 · cfbench 0.4.0 · Cloudflare, IPv4 e sem coleta de metadados · NCM865 v0.100.212.0 · três rodadas por interface, com rota e conexões TCP verificadas.

| Interface | Download (Mbps) | Upload (Mbps) | Ociosa (ms) | Sob download (ms) | Sob upload (ms) |
| --- | ---: | ---: | ---: | ---: | ---: |
| NCM865 | 436,95 | 303,19 | 18,94 | 35,60 | 69,22 |
| Tethering USB | 325,22 | 249,40 | 16,25 | 42,73 | 19,33 |

No comparativo com a v0.100.203, a mediana de download da NCM865 caiu 17,9% no cfbench e 19,5% no Speedtest Web. A v212 atingiu a meta pareada no Firefox com a referência USB da mesma sessão. O teste Web histórico usou Firefox 162.0.1 e o novo usou 162.0.2. As diferenças entre sessões não isolam o efeito do driver. [Rodadas individuais](tests/SPEEDTEST_RESULTS.md)
