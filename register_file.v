
module register_file (
    input clk,

    // Read port 1
    input [4:0] read_addr1,
    output [31:0] read_data1,

    // Read port 2
    input [4:0] read_addr2,
    output [31:0] read_data2,

    // Write port
    input write_enable,
    input [4:0] write_addr,
    input [31:0] write_data
);

    // 32 registers, each 32 bits wide
    reg [31:0] registers [0:31];

    // Write data on the rising edge of the clock
    always @(posedge clk) begin
        if (write_enable && write_addr != 5'd0)
            registers[write_addr] <= write_data;
    end

    // Read data from two registers
    assign read_data1 =
        (read_addr1 == 5'd0) ? 32'd0 : registers[read_addr1];

    assign read_data2 =
        (read_addr2 == 5'd0) ? 32'd0 : registers[read_addr2];

endmodule
