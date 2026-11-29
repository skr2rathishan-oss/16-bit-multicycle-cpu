`timescale 1ns / 1ps

module tb_fpga_top;
    reg CLK100MHZ = 0;
    reg BTNC = 1;
    reg [10:0] SW = 0;
    wire CA, CB, CC, CD, CE, CF, CG, DP;
    wire [7:0] AN;
    wire [3:0] LED;

    fpga_top #(.RUN_DIV(2), .REFRESH_DIV(2)) uut (
        .CLK100MHZ(CLK100MHZ), .BTNC(BTNC), .SW(SW),
        .CA(CA), .CB(CB), .CC(CC), .CD(CD),
        .CE(CE), .CF(CF), .CG(CG), .DP(DP),
        .AN(AN), .LED(LED)
    );

    always #5 CLK100MHZ = ~CLK100MHZ;

    initial begin
        repeat (6) @(posedge CLK100MHZ);
        @(negedge CLK100MHZ);
        BTNC = 0;
        wait (LED[3] === 1'b1);
        #1;
        if (LED[2:0] !== 3'd5 || DP !== 1'b1 || AN[7:4] !== 4'b1111)
            $fatal(1, "FPGA TOP HALT/OUTPUT FAILED");

        // SW[2:0]=4 selects a register; SW[6:3]=1 selects R1 (=10 or A hex).
        SW = 11'h00C;
        repeat (4) @(posedge CLK100MHZ);
        wait (AN[3:0] === 4'b1110);
        #1;
        if ({CA, CB, CC, CD, CE, CF, CG} !== 7'b0001000)
            $fatal(1, "FPGA TOP REGISTER DISPLAY FAILED");

        $display("ALL FPGA TOP TESTS PASSED");
        $finish;
    end

    initial begin
        #5000;
        $fatal(1, "FPGA TOP TIMEOUT");
    end
endmodule
