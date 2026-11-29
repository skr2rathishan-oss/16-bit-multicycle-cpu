`timescale 1ns/1ps

module tb_alu;

reg [15:0] a, b;
reg [3:0] opcode;
wire [15:0] result;

alu uut (
    .a(a),
    .b(b),
    .opcode(opcode),
    .result(result)
);

task check;
    input [3:0] op;
    input [15:0] expected;
    begin
        opcode = op;
        #10;
        if (result !== expected)
            $fatal(1, "ALU FAILED: opcode=%h a=%h b=%h result=%h expected=%h",
                   op, a, b, result, expected);
        else
            $display("ALU opcode %h PASSED", op);
    end
endtask

initial begin
    a = 16'd10;
    b = 16'd5;

    check(4'b0001, 16'd15);       // ADD
    check(4'b0010, 16'd5);        // SUB
    check(4'b0011, 16'd0);        // AND  (1010 & 0101)
    check(4'b0100, 16'd15);       // OR
    check(4'b0101, 16'd15);       // XOR
    check(4'b0110, 16'd20);       // SHL by 1
    check(4'b0111, 16'd5);        // SHR by 1
    check(4'b0000, 16'd0);        // unused opcode
    check(4'hD, 16'hFFF5);        // NOT 10

    a = 16'hFFFF;
    b = 16'd1;
    check(4'b0001, 16'd0);        // ADD wraps to 0

    a = 16'd0;
    check(4'b0010, 16'hFFFF);     // SUB wraps to FFFF
    check(4'hD, 16'hFFFF);        // NOT 0

    // Exact arithmetic and logic examples in the project requirements.
    a = 16'd5;
    b = 16'd3;
    check(4'h1, 16'd8);
    check(4'h2, 16'd2);
    check(4'h3, 16'd1);
    check(4'h4, 16'd7);
    check(4'h5, 16'd6);
    check(4'h6, 16'd10);
    check(4'hD, 16'hFFFA);
    a = 16'd8;
    check(4'h7, 16'd4);

    $display("ALL ALU TESTS PASSED");
    $finish;
end

endmodule
