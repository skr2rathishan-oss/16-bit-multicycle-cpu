# Instruction set

This is the implemented 16-bit ISA for the project requirements. Each instruction is
one 16-bit word. The most significant four bits, `instruction[15:12]`, are the opcode.
The register file has sixteen 16-bit registers, R0 through R15. R0 is writable.
Arithmetic wraps at 16 bits. Addresses are absolute word addresses from 0 to 255.

## Encodings

Hex words below use one hex digit per four-bit register field. `d` is the destination
register, `s` and `t` are source registers, `ii` is an 8-bit unsigned immediate, and
`aa` is an 8-bit address. Unused fields should be written as zero.

| Opcode | Assembly form | 16-bit hex form | Effect |
|---|---|---|---|
| `0` | `NOP` | `0000` | Do nothing |
| `1` | `ADD Rd, Rs, Rt` | `1dst` | `Rd = Rs + Rt` |
| `2` | `SUB Rd, Rs, Rt` | `2dst` | `Rd = Rs - Rt` |
| `3` | `AND Rd, Rs, Rt` | `3dst` | `Rd = Rs & Rt` |
| `4` | `OR Rd, Rs, Rt` | `4dst` | `Rd = Rs \| Rt` |
| `5` | `XOR Rd, Rs, Rt` | `5dst` | `Rd = Rs ^ Rt` |
| `6` | `SHL Rd, Rs` | `6ds0` | `Rd = Rs << 1` |
| `7` | `SHR Rd, Rs` | `7ds0` | `Rd = Rs >> 1`, logical shift |
| `8` | `MOVI Rd, imm8` | `8dii` | `Rd = zero_extend(imm8)` |
| `9` | `LOAD Rd, addr8` | `9daa` | `Rd = data_memory[addr8]` |
| `A` | `STORE Rs, addr8` | `Asaa` | `data_memory[addr8] = Rs` |
| `B` | `JZ Rs, addr8` | `Bsaa` | If `Rs == 0`, set PC to `addr8` |
| `C` | `JMP addr8` | `C0aa` | Set PC to `addr8` |
| `D` | `NOT Rd, Rs` | `Dds0` | `Rd = ~Rs` (all 16 bits) |
| `F` | `HALT` | `F000` | Stop until reset |

Opcode `E` is unsupported and enters HALT. `JZ` and `NOP` are useful extensions to
the supplied requirements. Status flags and relative branches are not part of this ISA.

Examples: `1312` means `ADD R3, R1, R2`; `8105` means `MOVI R1, 5`;
`A300` means `STORE R3, 0`; `D210` means `NOT R2, R1`.

## Cycle paths

Every instruction starts in FETCH, then DECODE, then EXECUTE. A state lasts one
clock cycle. The next state depends on the opcode:

| Instruction class | State path | Cycles |
|---|---|---:|
| NOP, JZ, JMP, HALT | FETCH → DECODE → EXECUTE → next instruction or HALT | 3 |
| ALU operations, NOT, MOVI | FETCH → DECODE → EXECUTE → WB → FETCH | 4 |
| LOAD | FETCH → DECODE → EXECUTE → MEMORY → WB → FETCH | 5 |
| STORE | FETCH → DECODE → EXECUTE → MEMORY → FETCH | 4 |

The PC increments during FETCH. A taken jump replaces the PC in EXECUTE. A jump
target is an absolute instruction-memory address, not an offset from the PC.
