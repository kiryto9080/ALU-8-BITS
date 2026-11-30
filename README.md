# ALU combinacional de 8 bits (VHDL)

ALU de 8 bits escrita en VHDL para RapidRTL (sin `entity` ni `generate`).
Implementa un sumador ripple-carry bit a bit compartido para las
operaciones aritméticas.

## Puertos

| Señal | Dirección | Ancho | Descripción |
|-------|-----------|-------|-------------|
| A     | Entrada   | 8     | Operando A |
| B     | Entrada   | 8     | Operando B |
| OP    | Entrada   | 4     | Código de operación |
| Y     | Salida    | 8     | Resultado |
| Z     | Salida    | 1     | Cero (Y = 0) |
| N     | Salida    | 1     | Negativo (Y[7]) |
| C     | Salida    | 1     | Acarreo (solo aritméticas) |
| V     | Salida    | 1     | Desbordamiento con signo (solo aritméticas) |

## Operaciones

| OP   | Operación | Resultado |
|------|-----------|-----------|
| 0000 | ADD | A + B |
| 0001 | SUB | A − B |
| 0010 | INC | A + 1 |
| 0011 | DEC | A − 1 |
| 0100 | AND | A and B |
| 0101 | OR  | A or B |
| 0110 | XOR | A xor B |
| 0111 | NOT | not A |
| 1000 | SHL | A << 1 |
| 1001 | SHR | A >> 1 (lógico) |
| 1010 | EQ  | 1 si A = B (sin signo) |
| 1011 | GT  | 1 si A > B (sin signo) |
| 11xx | —   | 0 |

## Notas de diseño

- **Bloque 1:** unidad aritmética compartida. La resta se hace como
  A + not(B) + 1 (complemento a 2).
- **Bloque 2:** unidad lógica.
- **Bloque 3:** desplazamientos de 1 bit.
- **Bloque 4:** comparador sin signo.
- **Bloque 5:** multiplexor de salida y banderas.
- En SUB/DEC, C = 1 significa que **no** hubo préstamo (A ≥ B).
- C y V valen 0 en operaciones no aritméticas.
