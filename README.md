# 16-bit multi-cycle CPU

This repository implements the supplied mini-project brief in Verilog. The CPU
has 16-bit instructions and data, a six-state controller, arithmetic and logic
operations (including NOT), load/store, jump, halt, and a debug output interface.
The implementation is verified in simulation with Icarus Verilog. The repository
also contains a Nexys A7-100T board wrapper and an
[academic project report](output/pdf/16bit_multicycle_cpu_academic_report.pdf).

**Current status:** All 14 self-checking testbenches pass. Vivado synthesis,
timing closure, bitstream generation, and physical-board operation have not yet
been verified.

## At a glance

| Property | Implemented design |
|---|---|
| Data and instruction width | 16 bits; fixed-length instructions |
| Registers | 16 general-purpose 16-bit registers (R0-R15); R0 is writable |
| Memories | 256 x 16-bit instruction words and 256 x 16-bit data words |
| Addresses | 8-bit absolute word addresses |
| Controller | FETCH, DECODE, EXECUTE, MEMORY, WB, HALT |
| Execution | Non-pipelined; one instruction takes 3-5 enabled clock cycles |
| Debug | Selectable 16-bit bus, four hexadecimal digits, state and halt LEDs |

The CPU uses a single clock. A `cpu_en` pulse advances its state and
architectural data; the FPGA wrapper uses a counter to produce this pulse
without generating a second clock.

## Where to look

| Path | Purpose |
|---|---|
| [`16bit-multicycle-cpu/src/`](16bit-multicycle-cpu/src/) | Synthesizable CPU, memories, and debug selector |
| [`16bit-multicycle-cpu/programs/`](16bit-multicycle-cpu/programs/) | Small machine-code test programs |
| [`16bit-multicycle-cpu/tb/`](16bit-multicycle-cpu/tb/) | Self-checking unit and CPU testbenches |
| [`docs/isa.md`](16bit-multicycle-cpu/docs/isa.md) | Exact opcode and instruction formats |
| [`docs/architecture.md`](16bit-multicycle-cpu/docs/architecture.md) | Datapath and state timing |
| [`docs/debug.md`](16bit-multicycle-cpu/docs/debug.md) | Debug selector and readback |
| [`docs/verification.md`](16bit-multicycle-cpu/docs/verification.md) | Simulation results and waveform |
| [`docs/vivado_nexys_a7.md`](16bit-multicycle-cpu/docs/vivado_nexys_a7.md) | Vivado and Nexys A7-100T setup |
| [`output/pdf/`](output/pdf/) | Full academic report |

The instruction register, ALUOut register, and memory data register are inside
`src/cpu.v`. The default `src/program.mem` exercises the processor. The five-
instruction example from the brief is `programs/spec_example.mem`.

## Quick start: run the simulations

Install [Icarus Verilog](https://steveicarus.github.io/iverilog/) so `iverilog`
and `vvp` are on `PATH`. From the repository root in PowerShell:

```powershell
cd .\16bit-multicycle-cpu
.\run_tests.bat
```

The final line should be `===== ALL 14 TESTBENCHES PASSED =====`. To inspect
the example run, open `sim/spec_example.vcd` in GTKWave if installed. The
PowerShell renderer can regenerate the PNG from that VCD:

```powershell
gtkwave .\sim\spec_example.vcd
.\tools\render_waveform.ps1
```

![Simulation waveform for the five-instruction example](16bit-multicycle-cpu/sim/spec_example_waveform.png)

The test script runs from `src/` because memory file paths are relative to the
simulator's working directory. It writes compiled simulations and logs into
`sim/`. `tb_cpu.v` writes the example waveform there too. To run just the
example manually from `src/`:

```powershell
iverilog -g2012 -s tb_cpu -o ../sim/cpu.vvp *.v ../tb/tb_cpu.v
vvp ../sim/cpu.vvp
```

The tests cover the ALU, program counter, instruction and data memories,
register file, controller, CPU programs, debug selector, seven-segment scanner,
processor integration, and FPGA wrapper. The example test checks `R1 = 5`,
`R2 = 3`, `R3 = 8`, `data_memory[0] = 8`, and stable HALT behavior. See
[verification.md](16bit-multicycle-cpu/docs/verification.md) for results.

## Architecture and instruction set

`fpga_top` connects board pins to `processor_top`. `processor_top` connects
`cpu` to the debug selector and seven-segment controller. Inside `cpu`, the
program counter, instruction memory, register file, ALU, data memory, and
control unit share the six-state execution sequence:

| State | Main action |
|---|---|
| FETCH | Capture the instruction in IR and increment PC. |
| DECODE | Select source registers. |
| EXECUTE | Compute an ALU result or take a jump. |
| MEMORY | Read data for LOAD or write data for STORE. |
| WB | Write an ALU result, loaded word, or immediate to a register. |
| HALT | Hold execution until reset. |

Each instruction is one 16-bit word, with its opcode in bits `[15:12]`.
The implemented operations are `NOP`, `ADD`, `SUB`, `AND`, `OR`, `XOR`,
`SHL`, `SHR`, `MOVI`, `LOAD`, `STORE`, `JZ`, `JMP`, `NOT`, and `HALT`.
Opcode `E` is unsupported and enters HALT. `JZ` and `NOP` are implemented
extensions to the supplied mini-project scope. Arithmetic wraps at 16 bits;
there are no stored status flags. For encodings and cycle counts, see
[isa.md](16bit-multicycle-cpu/docs/isa.md).

The five-instruction example is
[`programs/spec_example.mem`](16bit-multicycle-cpu/programs/spec_example.mem):

```text
8105    MOVI  R1, 5
8203    MOVI  R2, 3
1312    ADD   R3, R1, R2
A300    STORE R3, 0
F000    HALT
```

## Debug output

`processor_top` provides a 16-bit `debug_data` bus selected by `debug_select`,
plus `state_led`, `halt_led`, and multiplexed four-digit seven-segment outputs.
Independent addresses select a register and data-memory location to inspect
without using the CPU's execution read ports.

| `debug_select` / board `SW[2:0]` | Displayed value |
|---|---|
| `0` | Program counter |
| `1` | Current instruction register |
| `2` | FSM state |
| `3` | Last arithmetic or logical ALU result |
| `4` | Register selected by `SW[6:3]` |
| `5` | Data-memory word selected by `SW[10:3]` |
| `6` | HALT status |
| `7` | Zero (reserved) |

On the board wrapper, `LED[2:0]` shows the state, `LED[3]` shows HALT,
and `BTNC` resets the CPU. The default divider advances **ten FSM states
per second** from the 100 MHz input clock. See
[debug.md](16bit-multicycle-cpu/docs/debug.md) for display polarity and
signal details.

`fpga_top.v` and `constraints/nexys_a7_100t.xdc` target the Nexys A7-100T.
Follow [vivado_nexys_a7.md](16bit-multicycle-cpu/docs/vivado_nexys_a7.md)
for the Vivado project and lab steps. Add `src/program.mem` as a Vivado
memory file so `$readmemh` can initialize instruction memory. The board
wrapper passes its Icarus testbench, but synthesis, timing, bitstream, and
physical demonstration still need verification.

## Current limitations

Data memory is not reset or initialized, so an unwritten location reads as
unknown in simulation. The ISA has no status flags, relative branches, or
variable shift amounts. A push-button single-step mode, UART output, and a
computer dashboard are not implemented. These are possible future extensions,
not features of the current RTL.
