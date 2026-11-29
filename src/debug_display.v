
module debug_display (
    input [7:0] pc,
    input [15:0] instruction,
    input [2:0] state,
    input [15:0] alu_result,
    input [15:0] register_value,
    input [15:0] memory_data,
    input halted,
    input [2:0] select,

    output reg [15:0] display_data,
    output [2:0] state_led,
    output halt_led
);

    always @(*) begin
        case (select)
            3'd0: display_data = {8'b0, pc};
            3'd1: display_data = instruction;
            3'd2: display_data = {13'b0, state};
            3'd3: display_data = alu_result;
            3'd4: display_data = register_value;
            3'd5: display_data = memory_data;
            3'd6: display_data = {15'b0, halted};
            default: display_data = 16'b0;
        endcase
    end

    assign state_led = state;
    assign halt_led = halted;

endmodule
