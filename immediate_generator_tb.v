
`timescale 1ns/1ps

module immediate_generator_tb;

    reg [31:0] instruction;
    wire [31:0] immediate;

    immediate_generator uut (
        .instruction(instruction),
        .immediate(immediate)
    );

    initial begin

        $dumpfile("immgen.vcd");
        $dumpvars(0, immediate_generator_tb);

        // Test 1: ADDI x5, x1, 10
        instruction = {
            12'd10, 5'd1, 3'b000, 5'd5, 7'b0010011
        };
        #10;
        $display("ADDI immediate = %h (expected 0000000A)",
                 immediate);

        // Test 2: ADDI x5, x1, -1
        instruction = {
            12'hFFF, 5'd1, 3'b000, 5'd5, 7'b0010011
        };
        #10;
        $display("Negative ADDI immediate = %h (expected FFFFFFFF)",
                 immediate);

        // Test 3: LW x6, 4(x2)
        instruction = {
            12'd4, 5'd2, 3'b010, 5'd6, 7'b0000011
        };
        #10;
        $display("LW immediate = %h (expected 00000004)",
                 immediate);

        // Test 4: SW x7, 8(x2)
        instruction = {
            7'b0000000, 5'd7, 5'd2, 3'b010,
            5'b01000, 7'b0100011
        };
        #10;
        $display("SW immediate = %h (expected 00000008)",
                 immediate);

        // Test 5: BEQ x1, x2, 16
        instruction = {
            1'b0, 6'b000000, 5'd2, 5'd1, 3'b000,
            4'b1000, 1'b0, 7'b1100011
        };
        #10;
        $display("BEQ immediate = %h (expected 00000010)",
                 immediate);

        // Test 6: Unsupported instruction
        instruction = 32'h00000000;
        #10;
        $display("Invalid instruction immediate = %h (expected 00000000)",
                 immediate);

        $display("Immediate Generator simulation completed.");

        $finish;

    end

endmodule
