
`timescale 1ns/1ps

module control_unit_tb;

    reg [31:0] instruction;

    wire reg_write;
    wire alu_src;
    wire mem_read;
    wire mem_write;
    wire mem_to_reg;
    wire branch;
    wire [2:0] alu_ctrl;

    control_unit uut (
        .instruction(instruction),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_ctrl(alu_ctrl)
    );

    initial begin

        $dumpfile("control.vcd");
        $dumpvars(0, control_unit_tb);

        // ADD x3, x1, x2
        instruction = 32'h002081B3;
        #10;
        $display("ADD: reg_write=%b alu_ctrl=%b",
                 reg_write, alu_ctrl);

        // SUB x4, x1, x2
        instruction = 32'h40208233;
        #10;
        $display("SUB: reg_write=%b alu_ctrl=%b",
                 reg_write, alu_ctrl);

        // ADDI x5, x1, 10
        instruction = 32'h00A08293;
        #10;
        $display("ADDI: reg_write=%b alu_src=%b alu_ctrl=%b",
                 reg_write, alu_src, alu_ctrl);

        // LW x6, 4(x2)
        instruction = 32'h00412303;
        #10;
        $display("LW: reg_write=%b alu_src=%b mem_read=%b mem_to_reg=%b",
                 reg_write, alu_src, mem_read, mem_to_reg);

        // SW x7, 8(x2)
        instruction = 32'h00712423;
        #10;
        $display("SW: mem_write=%b alu_src=%b",
                 mem_write, alu_src);

        // BEQ x1, x2, 16
        instruction = 32'h00208863;
        #10;
        $display("BEQ: branch=%b alu_ctrl=%b",
                 branch, alu_ctrl);

        // Invalid instruction
        instruction = 32'h00000000;
        #10;
        $display("INVALID: reg_write=%b mem_read=%b mem_write=%b",
                 reg_write, mem_read, mem_write);

        $display("Control Unit simulation completed.");

        $finish;

    end

endmodule
