
`timescale 1ns/1ps

module register_file_tb;

    reg clk;

    reg [4:0] read_addr1;
    reg [4:0] read_addr2;

    reg write_enable;
    reg [4:0] write_addr;
    reg [31:0] write_data;

    wire [31:0] read_data1;
    wire [31:0] read_data2;

    // Connect register file
    register_file uut (
        .clk(clk),
        .read_addr1(read_addr1),
        .read_data1(read_data1),
        .read_addr2(read_addr2),
        .read_data2(read_data2),
        .write_enable(write_enable),
        .write_addr(write_addr),
        .write_data(write_data)
    );

    // Generate clock: one complete cycle = 10 ns
    always #5 clk = ~clk;

    initial begin

        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);

        clk = 0;
        write_enable = 0;
        write_addr = 0;
        write_data = 0;
        read_addr1 = 0;
        read_addr2 = 0;

        // Write 10 into x1
        #2;
        write_enable = 1;
        write_addr = 1;
        write_data = 10;
        @(posedge clk);
        #1;

        // Write 5 into x2
        write_addr = 2;
        write_data = 5;
        @(posedge clk);
        #1;

        // Stop writing
        write_enable = 0;

        // Read x1 and x2 simultaneously
        read_addr1 = 1;
        read_addr2 = 2;
        #1;

        $display("x1 = %0d", read_data1);
        $display("x2 = %0d", read_data2);

        // Test special register x0
        read_addr1 = 0;
        #1;

        $display("x0 = %0d", read_data1);

        // Try writing 99 into x0
        write_enable = 1;
        write_addr = 0;
        write_data = 99;
        @(posedge clk);
        #1;

        write_enable = 0;
        read_addr1 = 0;
        #1;

        $display("x0 after attempted write = %0d", read_data1);

        $display("Register file simulation completed.");

        $finish;

    end

endmodule
