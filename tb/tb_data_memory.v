
`timescale 1ns / 1ps

module tb_data_memory;

    reg clk;
    reg write_enable;
    reg [7:0] address;
    reg [15:0] write_data;
    reg [7:0] debug_address;
    wire [15:0] read_data;
    wire [15:0] debug_data;

    // Instantiate Data Memory
    data_memory uut (
        .clk(clk),
        .write_enable(write_enable),
        .address(address),
        .write_data(write_data),
        .debug_address(debug_address),
        .read_data(read_data),
        .debug_data(debug_data)
    );

    // Generate clock: 10 ns period
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        write_enable = 0;
        address = 0;
        write_data = 0;
        debug_address = 0;

        // Test 1: Write 10 to address 0x20
        @(negedge clk);
        address = 8'h20;
        write_data = 16'd10;
        write_enable = 1;

        @(posedge clk);
        #1;

        if (read_data !== 16'd10)
            $fatal(1, "WRITE TEST FAILED");
        else
            $display("WRITE TEST PASSED");

        // Test 2: Read address 0x20
        @(negedge clk);
        write_enable = 0;
        address = 8'h20;
        #1;

        if (read_data !== 16'd10)
            $fatal(1, "READ TEST FAILED");
        else
            $display("READ TEST PASSED");

        // Test 3: Write 25 to address 0x30
        @(negedge clk);
        address = 8'h30;
        write_data = 16'd25;
        write_enable = 1;

        @(posedge clk);
        #1;

        if (read_data !== 16'd25)
            $fatal(1, "SECOND WRITE TEST FAILED");
        else
            $display("SECOND WRITE TEST PASSED");

        // Test 4: Verify previous address
        @(negedge clk);
        write_enable = 0;
        address = 8'h20;
        #1;

        if (read_data !== 16'd10)
            $fatal(1, "MEMORY RETENTION TEST FAILED");
        else
            $display("MEMORY RETENTION TEST PASSED");

        debug_address = 8'h30;
        #1;
        if (debug_data !== 16'd25 || read_data !== 16'd10)
            $fatal(1, "INDEPENDENT DEBUG READ FAILED");
        $display("INDEPENDENT DEBUG READ PASSED");

        $display("ALL DATA MEMORY TESTS PASSED");
        $finish;
    end

endmodule
