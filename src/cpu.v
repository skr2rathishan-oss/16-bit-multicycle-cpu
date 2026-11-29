
module cpu #(
    parameter PROGRAM_FILE = "program.mem",
    parameter PROGRAM_LAST_ADDR = 15
) (
    input clk,
    input reset,
    input cpu_en,
    input [3:0] debug_reg_addr,
    input [7:0] debug_mem_addr,

    output [7:0] debug_pc,
    output [15:0] debug_instruction,
    output [2:0] debug_state,
    output [15:0] debug_alu_result,
    output [15:0] debug_register,
    output [15:0] debug_memory_data,
    output debug_halted
);

    // Internal signals
    wire [7:0] pc_value;
    wire [15:0] instruction;

    reg [15:0] ir;
    reg [15:0] alu_result_reg;
    reg [15:0] mdr;

    wire [3:0] opcode;
    wire [15:0] read_data1, read_data2;
    wire [15:0] alu_result;
    wire [15:0] memory_data;
    wire [15:0] writeback_data;

    wire [3:0] read_addr1, read_addr2;

    wire [2:0] state;
    wire ir_write, pc_enable, pc_load;
    wire reg_write, mem_write;
    wire ctrl_ir_write, ctrl_pc_enable, ctrl_pc_load;
    wire ctrl_reg_write, ctrl_mem_write;
    wire [3:0] alu_op;
    wire [1:0] wb_sel;
    wire zero;
    wire alu_instruction;

    // Decode the current instruction
    assign opcode = ir[15:12];

    // R-type: opcode | Rd | Rs | Rt
    // JZ/STORE: opcode | register | address
    assign read_addr1 =
        (opcode == 4'hA || opcode == 4'hB)
        ? ir[11:8] : ir[7:4];

    assign read_addr2 = ir[3:0];

    // Conditional jump checks selected register
    assign zero = (read_data1 == 16'd0);
    assign alu_instruction = ((opcode >= 4'h1 && opcode <= 4'h7) ||
                              opcode == 4'hD);
    assign ir_write = ctrl_ir_write && cpu_en;
    assign pc_enable = ctrl_pc_enable && cpu_en;
    assign pc_load = ctrl_pc_load && cpu_en;
    assign reg_write = ctrl_reg_write && cpu_en;
    assign mem_write = ctrl_mem_write && cpu_en;

    // 1. Program Counter
    program_counter pc_unit (
        .clk(clk),
        .reset(reset),
        .pc_enable(pc_enable),
        .pc_load(pc_load),
        .pc_target(ir[7:0]),
        .pc(pc_value)
    );

    // 2. Instruction Memory
    instruction_memory #(
        .PROGRAM_FILE(PROGRAM_FILE),
        .PROGRAM_LAST_ADDR(PROGRAM_LAST_ADDR)
    ) imem (
        .address(pc_value),
        .instruction(instruction)
    );

    // 3. Control Unit
    control_unit control (
        .clk(clk),
        .reset(reset),
        .step_en(cpu_en),
        .opcode(opcode),
        .zero(zero),
        .state(state),
        .ir_write(ctrl_ir_write),
        .pc_enable(ctrl_pc_enable),
        .pc_load(ctrl_pc_load),
        .reg_write(ctrl_reg_write),
        .mem_write(ctrl_mem_write),
        .alu_op(alu_op),
        .wb_sel(wb_sel)
    );

    // 4. Register File
    register_file rf (
        .clk(clk),
        .reset(reset),
        .write_enable(reg_write),
        .read_addr1(read_addr1),
        .read_addr2(read_addr2),
        .write_addr(ir[11:8]),
        .write_data(writeback_data),
        .debug_addr(debug_reg_addr),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .debug_data(debug_register)
    );

    // 5. ALU
    alu alu_unit (
        .a(read_data1),
        .b(read_data2),
        .opcode(alu_op),
        .result(alu_result)
    );

    // 6. Data Memory
    data_memory dmem (
        .clk(clk),
        .write_enable(mem_write),
        .address(ir[7:0]),
        .write_data(read_data1),
        .debug_address(debug_mem_addr),
        .read_data(memory_data),
        .debug_data(debug_memory_data)
    );

    // Select write-back data
    assign writeback_data =
        (wb_sel == 2'd1) ? mdr :
        (wb_sel == 2'd2) ? {8'd0, ir[7:0]} :
                           alu_result_reg;

    // Internal registers for multi-cycle execution
    always @(posedge clk) begin
        if (reset) begin
            ir <= 16'd0;
            alu_result_reg <= 16'd0;
            mdr <= 16'd0;
        end
        else if (cpu_en) begin
            // FETCH: Capture current instruction
            if (ir_write)
                ir <= instruction;

            // EXECUTE: Save ALU result
            if (state == 3'd2 && alu_instruction)
                alu_result_reg <= alu_result;

            // MEMORY: Capture loaded data
            if (state == 3'd3 && opcode == 4'h9)
                mdr <= memory_data;
        end
    end

    // Debug outputs
    assign debug_pc = pc_value;
    assign debug_instruction = ir;
    assign debug_state = state;
    assign debug_alu_result = alu_result_reg;
    assign debug_halted = (state == 3'd5);

endmodule
