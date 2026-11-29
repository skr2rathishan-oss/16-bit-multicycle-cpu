
`timescale 1ns / 1ps

module tb_control_unit;

    reg clk, reset, zero;
    reg [3:0] opcode;

    wire [2:0] state;
    wire ir_write, pc_enable, pc_load;
    wire reg_write, mem_write;
    wire [3:0] alu_op;
    wire [1:0] wb_sel;

    control_unit uut (
        .clk(clk),
        .reset(reset),
        .step_en(1'b1),
        .opcode(opcode),
        .zero(zero),
        .state(state),
        .ir_write(ir_write),
        .pc_enable(pc_enable),
        .pc_load(pc_load),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .alu_op(alu_op),
        .wb_sel(wb_sel)
    );

    always #5 clk = ~clk;

    task advance;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        opcode = 4'h1;
        zero = 0;

        // TEST 1: Reset
        advance;
        if (state !== 3'd0 || !ir_write || !pc_enable)
            $fatal(1, "RESET/FETCH FAILED");
        $display("RESET/FETCH PASSED");

        @(negedge clk);
        reset = 0;

        // TEST 2: ADD
        advance;  // DECODE
        if (state !== 3'd1)
            $fatal(1, "DECODE FAILED");

        advance;  // EXECUTE
        if (state !== 3'd2 || alu_op !== 4'h1)
            $fatal(1, "ADD EXECUTE FAILED");

        advance;  // WRITE BACK
        if (state !== 3'd4 || !reg_write ||
            wb_sel !== 2'd0)
            $fatal(1, "ADD WRITEBACK FAILED");

        advance;  // FETCH
        if (state !== 3'd0)
            $fatal(1, "ADD RETURN FAILED");

        $display("ADD TEST PASSED");

        // NOT uses the ALU and then writes one register.
        @(negedge clk);
        opcode = 4'hD;
        advance; // DECODE
        advance; // EXECUTE
        if (state !== 3'd2 || alu_op !== 4'hD)
            $fatal(1, "NOT EXECUTE FAILED");
        advance; // WB
        if (state !== 3'd4 || !reg_write || wb_sel !== 2'd0)
            $fatal(1, "NOT WRITEBACK FAILED");
        advance; // FETCH
        $display("NOT TEST PASSED");

        // TEST 3: STORE
        @(negedge clk);
        opcode = 4'hA;

        advance; // DECODE
        advance; // EXECUTE
        advance; // MEMORY

        if (state !== 3'd3 || !mem_write)
            $fatal(1, "STORE FAILED");

        advance; // FETCH
        if (state !== 3'd0)
            $fatal(1, "STORE RETURN FAILED");

        $display("STORE TEST PASSED");

        // TEST 4: LOAD
        @(negedge clk);
        opcode = 4'h9;

        advance; // DECODE
        advance; // EXECUTE
        advance; // MEMORY

        if (state !== 3'd3 || mem_write)
            $fatal(1, "LOAD MEMORY FAILED");

        advance; // WRITE BACK
        if (state !== 3'd4 || !reg_write ||
            wb_sel !== 2'd1)
            $fatal(1, "LOAD WRITEBACK FAILED");

        advance; // FETCH
        $display("LOAD TEST PASSED");

        // TEST 5: Conditional Jump
        @(negedge clk);
        opcode = 4'hB;
        zero = 1;

        advance; // DECODE
        advance; // EXECUTE

        if (state !== 3'd2 || !pc_load)
            $fatal(1, "JZ FAILED");

        advance; // FETCH
        $display("JZ TEST PASSED");

        // TEST 6: HALT
        @(negedge clk);
        opcode = 4'hF;
        zero = 0;

        advance; // DECODE
        advance; // EXECUTE
        advance; // HALT

        if (state !== 3'd5 || reg_write ||
            mem_write || pc_enable)
            $fatal(1, "HALT FAILED");

        advance;
        if (state !== 3'd5)
            $fatal(1, "HALT HOLD FAILED");

        $display("HALT TEST PASSED");
        $display("ALL CONTROL UNIT TESTS PASSED");

        $finish;
    end

endmodule
