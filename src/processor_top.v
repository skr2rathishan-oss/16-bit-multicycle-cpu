module processor_top #(
    parameter integer REFRESH_DIV = 5000,
    parameter SEG_ACTIVE_LOW = 1,
    parameter DIGIT_ACTIVE_LOW = 1
) (
    input clk,
    input reset,
    input cpu_en,
    input [2:0] debug_select,
    input [3:0] debug_reg_addr,
    input [7:0] debug_mem_addr,

    output [15:0] debug_data,
    output [2:0] state_led,
    output halt_led,
    output [6:0] segments,
    output [3:0] digit_enable
);

    wire [7:0] debug_pc;
    wire [15:0] debug_instruction;
    wire [2:0] debug_state;
    wire [15:0] debug_alu_result;
    wire [15:0] debug_register;
    wire [15:0] debug_memory_data;
    wire debug_halted;

    cpu cpu_unit (
        .clk(clk),
        .reset(reset),
        .cpu_en(cpu_en),
        .debug_reg_addr(debug_reg_addr),
        .debug_mem_addr(debug_mem_addr),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction),
        .debug_state(debug_state),
        .debug_alu_result(debug_alu_result),
        .debug_register(debug_register),
        .debug_memory_data(debug_memory_data),
        .debug_halted(debug_halted)
    );

    debug_display display_unit (
        .pc(debug_pc),
        .instruction(debug_instruction),
        .state(debug_state),
        .alu_result(debug_alu_result),
        .register_value(debug_register),
        .memory_data(debug_memory_data),
        .halted(debug_halted),
        .select(debug_select),
        .display_data(debug_data),
        .state_led(state_led),
        .halt_led(halt_led)
    );

    seven_seg_controller #(
        .REFRESH_DIV(REFRESH_DIV),
        .SEG_ACTIVE_LOW(SEG_ACTIVE_LOW),
        .DIGIT_ACTIVE_LOW(DIGIT_ACTIVE_LOW)
    ) seven_seg_unit (
        .clk(clk),
        .reset(reset),
        .value(debug_data),
        .segments(segments),
        .digit_enable(digit_enable)
    );

endmodule
