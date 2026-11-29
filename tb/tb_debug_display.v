`timescale 1ns / 1ps

module tb_debug_display;
    reg [7:0] pc;
    reg [15:0] instruction, alu_result, register_value, memory_data;
    reg [2:0] state, select;
    reg halted;
    wire [15:0] display_data;
    wire [2:0] state_led;
    wire halt_led;

    debug_display uut (
        .pc(pc), .instruction(instruction), .state(state),
        .alu_result(alu_result), .register_value(register_value),
        .memory_data(memory_data), .halted(halted), .select(select),
        .display_data(display_data), .state_led(state_led), .halt_led(halt_led)
    );

    task check;
        input [2:0] selected;
        input [15:0] expected;
        begin
            select = selected;
            #1;
            if (display_data !== expected)
                $fatal(1, "DEBUG SELECT %0d FAILED: got %h expected %h", selected, display_data, expected);
        end
    endtask

    initial begin
        pc = 8'h05;
        instruction = 16'h1312;
        state = 3'd5;
        alu_result = 16'h0008;
        register_value = 16'h1234;
        memory_data = 16'hABCD;
        halted = 1;

        check(3'd0, 16'h0005);
        check(3'd1, 16'h1312);
        check(3'd2, 16'h0005);
        check(3'd3, 16'h0008);
        check(3'd4, 16'h1234);
        check(3'd5, 16'hABCD);
        check(3'd6, 16'h0001);
        check(3'd7, 16'h0000);
        if (state_led !== 3'd5 || halt_led !== 1'b1)
            $fatal(1, "DEBUG LED OUTPUTS FAILED");

        halted = 0;
        check(3'd6, 16'h0000);
        if (halt_led !== 1'b0)
            $fatal(1, "HALT LED CLEAR FAILED");

        $display("ALL DEBUG DISPLAY TESTS PASSED");
        $finish;
    end
endmodule
