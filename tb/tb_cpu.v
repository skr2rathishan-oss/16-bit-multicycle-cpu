
`timescale 1ns / 1ps

module tb_cpu;

    reg clk;
    reg reset;

    wire [7:0] debug_pc;
    wire [15:0] debug_instruction;
    wire [2:0] debug_state;
    wire [15:0] debug_alu_result;

    // Instantiate CPU
    cpu #(
        .PROGRAM_FILE("../programs/spec_example.mem"),
        .PROGRAM_LAST_ADDR(4)
    ) uut (
        .clk(clk),
        .reset(reset),
        .cpu_en(1'b1),
        .debug_reg_addr(4'd0),
        .debug_mem_addr(8'd0),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction),
        .debug_state(debug_state),
        .debug_alu_result(debug_alu_result),
        .debug_register(),
        .debug_memory_data(),
        .debug_halted()
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        $dumpfile("../sim/spec_example.vcd");
        $dumpvars(0, tb_cpu);

        // Apply synchronous reset
        @(posedge clk);
        @(negedge clk);
        reset = 0;

        // Wait until CPU reaches HALT state
        wait (debug_state == 3'd5);
        #1;

        // Check Register R1
        if (uut.rf.registers[1] !== 16'd5)
            $fatal(1, "R1 TEST FAILED");
        else
            $display("R1 TEST PASSED");

        // Check Register R2
        if (uut.rf.registers[2] !== 16'd3)
            $fatal(1, "R2 TEST FAILED");
        else
            $display("R2 TEST PASSED");

        // Check Register R3
        if (uut.rf.registers[3] !== 16'd8)
            $fatal(1, "ALU RESULT TEST FAILED");
        else
            $display("ALU RESULT TEST PASSED");

        // The specification example stores R3 at address zero.
        if (uut.dmem.memory[8'h00] !== 16'd8)
            $fatal(1, "MEMORY STORE TEST FAILED");
        else
            $display("MEMORY STORE TEST PASSED");

        // Check final instruction
        if (debug_instruction !== 16'hF000)
            $fatal(1, "HALT INSTRUCTION FAILED");
        else
            $display("HALT INSTRUCTION PASSED");

        begin : check_halt_hold
            reg [7:0] halted_pc;
            halted_pc = debug_pc;
            repeat (3) @(posedge clk);
            #1;
            if (debug_state !== 3'd5 || debug_pc !== halted_pc ||
                uut.rf.registers[3] !== 16'd8 ||
                uut.dmem.memory[8'h00] !== 16'd8)
                $fatal(1, "HALT HOLD FAILED");
            $display("HALT HOLD PASSED");
        end

        $display("ALL CPU TESTS PASSED");
        $finish;
    end

    // Timeout protection
    initial begin
        #1000;
        $fatal(1, "CPU SIMULATION TIMEOUT");
    end

endmodule
