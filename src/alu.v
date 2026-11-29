module alu (
    input [15:0] a, b,
    input [3:0] opcode,
    output reg [15:0] result
);

always @(*) begin
    case (opcode)
        4'b0001: result = a + b;
        4'b0010: result = a - b;
        4'b0011: result = a & b;
        4'b0100: result = a | b;
        4'b0101: result = a ^ b;
        4'b0110: result = a << 1;
        4'b0111: result = a >> 1;
        4'hD:    result = ~a;
        default: result = 16'b0;
    endcase
end

endmodule
