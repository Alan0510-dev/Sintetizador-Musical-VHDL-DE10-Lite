# Sintetizador Musical VHDL — DE10-Lite

Primera entrega del proyecto de sintetizador musical implementado en VHDL para la tarjeta Terasic DE10-Lite (MAX 10).

## Entrega 1: interfaz I²C y teclado

Esta publicación reúne los módulos responsables de leer dos teclados matriciales mediante un expansor PCF8575, estabilizar las teclas detectadas y convertirlas en identificadores de nota.

### Estructura

```text
VHDL/
├── I2C/
│   ├── i2c_master.vhd
│   └── pcf8575_driver.vhd
└── TECLADO/
    ├── teclado_scan.vhd
    ├── antirrebote.vhd
    └── decodificador_notas.vhd

Diagramas/
└── Teclado/
    └── diagrama_teclado.md
```

### Descripción de los módulos

| Archivo | Responsabilidad |
|---|---|
| `i2c_master.vhd` | Implementa el maestro I²C para las operaciones de lectura y escritura. |
| `pcf8575_driver.vhd` | Gestiona las transacciones con el expansor PCF8575 y utiliza `i2c_master`. |
| `teclado_scan.vhd` | Realiza el barrido de seis filas y obtiene el estado de las columnas. |
| `antirrebote.vhd` | Estabiliza las 24 señales de tecla detectadas durante varios barridos. |
| `decodificador_notas.vhd` | Convierte el vector de 24 teclas en un identificador de nota, señal de compuerta y pulso de retrigger. |

### Parámetros de diseño

- FPGA objetivo: MAX 10 `10M50DAF484C7G` de la Terasic DE10-Lite.
- Reloj del sistema: 50 MHz.
- Frecuencia I²C configurada por defecto: 100 kHz.
- Expansor de E/S: PCF8575, dirección de 7 bits `0x20` por defecto.
- Matriz lógica: seis filas por cuatro columnas, para 24 teclas.
- Rango lógico de notas: C4–B5.

### Flujo funcional

1. `i2c_master` genera las transacciones I²C.
2. `pcf8575_driver` proporciona la interfaz de control del PCF8575.
3. `teclado_scan` activa una fila a la vez, lee las columnas y construye el vector de 24 teclas.
4. `antirrebote` estabiliza el vector de teclas.
5. `decodificador_notas` selecciona una nota y genera las señales de control correspondientes.

### Verificación reportada

En las pruebas físicas reportadas para el proyecto integrado en la DE10-Lite:

- Los dos teclados fueron reconocidos por la interfaz.
- Las pulsaciones provocaron cambios en la frecuencia mostrada en los displays.
- Se comprobaron notas de ambas octavas.

Estas observaciones corresponden a pruebas del sistema integrado. Esta primera entrega contiene únicamente el subsistema I²C/teclado y no incluye todavía el nivel superior ni todos los módulos necesarios para compilar el sintetizador completo de forma independiente.

### Integración posterior

Los siguientes avances incorporarán el nivel superior y los demás subsistemas del sintetizador: DDS, generación de ondas, ADSR, volumen, metrónomo, memoria de eventos, secuenciador y salida de audio PWM.

## Diagramas

El archivo `Diagramas/Teclado/diagrama_teclado.md` contiene el diagrama funcional del subsistema en sintaxis Mermaid.
