# Debug display interface

`processor_top` exports a 16-bit `debug_data` bus, a 3-bit `state_led` bus,
a `halt_led` bit, and four-digit seven-segment outputs. `debug_select` chooses
which internal value appears on `debug_data` and on the four hex digits.

| `debug_select` | `debug_data` |
|---|---|
| `0` | Zero-extended program counter |
| `1` | Current instruction register |
| `2` | Zero-extended FSM state (FETCH=0 through HALT=5) |
| `3` | Last arithmetic or logical ALU result |
| `4` | Register selected by `debug_reg_addr` (0–15) |
| `5` | Data-memory word selected by `debug_mem_addr` (0–255) |
| `6` | Halt status: 0 running, 1 halted |
| `7` | Zero (reserved) |

`state_led` always carries the FSM state. `halt_led` is high in HALT. Debug
register and memory reads do not disturb the two execution read ports.
An unwritten memory address has an unknown value in simulation.

`segments[6:0]` uses abcdefg bit order. `digit_enable[3:0]` scans the four
hex digits from the least significant nibble to the most significant nibble.
The default outputs are active low; `SEG_ACTIVE_LOW` and `DIGIT_ACTIVE_LOW`
parameters can invert either output. `REFRESH_DIV` is the number of input
clock cycles per digit (default 5000), so each digit is refreshed at
`clock_frequency / (4 * REFRESH_DIV)`. Choose it for the board clock.

The seven-segment controller uses the same input clock with a counter. It
does not generate a second clock. Board pin constraints and any different
digit/segment wiring still depend on the chosen FPGA board.
