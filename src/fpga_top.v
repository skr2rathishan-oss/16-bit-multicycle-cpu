// Nexys A7-100T board wrapper. The CPU advances at 10 states per second by default.
module fpga_top #(
    parameter integer RUN_DIV = 10000000,
    parameter integer REFRESH_DIV = 5000
) (
    input CLK100MHZ,
    input BTNC,
    input [10:0] SW,
    output CA, CB, CC, CD, CE, CF, CG, DP,
    output [7:0] AN,
    output [3:0] LED
);
    reg [1:0] reset_pipe;
    reg [10:0] switch_meta, switch_sync;
    reg [31:0] run_count;
    wire core_reset;
    wire cpu_en;
    wire [6:0] segments;
    wire [3:0] digit_enable;
    wire [2:0] state_led;
    wire halt_led;

    always @(posedge CLK100MHZ) begin
        reset_pipe <= {reset_pipe[0], BTNC};
        switch_meta <= SW;
        switch_sync <= switch_meta;
    end
    assign core_reset = reset_pipe[1];

    always @(posedge CLK100MHZ) begin
        if (core_reset || run_count == RUN_DIV - 1)
            run_count <= 0;
        else
            run_count <= run_count + 1;
    end
    assign cpu_en = (run_count == RUN_DIV - 1);

    processor_top #(.REFRESH_DIV(REFRESH_DIV)) processor (
        .clk(CLK100MHZ),
        .reset(core_reset),
        .cpu_en(cpu_en),
        .debug_select(switch_sync[2:0]),
        .debug_reg_addr(switch_sync[6:3]),
        .debug_mem_addr(switch_sync[10:3]),
        .debug_data(),
        .state_led(state_led),
        .halt_led(halt_led),
        .segments(segments),
        .digit_enable(digit_enable)
    );

    assign {CA, CB, CC, CD, CE, CF, CG} = segments;
    assign AN = {4'b1111, digit_enable};
    assign DP = 1'b1;
    assign LED = {halt_led, state_led};
endmodule
