[Test - Tethering USB Wi-Fi Android 16-12-2026 10-07-51]
Download Mbps
337.43

Upload Mbps
316.11

Ping ms
Idle Latency 5
Download Latency 87
Upload Latency 64

Connections: Multi
Claro: [IP omitido]
Life Tecnologia: Marília

[Test - Wi-Fi NCM865 16-12-2026 10-17-22]
Download Mbps
0.93

Upload Mbps
0.27

Ping ms
Idle Latency 1409
Download Latency 2191
Upload Latency 4111

Connections: Multi
Claro: [IP omitido]
Life Tecnologia: Marília

[Test - Wi-Fi NCM865 16-12-2026 14-37-22]
Download Mbps
32.97

Upload Mbps
28.86

Ping ms
Idle Latency 4
Download Latency 9
Upload Latency 355

Connections: Multi
Claro: [IP omitido]
Life Tecnologia: Marília

[Test - Wi-Fi NCM865 18-12-2026 23-28-33 — v0.100.201.0, medição manual]
Download Mbps
279.82

Upload Mbps
330.79

Ping ms
Idle Latency 3
Download Latency 8
Upload Latency 62

Connections: Multi
Claro: [IP omitido]
Life Tecnologia: Marília

[Test - Wi-Fi NCM865 19-12-2026 23-22-15 — v0.100.203.0, medição manual]
Download Mbps
348.07

Upload Mbps
319.57

Ping ms
Idle Latency 3
Download Latency 8
Upload Latency 64

Connections: Multi
Claro: [IP omitido]
Life Tecnologia: Marília

## Comparação no Firefox e no Chrome — v0.100.203 — 19/12/2026

Speedtest Web Multi em Life Tecnologia (Marília), perfis limpos e execução sem interface gráfica. As rodadas Firefox e Chrome foram alternadas na NCM865. O tethering USB foi medido em sequência no Firefox e na mesma rede Wi-Fi. A rota e sete conexões TCP ao servidor confirmaram a interface em cada rodada.

| Interface e navegador | Rodada | Download (Mbps) | Upload (Mbps) | Ociosa (ms) | Sob download (ms) | Sob upload (ms) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| NCM865 · Firefox 162.0.1 | 1 | 387,65 | 318,74 | 4 | 11 | 65 |
| NCM865 · Firefox 162.0.1 | 2 | 415,23 | 324,50 | 4 | 12 | 64 |
| NCM865 · Firefox 162.0.1 | 3 | 431,55 | 324,04 | 4 | 15 | 63 |
| NCM865 · Chrome 159.0.8154.108 | 1 | 453,48 | 308,96 | 3 | 24 | 170 |
| NCM865 · Chrome 159.0.8154.108 | 2 | 424,72 | 307,70 | 3 | 16 | 206 |
| NCM865 · Chrome 159.0.8154.108 | 3 | 432,93 | 305,66 | 3 | 15 | 231 |
| Tethering USB · Firefox 162.0.1 | 1 | 337,78 | 259,43 | 5 | 90 | 78 |
| Tethering USB · Firefox 162.0.1 | 2 | 336,75 | 260,89 | 4 | 86 | 77 |
| Tethering USB · Firefox 162.0.1 | 3 | 337,82 | 263,92 | 5 | 85 | 72 |

## Diagnóstico complementar com cfbench — v0.100.203 — 20/12/2026

Cliente nativo cfbench 0.4.0 contra a Cloudflare em IPv4/HTTP 1.1. Rodadas completas identificadas pela rota e pelas conexões TCP de cada execução. Os ensaios parciais ficaram fora da tabela.

| Interface | Rodada | Download (Mbps) | Upload (Mbps) | Ociosa (ms) | Sob download (ms) | Sob upload (ms) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| NCM865 | 1 | 532,07 | 283,32 | 20,99 | 41,99 | 194,43 |
| NCM865 | 2 | 513,39 | 254,71 | 23,04 | 54,41 | 54,50 |
| NCM865 | 3 | 544,41 | 257,02 | 26,26 | 33,38 | 50,43 |
| Tethering USB | 1 | 318,64 | 187,64 | 16,08 | 37,24 | 23,86 |
| Tethering USB | 2 | 298,56 | 214,66 | 15,97 | 34,38 | 81,93 |
| Tethering USB | 3 | 309,56 | 260,26 | 15,88 | 31,09 | 54,26 |

## Firefox sem janela — v0.100.212 — 23/12/2026

Speedtest Web Multi em Life Tecnologia (Marília), Firefox 162.0.2 e um perfil novo por rodada. O bloco USB seguiu o da NCM865. A rota IPv4 e sete conexões TCP ao servidor confirmaram a interface de saída em todas as rodadas. O rádio do telefone não foi aferido.

| Interface | Horário local | Download (Mbps) | Upload (Mbps) | Ociosa (ms) | Sob download (ms) | Sob upload (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| NCM865 | 23:32:26 | 334,28 | 326,33 | 4 | 8 | 63 |
| NCM865 | 23:33:08 | 279,41 | 325,68 | 3 | 5 | 64 |
| NCM865 | 23:33:51 | 488,30 | 328,33 | 3 | 32 | 64 |
| Tethering USB | 23:34:34 | 337,09 | 311,67 | 5 | 80 | 65 |
| Tethering USB | 23:35:17 | 336,57 | 309,86 | 5 | 82 | 64 |
| Tethering USB | 23:36:00 | 337,13 | 306,95 | 5 | 83 | 65 |

## cfbench — v0.100.212 — 23/12/2026

cfbench 0.4.0, Cloudflare, IPv4 e sem metadados. Cada rodada teve entre duas e três conexões TCP simultâneas confirmadas pela interface em teste, com a rota conferida.

| Interface | Horário local | Download (Mbps) | Upload (Mbps) | Ociosa (ms) | Sob download (ms) | Sob upload (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| NCM865 | 23:36:37 | 436,95 | 303,19 | 18,94 | 35,60 | 161,02 |
| NCM865 | 23:37:13 | 473,16 | 226,96 | 18,88 | 56,63 | 15,49 |
| NCM865 | 23:37:36 | 423,56 | 326,33 | 20,16 | 28,92 | 69,22 |
| Tethering USB | 23:38:21 | 328,04 | 219,38 | 15,61 | 42,73 | 19,33 |
| Tethering USB | 23:39:04 | 325,22 | 249,40 | 16,29 | 41,59 | 19,10 |
| Tethering USB | 23:39:29 | 323,09 | 299,01 | 16,25 | 44,21 | 85,75 |
