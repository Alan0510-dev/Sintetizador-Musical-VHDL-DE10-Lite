# Operación del sintetizador

## Selección de modo — SW[9:8]

| SW[9:8] | Modo |
|---|---|
| 00 | Interpretación |
| 01 | Grabación |
| 10 | Reproducción |
| 11 | Configuración |

## Controles

| Control | Función |
|---|---|
| KEY0 | Reset general activo en bajo |
| KEY1 en Interpretación | Activa/desactiva el metrónomo |
| KEY1 en Grabación | Inicia/detiene la grabación |
| KEY1 en Reproducción | Inicia/detiene la reproducción |
| KEY1 en Configuración | Avanza el parámetro ADSR que se está ajustando |

## Forma de onda — SW7

- 0: cuadrada.
- 1: triangular.

## Volumen digital — SW[6:4]

- 000: silencio.
- 001: 25 %.
- 010: 50 %.
- 011: 75 %.
- 100: 100 %.
- 101–111: se tratan como 100 %.

## Tempo — SW[1:0]

- 00: 60 BPM.
- 01: 90 BPM.
- 10: 120 BPM.
- 11: 150 BPM.

## Nueva vista de frecuencia (SW3)

En modos Interpretación (00), Grabación (01) y Reproducción (10):

- SW3=0: interfaz original (HEX1/HEX0 nota hexadecimal, HEX2 modo, HEX3 forma de onda, HEX4 volumen y HEX5 tempo).
- SW3=1: HEX3..HEX0 muestran **la frecuencia nominal de la última nota tocada o reproducida**, redondeada a hercios (Hz). HEX4 muestra el valor del volumen digital; HEX5 muestra el modo.
- Al arrancar, si SW3=1 y no se ha tocado una nota, se muestra `0000` en HEX3..HEX0.
- DO4 = `0262`; LA4 = `0440`; DO5 = `0523`; SI5 = `0988`.
- La frecuencia se conserva después de soltar la tecla, hasta tocar otra o resetear con KEY0.
- La frecuencia es el objetivo DDS para la nota, no una medición física de la señal.
- En modo Configuración (SW9:8=11) se fuerza la vista original y **SW[3:2] sigue sirviendo para configurar ADSR**; no se altera su operación.

## Parámetros ADSR

En modo Configuración, KEY1 recorre cíclicamente:
1. Attack
2. Decay
3. Sustain
4. Release

`SW[3:2]` selecciona uno de cuatro valores para el parámetro actualmente seleccionado.

| Selección SW[3:2] | Attack | Decay | Sustain | Release |
|---|---:|---:|---:|---:|
| 00 | 5 ms | 10 ms | 25 % | 10 ms |
| 01 | 20 ms | 30 ms | 50 % | 50 ms |
| 10 | 50 ms | 60 ms | 75 % | 100 ms |
| 11 | 100 ms | 100 ms | 100 % | 250 ms |

## Displays y LEDs

- HEX0–HEX1: identificador hexadecimal de la nota (00–17).
- HEX2: modo.
- HEX3: forma de onda.
- HEX4: nivel de volumen.
- HEX5: tempo; en Configuración muestra el parámetro ADSR seleccionado.
- LEDR0: nota activa.
- LEDR1: error I2C detectado.
- LEDR2: grabación activa.
- LEDR3: reproducción activa.
- LEDR4: metrónomo activo.
- LEDR5: onda triangular seleccionada.
- LEDR[7:6]: modo.
- LEDR8: actividad de barrido del teclado.
- LEDR9: transacción I2C ocupada.

Para grabar una melodía: activa primero el metrónomo en Interpretación si lo deseas, cambia a Grabación y presiona KEY1. Toca las notas y vuelve a presionar KEY1 para finalizar. Después cambia a Reproducción y presiona KEY1. La memoria almacena hasta 64 eventos de nota o silencio con duración en milisegundos.
