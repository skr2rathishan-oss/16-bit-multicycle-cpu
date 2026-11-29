`timescale 1ns / 1ps

module tb_seven_seg_controller;
    reg clk = 0;
    reg reset = 1;
    reg [15:0] value = 16'hA3F0;
    wire [6:0] segments_low, segments_high;
    wire [3:0] digit_low, digit_high;

    seven_seg_controller #(.REFRESH_DIV(2)) uut_low (
        .clk(clk), .reset(reset), .value(value),
        .segments(segments_low), .digit_enable(digit_low)
    );
    seven_seg_controller #(
        .REFRESH_DIV(2), .SEG_ACTIVE_LOW(0), .DIGIT_ACTIVE_LOW(0)
    ) uut_high (
        .clk(clk), .reset(reset), .value(value),
        .segments(segments_high), .digit_enable(digit_high)
    );

    always #5 clk = ~clk;

    task check;
        input [3:0] expected_digit_low;
        input [6:0] expected_segments_low;
        input [3:0] expected_digit_high;
        input [6:0] expected_segments_high;
        begin
            if (digit_low !== expected_digit_low ||
                segments_low !== expected_segments_low ||
                digit_high !== expected_digit_high ||
                segments_high !== expected_segments_high)
                $fatal(1, "SEVEN SEG SCAN FAILED: digit=%b seg=%b", digit_low, segments_low);
        end
    endtask

    initial begin
        @(posedge clk); #1;
        check(4'b1110, 7'b0000001, 4'b0001, 7'b1111110); // 0
        @(negedge clk); reset = 0;
        repeat (2) @(posedge clk); #1;
        check(4'b1101, 7'b0111000, 4'b0010, 7'b1000111); // F
        repeat (2) @(posedge clk); #1;
        check(4'b1011, 7'b0000110, 4'b0100, 7'b1111001); // 3
        repeat (2) @(posedge clk); #1;
        check(4'b0111, 7'b0001000, 4'b1000, 7'b1110111); // A
        repeat (2) @(posedge clk); #1;
        check(4'b1110, 7'b0000001, 4'b0001, 7'b1111110); // wrap

        value = 16'h1111;
        #1;
        check(4'b1110, 7'b1001111, 4'b0001, 7'b0110000); // live update
        $display("ALL SEVEN SEGMENT TESTS PASSED");
        $finish;
    end
endmodule
