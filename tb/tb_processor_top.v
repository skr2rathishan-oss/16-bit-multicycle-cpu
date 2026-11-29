`timescale 1ns / 1ps

module tb_processor_top;
    reg clk = 0;
    reg reset = 1;
    reg [2:0] debug_select = 0;
    reg [3:0] debug_reg_addr = 0;
    reg [7:0] debug_mem_addr = 0;
    wire [15:0] debug_data;
    wire [2:0] state_led;
    wire halt_led;
    wire [6:0] segments;
    wire [3:0] digit_enable;

    processor_top #(.REFRESH_DIV(2)) uut (
        .clk(clk), .reset(reset), .cpu_en(1'b1), .debug_select(debug_select),
        .debug_reg_addr(debug_reg_addr), .debug_mem_addr(debug_mem_addr),
        .debug_data(debug_data), .state_led(state_led), .halt_led(halt_led),
        .segments(segments), .digit_enable(digit_enable)
    );

    always #5 clk = ~clk;

    task check_display;
        input [2:0] selected;
        input [15:0] expected;
        begin
            debug_select = selected;
            #1;
            if (debug_data !== expected)
                $fatal(1, "TOP DEBUG SELECT %0d FAILED: got %h expected %h", selected, debug_data, expected);
        end
    endtask

    initial begin
        @(posedge clk);
        #1;
        if (uut.cpu_unit.pc_value !== 8'd0)
            $fatal(1, "TOP RESET FAILED");
        @(negedge clk);
        reset = 0;

        wait (state_led === 3'd5);
        #1;
        debug_reg_addr = 4'd1;
        debug_mem_addr = 8'h20;

        check_display(3'd0, {8'd0, uut.cpu_unit.pc_value});
        check_display(3'd1, 16'hF000);
        check_display(3'd2, 16'd5);
        check_display(3'd3, 16'd10);
        check_display(3'd4, 16'd10);
        check_display(3'd5, 16'd10);
        check_display(3'd6, 16'd1);
        if (halt_led !== 1'b1 || uut.cpu_unit.rf.registers[11] !== 16'd1)
            $fatal(1, "TOP HALT OR BRANCH RESULT FAILED");

        wait (digit_enable === 4'b1110);
        #1;
        if (segments !== 7'b1001111)
            $fatal(1, "TOP SEVEN SEGMENT OUTPUT FAILED");

        begin : halt_check
            reg [7:0] halted_pc;
            halted_pc = uut.cpu_unit.pc_value;
            repeat (3) @(posedge clk);
            #1;
            if (uut.cpu_unit.pc_value !== halted_pc)
                $fatal(1, "HALT PC HOLD FAILED");
        end

        $display("ALL PROCESSOR TOP TESTS PASSED");
        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "PROCESSOR TOP TIMEOUT");
    end
endmodule
