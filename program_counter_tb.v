
`timescale 1ns/1ps

module program_counter_tb;

    reg clk;
    reg reset;

    wire [31:0] pc;
    wire [31:0] next_pc;

    // PC + 4 calculation
    assign next_pc = pc + 32'd4;

    // Connect Program Counter
    program_counter uut (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Generate clock
    always #5 clk = ~clk;

    initial begin

        $dumpfile("pc.vcd");
        $dumpvars(0, program_counter_tb);

        // Initialize
        clk = 0;
        reset = 1;

        #12;
        reset = 0;

        // Display initial PC
        #1;
        $display("Initial PC = %0d", pc);

        // Observe six PC updates
        repeat (6) begin
            @(posedge clk);
            #1;
            $display("PC = %0d, Next PC = %0d",
                     pc, next_pc);
        end

        $display("Program Counter simulation completed.");

        $finish;

    end

endmodule
