module register_file (
    input clk,
    input reset,
    input write_enable,
    input [3:0] read_addr1,
    input [3:0] read_addr2,
    input [3:0] write_addr,
    input [15:0] write_data,
    input [3:0] debug_addr,
    output [15:0] read_data1,
    output [15:0] read_data2,
    output [15:0] debug_data
);

    reg [15:0] registers [0:15];
    integer i;

    // Synchronous reset and write
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                registers[i] <= 16'd0;
        end
        else if (write_enable)
            registers[write_addr] <= write_data;
    end

    // Asynchronous read
    assign read_data1 = registers[read_addr1];
    assign read_data2 = registers[read_addr2];
    assign debug_data = registers[debug_addr];

endmodule
