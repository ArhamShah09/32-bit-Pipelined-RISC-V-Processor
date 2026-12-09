
`timescale 1ns/1ps

module instruction_decoder_tb;

    reg [31:0] instruction;

    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [4:0] rd;

    wire [2:0] alu_ctrl;
    wire reg_write;
    wire valid;

    // Connect decoder
    instruction_decoder uut (
        .instruction(instruction),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .alu_ctrl(alu_ctrl),
        .reg_write(reg_write),
        .valid(valid)
    );

    initial begin

        $dumpfile("decoder.vcd");
        $dumpvars(0, instruction_decoder_tb);

        // ADD x3, x1, x2
        instruction = {7'b0000000, 5'd2, 5'd1,
                       3'b000, 5'd3, 7'b0110011};
        #10;
        $display("ADD: rs1=%0d rs2=%0d rd=%0d ALU=%b valid=%b",
                 rs1, rs2, rd, alu_ctrl, valid);

        // SUB x4, x1, x2
        instruction = {7'b0100000, 5'd2, 5'd1,
                       3'b000, 5'd4, 7'b0110011};
        #10;
        $display("SUB: rs1=%0d rs2=%0d rd=%0d ALU=%b valid=%b",
                 rs1, rs2, rd, alu_ctrl, valid);

        // AND x5, x1, x2
        instruction = {7'b0000000, 5'd2, 5'd1,
                       3'b111, 5'd5, 7'b0110011};
        #10;
        $display("AND: ALU=%b valid=%b", alu_ctrl, valid);

        // OR x6, x1, x2
        instruction = {7'b0000000, 5'd2, 5'd1,
                       3'b110, 5'd6, 7'b0110011};
        #10;
        $display("OR: ALU=%b valid=%b", alu_ctrl, valid);

        // XOR x7, x1, x2
        instruction = {7'b0000000, 5'd2, 5'd1,
                       3'b100, 5'd7, 7'b0110011};
        #10;
        $display("XOR: ALU=%b valid=%b", alu_ctrl, valid);

        // SLT x8, x1, x2
        instruction = {7'b0000000, 5'd2, 5'd1,
                       3'b010, 5'd8, 7'b0110011};
        #10;
        $display("SLT: ALU=%b valid=%b", alu_ctrl, valid);

        // Unsupported instruction: test invalid opcode
        instruction = 32'h00000000;
        #10;
        $display("Invalid instruction: valid=%b reg_write=%b",
                 valid, reg_write);

        $display("Decoder simulation completed.");

        $finish;

    end

endmodule
