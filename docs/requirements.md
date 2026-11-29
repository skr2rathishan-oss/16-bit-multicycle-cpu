# Supplied mini-project scope

The supplied project brief calls for a 16-bit multicycle Verilog CPU with a
custom ISA, a six-state FSM, ADD/SUB, AND/OR/XOR/NOT, SHL/SHR, MOVI,
LOAD/STORE, JMP/HALT, a real-time debug display, and testbench verification.
Its execution example is `MOVI R1,5; MOVI R2,3; ADD R3,R1,R2; STORE R3,0;
HALT` with R3 and data memory address 0 both equal to 8. The brief lists
conditional branches, status flags, and other extensions as future work.

This implementation provides those operations and a board-independent
four-digit hex debug display interface. The documented ISA also includes
NOP and JZ as extensions already present in the codebase. The brief does
not set a register count, so the current 16-register encoding is retained.

The older top-level `CLAUDE.md` and previous README described a larger
FPGA/UART project. Those features need a board and a separate expanded
scope; they are not acceptance criteria for the supplied mini-project brief.
