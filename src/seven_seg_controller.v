// Multiplex four hexadecimal digits from a 16-bit debug value.
// Bit order for segments is abcdefg. Both output polarities are configurable.
module seven_seg_controller #(
    parameter integer REFRESH_DIV = 5000,
    parameter SEG_ACTIVE_LOW = 1,
    parameter DIGIT_ACTIVE_LOW = 1
) (
    input clk,
    input reset,
    input [15:0] value,
    output [6:0] segments,
    output [3:0] digit_enable
);
    reg [31:0] divider;
    reg [1:0] digit;
    reg [3:0] nibble;
    wire [6:0] segments_on;
    wire [3:0] digit_on;

    always @(posedge clk) begin
        if (reset) begin
            divider <= 0;
            digit <= 0;
        end
        else if (divider == REFRESH_DIV - 1) begin
            divider <= 0;
            digit <= digit + 2'd1;
        end
        else
            divider <= divider + 1;
    end

    always @(*) begin
        case (digit)
            2'd0: nibble = value[3:0];
            2'd1: nibble = value[7:4];
            2'd2: nibble = value[11:8];
            2'd3: nibble = value[15:12];
            default: nibble = 4'h0;
        endcase
    end

    function [6:0] decode_hex;
        input [3:0] hex;
        begin
            case (hex)
                4'h0: decode_hex = 7'b1111110;
                4'h1: decode_hex = 7'b0110000;
                4'h2: decode_hex = 7'b1101101;
                4'h3: decode_hex = 7'b1111001;
                4'h4: decode_hex = 7'b0110011;
                4'h5: decode_hex = 7'b1011011;
                4'h6: decode_hex = 7'b1011111;
                4'h7: decode_hex = 7'b1110000;
                4'h8: decode_hex = 7'b1111111;
                4'h9: decode_hex = 7'b1111011;
                4'hA: decode_hex = 7'b1110111;
                4'hB: decode_hex = 7'b0011111;
                4'hC: decode_hex = 7'b1001110;
                4'hD: decode_hex = 7'b0111101;
                4'hE: decode_hex = 7'b1001111;
                4'hF: decode_hex = 7'b1000111;
                default: decode_hex = 7'b0000000;
            endcase
        end
    endfunction

    assign segments_on = decode_hex(nibble);
    assign digit_on = 4'b0001 << digit;
    assign segments = SEG_ACTIVE_LOW ? ~segments_on : segments_on;
    assign digit_enable = DIGIT_ACTIVE_LOW ? ~digit_on : digit_on;
endmodule
