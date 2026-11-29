# CPU architecture

`processor_top` connects `cpu` to `debug_display`. `cpu` connects the program
counter, instruction memory, control unit, register file, ALU, and data memory.
The instruction register (`ir`), ALUOut register (`alu_result_reg`), and memory
data register (`mdr`) are inside `cpu.v`.

The datapath is 16 bits wide. Instruction and data memories each have 256 words
of 16 bits, addressed by eight bits. The register file has sixteen 16-bit
registers. Reset is synchronous and active high for the PC, control state, and
register file. Data memory is not reset and an unwritten location is unknown in
simulation.

## Timing and data flow

1. In FETCH, instruction memory reads the current PC address asynchronously.
   At the rising edge, `ir` captures that instruction and the PC increments.
2. In DECODE, fields of `ir` select source registers. Register reads are
   asynchronous and settle during this cycle.
3. In EXECUTE, the ALU performs arithmetic or logic, or a jump may load the PC.
   `alu_result_reg` captures an ALU result at the rising edge for ALU opcodes.
4. For LOAD or STORE, MEMORY accesses the direct address in `ir[7:0]`.
   LOAD captures the asynchronous memory read in `mdr`; STORE writes memory
   at the rising edge.
5. In WB, the control unit selects `alu_result_reg`, `mdr`, or the zero-extended
   immediate. The register file writes the selected value at the rising edge.
6. HALT holds the FSM and PC until reset.

There is no ALU-based address calculation for memory instructions: the address
is the eight-bit absolute address encoded in the instruction. Instruction
memory is initialized from a selected `.mem` file. `PROGRAM_FILE` names that
file and `PROGRAM_LAST_ADDR` gives its last populated address. The simulation
runner sets its working directory to `src`, so relative paths are resolved there.

Debug reads of a selected register and data-memory address use separate
asynchronous read ports. They do not change CPU execution. See
[`debug.md`](debug.md) for the display selector.
