# Subsistema de teclado

```mermaid
flowchart LR
    K1["Teclado 1<br/>3 filas usadas"] --> P["PCF8575"]
    K2["Teclado 2<br/>3 filas usadas"] --> P
    P <-->|"I2C"| I["pcf8575_driver<br/>i2c_master"]
    I --> SC["teclado_scan<br/>barrido de 6 filas"]
    SC --> DB["antirrebote<br/>5 barridos estables"]
    DB --> DEC["decodificador_notas<br/>24 bits"]
    DEC --> OUT["nota_id, gate, retrigger"]
```
