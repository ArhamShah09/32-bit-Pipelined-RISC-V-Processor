
`timescale 1ns/1ps

module alu_tb;

    reg [31:0] a;
    reg [31:0] b;
    reg [2:0] alu_ctrl;

    wire [31:0] result;
    wire zero;

    // Connect the ALU to the testbench
    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin

        // Generate waveform file
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        a = 10;
        b = 5;

        // Test ADD
        alu_ctrl = 3'b000;
        #10;
        $display("ADD result = %0d", result);

        // Test SUB
        alu_ctrl = 3'b001;
        #10;
        $display("SUB result = %0d", result);

        // Test AND
        alu_ctrl = 3'b010;
        #10;
        $display("AND result = %0d", result);

        // Test OR
        alu_ctrl = 3'b011;
        #10;
        $display("OR result = %0d", result);

        // Test XOR
        alu_ctrl = 3'b100;
        #10;
        $display("XOR result = %0d", result);

        // Test SLT: -5 is less than 3
        a = 32'hFFFFFFFB;
        b = 3;
        alu_ctrl = 3'b101;
        #10;
        $display("SLT result = %0d", result);

        $display("Simulation completed.");

        $finish;

    end

endmodule
