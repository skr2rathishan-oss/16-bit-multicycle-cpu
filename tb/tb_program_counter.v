
`timescale 1ns / 1ps

module tb_program_counter;

reg clk, reset, pc_enable, pc_load;
reg [7:0] pc_target;
wire [7:0] pc;

program_counter uut (
    .clk(clk),
    .reset(reset),
    .pc_enable(pc_enable),
    .pc_load(pc_load),
    .pc_target(pc_target),
    .pc(pc)
);

// Clock with a 10 ns period
always #5 clk = ~clk;

initial begin
    clk = 0;
    reset = 1;
    pc_enable = 0;
    pc_load = 0;
    pc_target = 0;

    // Test 1: Reset
    @(posedge clk);
    #1;
    if (pc !== 8'd0)
        $fatal(1, "RESET FAILED");

    // Test 2: Increment
    @(negedge clk);
    reset = 0;
    pc_enable = 1;

    repeat (3) @(posedge clk);
    #1;

    if (pc !== 8'd3)
        $fatal(1, "INCREMENT FAILED");
    else
        $display("INCREMENT PASSED");

    // Test 3: Hold
    @(negedge clk);
    pc_enable = 0;

    @(posedge clk);
    #1;

    if (pc !== 8'd3)
        $fatal(1, "HOLD FAILED");
    else
        $display("HOLD PASSED");

    // Test 4: Jump to address 20
    @(negedge clk);
    pc_load = 1;
    pc_target = 8'd20;

    @(posedge clk);
    #1;

    if (pc !== 8'd20)
        $fatal(1, "JUMP FAILED");
    else
        $display("JUMP PASSED");

    // Test 5: Reset again
    @(negedge clk);
    pc_load = 0;
    reset = 1;

    @(posedge clk);
    #1;

    if (pc !== 8'd0)
        $fatal(1, "FINAL RESET FAILED");

    $display("ALL PC TESTS PASSED");
    $finish;
end

endmodule
