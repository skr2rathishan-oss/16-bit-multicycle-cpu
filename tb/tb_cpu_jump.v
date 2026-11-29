`timescale 1ns / 1ps

module tb_cpu_jump;
    reg clk = 0;
    reg reset = 1;
    wire [7:0] debug_pc;
    wire [15:0] debug_instruction, debug_alu_result;
    wire [2:0] debug_state;
    wire debug_halted;

    cpu #(
        .PROGRAM_FILE("../programs/jump_test.mem"),
        .PROGRAM_LAST_ADDR(3)
    ) uut (
        .clk(clk), .reset(reset), .cpu_en(1'b1), .debug_reg_addr(4'd0),
        .debug_mem_addr(8'd0), .debug_pc(debug_pc),
        .debug_instruction(debug_instruction), .debug_state(debug_state),
        .debug_alu_result(debug_alu_result), .debug_register(),
        .debug_memory_data(), .debug_halted(debug_halted)
    );

    always #5 clk = ~clk;

    initial begin
        @(negedge clk);
        reset = 0;
        wait (debug_halted === 1'b1);
        #1;
        if (uut.rf.registers[1] !== 16'd1 ||
            uut.rf.registers[2] !== 16'd0 ||
            debug_pc !== 8'd4 ||
            debug_instruction !== 16'hF000)
            $fatal(1, "CPU JMP RESULT FAILED");
        $display("ALL CPU JMP TESTS PASSED");
        $finish;
    end

    initial begin
        #500;
        $fatal(1, "CPU JMP TIMEOUT");
    end
endmodule
