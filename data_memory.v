
module data_memory (

    input clk,
    input mem_read,
    input mem_write,

    input [31:0] address,
    input [31:0] write_data,

    output reg [31:0] read_data

);

    // 256 memory locations, each 32 bits wide
    reg [31:0] memory [0:255];

    integer i;

    // Initialize memory to zero for simulation
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'b0;
    end

    // Write data at the rising edge of the clock
    always @(posedge clk) begin
        if (mem_write)
            memory[address[9:2]] <= write_data;
    end

    // Read data
    always @(*) begin
        if (mem_read)
            read_data = memory[address[9:2]];
        else
            read_data = 32'b0;
    end

endmodule
