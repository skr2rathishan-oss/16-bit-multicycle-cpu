
module instruction_memory #(
    parameter PROGRAM_FILE = "program.mem",
    parameter PROGRAM_LAST_ADDR = 15
) (
    input [7:0] address,
    output [15:0] instruction
);

    // 256 instructions, each 16 bits
    reg [15:0] memory [0:255];

    // Initialize program from a hex file
    initial begin
        $readmemh(PROGRAM_FILE, memory, 0, PROGRAM_LAST_ADDR);
    end

    // Read instruction at the selected address
    assign instruction = memory[address];

endmodule
