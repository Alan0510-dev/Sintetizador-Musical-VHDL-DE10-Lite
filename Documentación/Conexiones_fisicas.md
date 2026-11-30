# Conexiones físicas del sintetizador

Este documento fija el cableado que corresponde al proyecto `SINTETIZADOR_VLSI`.

## 1. Dos teclados matriciales y PCF8575

Se conserva la distribución de 24 teclas acordada:

| Pin PCF8575 | Conexión |
|---|---|
| P00 | Teclado 1, fila 1 |
| P01 | Teclado 1, fila 2 |
| P02 | Teclado 1, fila 3 |
| P04 | Columna 1 de ambos teclados |
| P05 | Columna 2 de ambos teclados |
| P06 | Columna 3 de ambos teclados |
| P07 | Columna 4 de ambos teclados |
| P10 | Teclado 2, fila 1 |
| P11 | Teclado 2, fila 2 |
| P12 | Teclado 2, fila 3 |

Las filas 4 de ambos teclados quedan sin conectar. Las líneas P03 y P13–P17 quedan sin utilizar. La matriz lógica queda como seis filas por cuatro columnas.

El orden de cada teclado se interpreta por filas:
- Teclado 1: C4, C#4, D4, D#4; E4, F4, F#4, G4; G#4, A4, A#4, B4.
- Teclado 2: C5, C#5, D5, D#5; E5, F5, F#5, G5; G#5, A5, A#5, B5.

Si la numeración de los contactos de la cinta del teclado no coincide con el orden de filas/columnas asumido, la detección puede aparecer permutada; el código conserva el mapa lógico indicado.

## 2. Encabezado de 5 pines del módulo PCF8575

Visto con las etiquetas del módulo, el encabezado está rotulado `INT, SCL, SDA, VCC, GND`.

| Pin del módulo | Conectar a |
|---|---|
| INT | No se utiliza por el diseño; si ya está conectado a JP1 pin 3 / GPIO[2], puede permanecer como entrada sin uso |
| SCL | DE10-Lite JP1 pin 2 / GPIO[1] / PIN_W10 |
| SDA | DE10-Lite JP1 pin 1 / GPIO[0] / PIN_V10 |
| VCC | DE10-Lite JP1 pin 29 / 3.3 V |
| GND | DE10-Lite JP1 pin 30 / GND |

Dirección I2C configurada en el VHDL: `0x20` (`A2:A0 = 000`). Verifica que los puentes de dirección del módulo correspondan a esa dirección.

SDA debe tener pull-up a 3.3 V. Algunos módulos ya incorporan resistencias; si el tuyo no las tiene, se requiere una resistencia de aproximadamente 4.7 kOhm entre SDA y 3.3 V. No uses pull-ups a 5 V.

## 3. FPGA y alimentación del PCF8575

- La DE10-Lite se alimenta por su entrada normal y USB/adapter de la tarjeta.
- El PCF8575 recibe 3.3 V desde JP1 pin 29.
- El GND del PCF8575 va a JP1 pin 30.
- No conectes la salida de 5 V de la fuente externa al PCF8575 ni a una E/S de la FPGA.

## 4. Fuente externa y amplificador LM386

La fuente externa tipo módulo de protoboard se reserva exclusivamente para alimentar el amplificador, como se acordó.

1. Alimenta la entrada DC del módulo de fuente con un adaptador de corriente continua dentro del rango indicado por el propio módulo (aprox. 6.5–12 V DC). Nunca conectes la red de CA de la pared directamente al módulo.
2. Selecciona con sus jumpers la salida de 5 V.
3. Conecta la salida `+5 V` del módulo de fuente al pin `VCC` del amplificador LM386.
4. Conecta el `GND` de la fuente al `GND` de alimentación del amplificador.
5. La bocina de 8 ohm se conecta a los bornes de salida marcados `OUT` y `GND` del amplificador.
6. El potenciómetro integrado en la placa LM386 será el control físico de volumen. No se agrega otro potenciómetro externo.
7. No conectes el positivo de 5 V de esa fuente a la FPGA.

El amplificador mostrado está especificado para 5–12 V DC, canal mono y carga de 8 ohm. Se utiliza 5 V regulados.

## 5. Señal de audio desde la FPGA

- `AUDIO_PWM` sale por JP1 pin 5 / GPIO[4] / PIN_V8. Se deja GPIO[2] libre para no interferir si el cable INT del módulo ya está conectado.
- Conecta `AUDIO_PWM` a una resistencia de 1 kOhm en serie.
- Del otro extremo de la resistencia forma el nodo de audio.
- Conecta un capacitor de 22 nF entre ese nodo y GND.
- Lleva ese nodo a la entrada `IN` del módulo LM386.
- Une el GND de señal del amplificador con GND de la DE10-Lite (JP1 pin 30).

La unión de tierras es necesaria para que la entrada del amplificador tenga la misma referencia que la señal PWM. Esto no significa que la fuente externa alimente la FPGA: el positivo de 5 V sigue conectado únicamente al VCC del amplificador.

**No conectes la salida de la bocina ni los bornes `OUT/GND` del amplificador a la FPGA.** La salida del amplificador es para la bocina.

## 6. Control de volumen

Hay dos controles independientes:
- `SW[6:4]`: volumen digital dentro de la FPGA (silencio y cuatro niveles).
- Potenciómetro integrado en el LM386: volumen analógico general de la bocina.

El potenciómetro físico no sustituye al control digital requerido por la especificación.

## 7. Comprobaciones antes de energizar

- Comprueba continuidad de GND.
- Confirma que el VCC del PCF8575 sea 3.3 V.
- Confirma que la salida seleccionada para el LM386 sea 5 V.
- Comprueba que no exista un puente entre +5 V del amplificador y una E/S FPGA.
- Comprueba que SDA no tenga pull-up a 5 V.
- Comprueba que la bocina esté conectada únicamente a los bornes de salida del amplificador.
