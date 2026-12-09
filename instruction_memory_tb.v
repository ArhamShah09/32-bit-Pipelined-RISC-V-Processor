
`timescale 1ns/1ps

module instruction_memory_tb;

    reg [31:0] pc;
    wire [31:0] instruction;

    // Connect instruction memory
    instruction_memory uut (
        .pc(pc),
        .instruction(instruction)
    );

    initial begin

        $dumpfile("imem.vcd");
        $dumpvars(0, instruction_memory_tb);

        // Read instruction at address 0
        pc = 0;
        #10;
        $display("PC = %0d, Instruction = %h",
                 pc, instruction);

        // Read instruction at address 4
        pc = 4;
        #10;
        $display("PC = %0d, Instruction = %h",
                 pc, instruction);

        // Read instruction at address 8
        pc = 8;
        #10;
        $display("PC = %0d, Instruction = %h",
                 pc, instruction);

        // Read instruction at address 12
        pc = 12;
        #10;
        $display("PC = %0d, Instruction = %h",
                 pc, instruction);

        // Read unused location at address 16
        pc = 16;
        #10;
        $display("PC = %0d, Instruction = %h",
                 pc, instruction);

        // Test address outside memory range
        pc = 64;
        #10;
        $display("PC = %0d, Instruction = %h",
                 pc, instruction);

        $display("Instruction Memory simulation completed.");

        $finish;

    end

endmodule
