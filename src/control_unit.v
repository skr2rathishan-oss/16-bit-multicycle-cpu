
module control_unit (
    input clk,
    input reset,
    input step_en,
    input [3:0] opcode,
    input zero,

    output reg [2:0] state,
    output reg ir_write,
    output reg pc_enable,
    output reg pc_load,
    output reg reg_write,
    output reg mem_write,
    output reg [3:0] alu_op,
    output reg [1:0] wb_sel
);

    // FSM states
    parameter FETCH   = 3'd0;
    parameter DECODE  = 3'd1;
    parameter EXECUTE = 3'd2;
    parameter MEMORY  = 3'd3;
    parameter WB      = 3'd4;
    parameter HALT    = 3'd5;

    reg [2:0] next_state;

    // State register - sequential logic
    always @(posedge clk) begin
        if (reset)
            state <= FETCH;
        else if (step_en)
            state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = FETCH;

        case (state)
            FETCH:
                next_state = DECODE;

            DECODE:
                next_state = EXECUTE;

            EXECUTE: begin
                case (opcode)
                    4'h0: next_state = FETCH;   // NOP
                    4'h1, 4'h2, 4'h3,
                    4'h4, 4'h5, 4'h6,
                    4'h7, 4'h8, 4'hD:
                        next_state = WB;

                    4'h9, 4'hA:
                        next_state = MEMORY;

                    4'hB, 4'hC:
                        next_state = FETCH;

                    4'hF:
                        next_state = HALT;

                    default:
                        next_state = HALT;
                endcase
            end

            MEMORY: begin
                if (opcode == 4'h9)
                    next_state = WB;     // LOAD
                else
                    next_state = FETCH;  // STORE
            end

            WB:
                next_state = FETCH;

            HALT:
                next_state = HALT;

            default:
                next_state = FETCH;
        endcase
    end

    // Control signals - combinational logic
    always @(*) begin
        ir_write   = 0;
        pc_enable  = 0;
        pc_load    = 0;
        reg_write  = 0;
        mem_write  = 0;
        alu_op     = 0;
        wb_sel     = 0;

        case (state)
            FETCH: begin
                ir_write  = 1;
                pc_enable = 1;
            end

            EXECUTE: begin
                alu_op = opcode;

                if (opcode == 4'hC)
                    pc_load = 1; // JMP

                if (opcode == 4'hB && zero)
                    pc_load = 1; // JZ
            end

            MEMORY: begin
                if (opcode == 4'hA)
                    mem_write = 1;
            end

            WB: begin
                reg_write = 1;

                if (opcode == 4'h9)
                    wb_sel = 2'd1; // Memory data
                else if (opcode == 4'h8)
                    wb_sel = 2'd2; // Immediate
                else
                    wb_sel = 2'd0; // ALU result
            end

            default: begin
            end
        endcase
    end

endmodule
