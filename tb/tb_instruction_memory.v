
`timescale 1ns / 1ps

module tb_instruction_memory;

    reg [7:0] address;
    wire [15:0] instruction;

    instruction_memory #(
        .PROGRAM_FILE("../programs/spec_example.mem"),
        .PROGRAM_LAST_ADDR(4)
    ) uut (
        .address(address),
        .instruction(instruction)
    );

    initial begin

        // Test instruction at address 0
        address = 8'd0;
        #10;

        if (instruction !== 16'h8105)
            $fatal(1, "TEST 1 FAILED");
        else
            $display("TEST 1 PASSED");

        // Test instruction at address 1
        address = 8'd1;
        #10;

        if (instruction !== 16'h8203)
            $fatal(1, "TEST 2 FAILED");
        else
            $display("TEST 2 PASSED");

        // Test instruction at address 2
        address = 8'd2;
        #10;

        if (instruction !== 16'h1312)
            $fatal(1, "TEST 3 FAILED");
        else
            $display("TEST 3 PASSED");

        // Test instruction at address 3
        address = 8'd3;
        #10;

        if (instruction !== 16'hA300)
            $fatal(1, "TEST 4 FAILED");
        else
            $display("TEST 4 PASSED");

        // Test instruction at address 4
        address = 8'd4;
        #10;

        if (instruction !== 16'hF000)
            $fatal(1, "TEST 5 FAILED");
        else
            $display("TEST 5 PASSED");

        $display("ALL INSTRUCTION MEMORY TESTS PASSED");

        $finish;
    end

endmodule
