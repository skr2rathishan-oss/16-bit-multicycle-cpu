# Vivado setup for Nexys A7-100T

The board wrapper is `src/fpga_top.v`. It uses the board's 100 MHz clock,
center button, eleven switches, four LEDs, and four of the eight seven-
segment digits. `constraints/nexys_a7_100t.xdc` maps these ports to pins.
The FPGA part is `xc7a100tcsg324-1`.

## Prepare the project before the lab

1. Open Vivado and choose **Create Project** → **RTL Project**.
2. Select the **Nexys A7-100T** board. If its board definition is absent,
   use **Parts** and select `xc7a100tcsg324-1`.
3. Add every `.v` file in `src/` as **Design Sources**. Set `fpga_top`
   as the design top (right-click it → **Set as Top**).
4. Add `src/program.mem` as a **Memory File** to the design source set.
   `instruction_memory.v` reads it with `$readmemh("program.mem", ...)`.
5. Add `constraints/nexys_a7_100t.xdc` as a **Constraints** file.
6. Add `tb/tb_fpga_top.v` as a **Simulation Source** and set it as the
   simulation top. Do not add testbenches to Design Sources.
7. Run **Behavioral Simulation** for at least 1.3 microseconds. The Tcl
   console should print `ALL FPGA TOP TESTS PASSED`.
8. Choose **Open Elaborated Design → Schematic** to inspect the RTL
   structure. Choose **Run Synthesis → Open Synthesized Design → Schematic**
   to inspect the mapped FPGA logic and utilization.
9. Run **Implementation**, check the timing summary and DRC messages,
   then choose **Generate Bitstream**. Save the generated `.bit` file.

Icarus simulation passes locally, but Vivado synthesis, implementation,
timing, and bitstream generation must be checked in your Vivado installation.
If Vivado reports that `program.mem` cannot be found, confirm it appears in
the project as a Memory File, then rerun simulation/synthesis.

## Controls on the board

- Press and release **BTNC** after programming to reset and start the CPU.
- **SW[2:0]** selects what the four-digit display shows: 0 PC, 1 instruction,
  2 FSM state, 3 last ALU result, 4 selected register, 5 selected data-memory
  word, 6 HALT status.
- **SW[10:3]** is the memory address for selection 5. Its low four bits,
  **SW[6:3]**, select the register number for selection 4.
- **LED[2:0]** shows the FSM state (0 FETCH through 5 HALT); **LED[3]**
  lights in HALT. The four rightmost seven-segment digits show hex.
- The CPU advances ten FSM states per second by default. The 100 MHz clock
  continues to drive the display; a clock-enable pulse advances the CPU.
  The default program reaches HALT after a few seconds.

## In the lab

1. Put the Nexys A7 power-source jumper **JP3** in **USB** position.
2. Connect a data-capable Micro-USB cable from the laptop to **J6 PROG/UART**
   on the board. Turn on the board power switch.
3. In Vivado choose **Open Hardware Manager → Open Target → Auto Connect**.
4. Choose **Program Device** and select the generated `.bit` file.
5. Press **BTNC** to start the CPU. Use the switches and LEDs as listed above.

JTAG programming is volatile: the design is lost when board power is removed.
The official pin source is [Digilent's Nexys A7-100T Master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc).
