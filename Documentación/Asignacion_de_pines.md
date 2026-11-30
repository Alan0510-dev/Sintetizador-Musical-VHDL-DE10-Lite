# Asignación de pines — DE10-Lite

Tarjeta objetivo: Terasic DE10-Lite, FPGA MAX 10 `10M50DAF484C7G`.

## Señales externas del proyecto

| Señal del top | Pin FPGA | Conector / función |
|---|---|---|
| `CLOCK_50` | `PIN_P11` | Reloj de 50 MHz |
| `KEY[0]` | `PIN_B8` | Reset activo en bajo |
| `KEY[1]` | `PIN_A7` | Acción contextual |
| `I2C_SDA` | `PIN_V10` | JP1 pin 1, GPIO[0] |
| `I2C_SCL` | `PIN_W10` | JP1 pin 2, GPIO[1] |
| `AUDIO_PWM` | `PIN_V8` | JP1 pin 5, GPIO[4] |

## Switches

| Switch | Pin FPGA | Función |
|---|---|---|
| SW0 | PIN_C10 | Tempo bit 0 |
| SW1 | PIN_C11 | Tempo bit 1 |
| SW2 | PIN_D12 | Valor ADSR bit 0 |
| SW3 | PIN_C12 | Valor ADSR bit 1 |
| SW4 | PIN_A12 | Volumen bit 0 |
| SW5 | PIN_B12 | Volumen bit 1 |
| SW6 | PIN_A13 | Volumen bit 2 |
| SW7 | PIN_A14 | Forma de onda |
| SW8 | PIN_B14 | Modo bit 0 |
| SW9 | PIN_F15 | Modo bit 1 |

## Alimentación en JP1

| JP1 | Función |
|---:|---|
| 29 | 3.3 V para VCC del PCF8575 |
| 30 | GND del PCF8575 y referencia común de audio |
| 11 | 5 V disponible en la tarjeta; no se usa para el amplificador en este diseño |
| 12 | GND |

Los pines de LED y displays HEX0–HEX5 están asignados directamente en `SINTETIZADOR_VLSI.qsf`.

**Importante:** las señales internas de cada módulo VHDL no tienen pines físicos propios. Quartus asigna pines únicamente a los puertos externos del módulo superior `top_sintetizador`.
