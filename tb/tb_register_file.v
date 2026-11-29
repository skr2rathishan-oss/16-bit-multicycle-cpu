
`timescale 1ns / 1ps

module tb_register_file;

    reg clk;
    reg reset;
    reg write_enable;

    reg [3:0] read_addr1, read_addr2;
    reg [3:0] write_addr;
    reg [3:0] debug_addr;
    reg [15:0] write_data;

    wire [15:0] read_data1, read_data2;
    wire [15:0] debug_data;

    // Instantiate Register File
    register_file uut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .read_addr1(read_addr1),
        .read_addr2(read_addr2),
        .write_addr(write_addr),
        .write_data(write_data),
        .debug_addr(debug_addr),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .debug_data(debug_data)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        write_enable = 0;
        read_addr1 = 0;
        read_addr2 = 0;
        write_addr = 0;
        write_data = 0;
        debug_addr = 0;

        // Test 1: Reset all registers
        #10;
        reset = 0;
        #1;
        $display("Reset completed");

        // Test 2: Write 10 into R1
        @(negedge clk);
        write_enable = 1;
        write_addr = 4'd1;
        write_data = 16'd10;

        @(posedge clk);
        #1;
        $display("Written R1 = 10");

        // Test 3: Write 5 into R2
        @(negedge clk);
        write_addr = 4'd2;
        write_data = 16'd5;

        @(posedge clk);
        #1;
        $display("Written R2 = 5");

        // Test 4: Read R1 and R2
        @(negedge clk);
        write_enable = 0;
        read_addr1 = 4'd1;
        read_addr2 = 4'd2;
        #1;

        if (read_data1 == 16'd10 &&
            read_data2 == 16'd5)
            $display("READ TEST PASSED");
        else
            $fatal(1, "READ TEST FAILED");

        debug_addr = 4'd2;
        #1;
        if (debug_data !== 16'd5)
            $fatal(1, "DEBUG READ FAILED");
        $display("DEBUG READ PASSED");

        // Test 5: Reset registers again
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;

        if (read_data1 == 0 &&
            read_data2 == 0)
            $display("RESET TEST PASSED");
        else
            $fatal(1, "RESET TEST FAILED");

        $display("ALL TESTS PASSED");
        $finish;
    end

endmodule
