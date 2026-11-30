# Sintetizador Musical Digital en VHDL — DE10-Lite

## 1. Descripción del proyecto

Este proyecto consiste en el diseño e implementación de un sintetizador musical digital utilizando VHDL y una tarjeta FPGA Terasic DE10-Lite, basada en el dispositivo Intel MAX 10.

El sistema permite generar notas musicales mediante síntesis digital, controlar diferentes parámetros de sonido, utilizar dos teclados matriciales, grabar y reproducir secuencias musicales e incorporar un metrónomo independiente.

El desarrollo se realizó mediante una arquitectura modular, separando las funciones de entrada, procesamiento, control y generación de audio.

## 2. Características principales

- Generación de notas musicales mediante síntesis digital directa (DDS).
- Generación de formas de onda cuadrada y triangular.
- Control mediante dos teclados matriciales 4×4.
- Comunicación con expansores de entradas y salidas PCF8575 mediante protocolo I²C.
- Configuración de envolvente ADSR (Attack, Decay, Sustain y Release).
- Control digital de volumen con cuatro niveles y silencio.
- Grabación y reproducción de secuencias musicales.
- Memoria para almacenar hasta 64 eventos musicales.
- Metrónomo digital con cuatro velocidades.
- Funcionamiento independiente y simultáneo del sintetizador y metrónomo.
- Generación de audio mediante PWM.

## 3. Hardware utilizado

| Componente | Función |
|---|---|
| Terasic DE10-Lite | Plataforma FPGA principal |
| Intel MAX 10 | Dispositivo lógico programable |
| 2 teclados matriciales 4×4 | Entrada de notas musicales |
| PCF8575 | Expansión de entradas y salidas mediante I²C |
| Módulo amplificador LM386 | Amplificación de la señal de audio |
| Bocina de 8 Ω | Reproducción del sonido |
| Filtro de salida | Acondicionamiento de la señal PWM |
| Fuente externa de 5 V | Alimentación de los módulos externos |

## 4. Arquitectura del sistema

El sintetizador utiliza una arquitectura modular organizada en las siguientes etapas:

1. **Entrada:** lectura de los teclados matriciales mediante el expansor PCF8575 y comunicación I²C.
2. **Control:** interpretación de las notas, selección de modos y administración de las funciones del sistema.
3. **Generación de sonido:** utilización de DDS para producir las frecuencias musicales y las formas de onda.
4. **Procesamiento de audio:** aplicación de envolvente ADSR y control de volumen.
5. **Secuenciación:** almacenamiento, grabación y reproducción de eventos musicales.
6. **Metrónomo y mezcla:** generación del pulso rítmico y combinación de las señales de audio.
7. **Salida:** generación de PWM y conexión con la etapa de amplificación.

## 5. Organización del repositorio

```text
Sintetizador-Musical-VHDL-DE10-Lite/
│
├── VHDL/
│   ├── I2C/
│   ├── TECLADO/
│   ├── DDS/
│   ├── CONTROL/
│   ├── AUDIO/
│   ├── INTERFAZ/
│   └── SECUENCIADOR/
│
├── Diagramas/
│   ├── Teclado/
│   └── QUARTUS_BDF/
│       ├── General/
│       ├── Modulos/
│       └── Subsistemas/
│
├── Documentacion/
│   ├── Asignacion_de_pines.md
│   ├── Conexiones_fisicas.md
│   ├── Controles_y_operacion.md
│   ├── project_manifest.json
│   └── Tabla_frecuencias.md
│
├── top_sintetizador.vhd
├── SINTETIZADOR_VLSI.qpf
├── SINTETIZADOR_VLSI.qsf
├── SINTETIZADOR_VLSI.sdc
└── README.md
```

## 6. Módulos principales

| Módulo | Responsabilidad |
|---|---|
| I2C | Comunicación con los expansores PCF8575 |
| TECLADO | Lectura, antirrebote y decodificación de notas |
| DDS | Generación digital de frecuencias y formas de onda |
| CONTROL | Administración de los modos y señales de control |
| AUDIO | Envolvente ADSR, volumen, mezcla, metrónomo y PWM |
| SECUENCIADOR | Memoria de eventos y reproducción de secuencias |
| INTERFAZ | Visualización de información mediante displays |
| TOP | Integración general de los módulos del sintetizador |

## 7. Compilación del proyecto

Para abrir y compilar el proyecto se requiere Quartus Prime Lite Edition.

Procedimiento:

1. Descargar o clonar el repositorio.
2. Abrir Quartus Prime Lite.
3. Seleccionar **File → Open Project**.
4. Localizar el archivo `SINTETIZADOR_VLSI.qpf`.
5. Verificar que los archivos fuente y las asignaciones de pines estén disponibles.
6. Ejecutar **Processing → Start Compilation**.
7. Una vez finalizada la compilación, utilizar el programador de Quartus para cargar el archivo `.sof` generado en la FPGA DE10-Lite.

## 8. Pruebas y funcionamiento

Durante la validación en hardware se comprobaron las siguientes funciones:

- Lectura de ambos teclados.
- Generación de frecuencias musicales.
- Selección de formas de onda.
- Ajuste de volumen.
- Funcionamiento de la envolvente ADSR.
- Grabación y reproducción de secuencias.
- Funcionamiento del metrónomo.
- Mezcla del sintetizador y metrónomo de manera independiente y simultánea.
- Reproducción de audio mediante la etapa de amplificación externa.

Las pruebas permitieron verificar el funcionamiento integrado de los principales módulos del sistema.

## 9. Documentación adicional

En la carpeta `Diagramas` se encuentran los diagramas de bloques y subsistemas utilizados durante el desarrollo.

En la carpeta `Documentacion` se incluyen los archivos relacionados con las asignaciones de pines, conexiones físicas, operación del sistema, manifiesto y frecuencias musicales.

## 10. Tecnologías utilizadas

- VHDL.
- FPGA Intel MAX 10.
- Tarjeta Terasic DE10-Lite.
- Quartus Prime Lite.
- Protocolo de comunicación I²C.
- Modulación por ancho de pulso (PWM).
- Síntesis digital directa (DDS).

---

**Proyecto académico: Sintetizador Musical Digital en FPGA DE10-Lite.**
