# Verification results

Run from `16bit-multicycle-cpu` in PowerShell:

```powershell
.\run_tests.bat
.\tools\render_waveform.ps1
gtkwave .\sim\spec_example.vcd
```

On 2026-11-29, Icarus Verilog compiled and ran all 14 self-checking
testbenches with zero failures. The final runner line was
`ALL 14 TESTBENCHES PASSED`. Each test log is saved under `sim/`.

The supplied five-instruction example is encoded in
`programs/spec_example.mem`. Its CPU test checked R1=5, R2=3, R3=8,
data memory address 0=8, instruction F000 in HALT, and stable state,
PC, register, and memory values for three additional clocks.

Other tests cover the ALU operations and supplied arithmetic examples,
register file, PC, both memories, controller, NOT and JMP programs, an
extended program with LOAD/STORE and conditional branches, debug selection,
active-low/active-high seven-segment scanning, and the Nexys A7 board wrapper
with its slowed clock-enable execution.

`sim/spec_example.vcd` is the full waveform. The image below was rendered
from that VCD. It shows each instruction through the FSM and the ADD result
`0008` held in ALUOut.

![CPU specification example waveform](../sim/spec_example_waveform.png)

Simulation verifies RTL behavior. FPGA synthesis, timing, bitstream, and
board wiring are separate steps once a specific board is selected.
