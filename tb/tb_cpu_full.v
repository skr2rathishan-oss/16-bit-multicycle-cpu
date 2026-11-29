
`timescale 1ns / 1ps

module tb_cpu_full;

    reg clk = 0;
    reg reset = 1;

    wire [7:0] debug_pc;
    wire [15:0] debug_instruction;
    wire [2:0] debug_state;
    wire [15:0] debug_alu_result;

    cpu #(.PROGRAM_FILE("../program_full.mem")) uut (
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

    always #5 clk = ~clk;

    initial begin
        @(negedge clk);
        reset = 0;

        wait (debug_state === 3'd5);
        #1;

        if (uut.rf.registers[3] !== 16'd13)
            $fatal(1, "ADD FAILED");

        if (uut.rf.registers[4] !== 16'd10)
            $fatal(1, "SUB FAILED");

        if (uut.rf.registers[5] !== 16'd2)
            $fatal(1, "AND FAILED");

        if (uut.rf.registers[6] !== 16'd3)
            $fatal(1, "OR FAILED");

        if (uut.rf.registers[7] !== 16'd0)
            $fatal(1, "XOR FAILED");

        if (uut.rf.registers[8] !== 16'd20)
            $fatal(1, "SHL FAILED");

        if (uut.rf.registers[9] !== 16'd10)
            $fatal(1, "SHR FAILED");

        if (uut.dmem.memory[8'h20] !== 16'd10)
            $fatal(1, "STORE FAILED");

        if (uut.rf.registers[10] !== 16'd10)
            $fatal(1, "LOAD FAILED");

        if (uut.rf.registers[11] !== 16'd1)
            $fatal(1, "JZ FAILED");

        if (debug_instruction !== 16'hF000)
            $fatal(1, "HALT FAILED");

        $display("ALL EXTENDED CPU TESTS PASSED");
        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "SIMULATION TIMEOUT");
    end

endmodule
