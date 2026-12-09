
`timescale 1ns/1ps

module data_memory_tb;

    reg clk;
    reg mem_read;
    reg mem_write;

    reg [31:0] address;
    reg [31:0] write_data;

    wire [31:0] read_data;

    data_memory uut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Generate clock
    always #5 clk = ~clk;

    initial begin

        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        clk = 0;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;

        // Write 25 at address 4
        #2;
        address = 32'd4;
        write_data = 32'd25;
        mem_write = 1;

        #10;
        mem_write = 0;

        // Read from address 4
        mem_read = 1;
        #2;

        $display("Address 4: Read data = %d", read_data);

        // Write 50 at address 8
        mem_read = 0;
        address = 32'd8;
        write_data = 32'd50;
        mem_write = 1;

        #10;
        mem_write = 0;

        // Read from address 8
        mem_read = 1;
        #2;

        $display("Address 8: Read data = %d", read_data);

        // Disable memory read
        mem_read = 0;
        #2;

        $display("Memory test completed.");

        $finish;

    end

endmodule
