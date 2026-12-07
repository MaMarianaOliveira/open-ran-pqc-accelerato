# Análise de latência de um acelerador inspirado em Keccak frente ao limite do Fronthaul O-RAN

![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo%20(TCC%202026)-green)
![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%2010%20LP-blue)
![MCU](https://img.shields.io/badge/MCU-ARM%20Cortex--M0%2B-lightgrey)

Código e resultados do Trabalho de Conclusão de Curso de **Mariana Cristina Rodrigues de Oliveira**
(Engenharia da Complexidade, UNICAP/ICAM, 2026). Orientação: Prof. Dr. Leonardo Bruno.

## Objetivo

Prova de Conceito (PoC) de **co-design de hardware/software** na placa Arduino MKR Vidor 4000.
O trabalho mede a latência de um **núcleo simplificado inspirado na permutação Keccak**, primitiva
das funções SHA-3 usadas pelo ML-KEM, e da **comunicação entre CPU e FPGA**. Os valores são
comparados com a referência de 250 µs do Fronthaul O-RAN.

> **Escopo:** o núcleo implementa **uma rodada** com etapas análogas a θ e χ sobre um estado de
> **256 bits**. Ele **não** é a permutação Keccak-f[1600] completa e não é um ML-KEM. O foco do
> trabalho é caracterizar onde está o gargalo de latência: no processamento ou na interconexão.

**Pergunta de pesquisa:** em que medida o descarregamento de um núcleo simplificado inspirado em
Keccak para uma FPGA, numa plataforma MCU+FPGA de baixo custo, altera a latência de ponta a ponta,
e qual componente (processamento ou comunicação CPU–FPGA) domina essa latência?

## Plataforma e ferramentas

| Item | Versão |
|---|---|
| Placa | Arduino MKR Vidor 4000 (SAMD21 Cortex-M0+ a 48 MHz + Cyclone 10 LP 10CL016YU256C8G) |
| Síntese, timing e potência | Intel Quartus Prime Lite Edition 18.1 |
| Simulação | ModelSim – Intel FPGA Starter Edition 10.5b |
| Firmware | Arduino IDE 1.8.19 (biblioteca `Crypto` e cabeçalho `FPGA.h` da MKR Vidor 4000) |
| Modelo de referência | Python 3 |
| Apoio à codificação | Gemini 3.5 Pro (todo o código foi revisado e validado pela autora) |

## Estrutura do repositório

```
hardware/
  keccak.v                 núcleo combinacional simplificado (θ + χ, 256 bits)
  MKRVIDOR4000_top.v       topo: núcleo + banco de registradores JTAG + UART
  jtag_memory.v            banco de 16 registradores de 32 bits via Virtual JTAG
  jtag_interface.v         instância do IP sld_virtual_jtag
  uart_hex_publisher.v     publica a saída do núcleo pela UART
  PoC_AceleradorPQC.qpf    projeto do Quartus Prime
  sim/tb_keccak.v          testbench do ModelSim
firmware/
  baseline_cpu/            SHA3-256 completo em software (linha de base)
  hibrido_jtag/            ida e volta de 32 bits CPU–FPGA via Virtual JTAG
                           (inclui FPGA_Bitstream.h, carregado pela CPU)
tools/
  keccak_ref.py            modelo de referência (gabarito) do núcleo
  ttf_para_header.py       converte o .ttf do Quartus em FPGA_Bitstream.h
results/                   prints dos ensaios usados no TCC
```

## Como reproduzir

1. **Simulação:** no ModelSim, compile `hardware/keccak.v` e `hardware/sim/tb_keccak.v` e simule
   `tb_keccak`. Compare a saída com `python3 tools/keccak_ref.py`.
2. **Síntese:** abra `hardware/PoC_AceleradorPQC.qpf` no Quartus 18.1, compile e gere o arquivo
   `.ttf` (configuração em `results/03_geracao_ttf.png`).
3. **Bitstream:** rode `python3 tools/ttf_para_header.py` na pasta do `.ttf` para gerar o
   `FPGA_Bitstream.h`. O arquivo já gerado está em `firmware/hibrido_jtag/`.
4. **Linha de base:** grave `firmware/baseline_cpu` na placa e abra o monitor serial.
5. **Ciclo híbrido:** grave `firmware/hibrido_jtag` na placa e abra o monitor serial.

## Resultados principais

| Cenário | Latência | Referência de 250 µs |
|---|---|---|
| SHA3-256 completo em software (Cortex-M0+) | ~1375 µs (medida) | Não atende |
| Ida e volta de 32 bits CPU–FPGA via Virtual JTAG | ~390 µs (medida) | Não atende |
| Lógica do núcleo simplificado | ordem de nanossegundos (estimada) | — |
| Transferência SPI a 8 MHz, estado de 256 bits | ~64 µs (estimativa analítica) | Atenderia |
| Transferência SPI a 8 MHz, estado de 1600 bits | ~400 µs (estimativa analítica) | Não atenderia |

**Conclusão:** nas condições ensaiadas, a latência é dominada pela **interconexão CPU–FPGA**, e não
pelo processamento. O projeto completo ocupa 47% dos elementos lógicos da FPGA (7.210 / 15.408).

## Limitações

- O núcleo é simplificado (1 rodada, 256 bits). A verificação funcional foi feita só em simulação.
  No ensaio físico, o valor devolvido pela FPGA não foi registrado: o campo `DATA` do monitor serial
  mostra o *payload* enviado.
- O atraso de 13,172 ns reportado pelo Timing Analyzer pertence ao *hub* JTAG, e não ao núcleo.
  Por isso a latência da lógica é tratada como ordem de grandeza.
- Os valores para SPI são estimativas analíticas: a interface SPI não foi implementada.
- Não há tratamento estatístico formal (os resultados mostram apenas a faixa observada).
- Os 250 µs são uma referência de ordem de grandeza, e não um requisito normativo para o ML-KEM.

## Publicação

OLIVEIRA, M. C. R.; SOUZA, L. B. F. Análise de viabilidade de um acelerador PQC para Open RAN: uma
prova de conceito via co-design de hardware/software. In: **ERAD-NE 2026**. Porto Alegre: SBC, 2026.
DOI: [10.5753/erad-ne.2026.25019](https://doi.org/10.5753/erad-ne.2026.25019)

## Licença

Apache 2.0. Veja [LICENSE](LICENSE).
