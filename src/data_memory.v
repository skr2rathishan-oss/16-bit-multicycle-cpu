
module data_memory (
    input clk,
    input write_enable,
    input [7:0] address,
    input [15:0] write_data,
    input [7:0] debug_address,
    output [15:0] read_data,
    output [15:0] debug_data
);

    // 256 locations, each storing 16 bits
    reg [15:0] memory [0:255];

    // Synchronous write
    always @(posedge clk) begin
        if (write_enable)
            memory[address] <= write_data;
    end

    // Asynchronous read
    assign read_data = memory[address];
    assign debug_data = memory[debug_address];

endmodule
