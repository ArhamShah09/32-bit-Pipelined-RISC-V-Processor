
module cpu_tb;

    reg clk;
    reg reset;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] alu_result;
    wire [31:0] writeback_data;

    // Instantiate CPU
    cpu_top uut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .alu_result(alu_result),
        .writeback_data(writeback_data)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Simulation
    initial begin

        $dumpfile("cpu.vcd");
        $dumpvars(0, cpu_tb);

        reset = 1;
        #12;
        reset = 0;

        // Run processor
        #160;

        $display("----------------------------");
        $display("RISC-V CPU RESULTS");
        $display("----------------------------");

        $display("Register x1 = %d", uut.rf.registers[1]);
        $display("Register x2 = %d", uut.rf.registers[2]);
        $display("Register x3 = %d", uut.rf.registers[3]);
        $display("Register x4 = %d", uut.rf.registers[4]);
        $display("Register x5 = %d", uut.rf.registers[5]);

        $display("Memory[0]   = %d", uut.dmem.memory[0]);

        if (uut.rf.registers[1] == 10 &&
            uut.rf.registers[2] == 5 &&
            uut.rf.registers[3] == 15 &&
            uut.rf.registers[4] == 15 &&
            uut.rf.registers[5] == 25 &&
            uut.dmem.memory[0] == 15)

            $display("COMPLETE CPU TEST PASSED!");

        else
            $display("CPU TEST FAILED!");

        $finish;
    end

    // Monitor processor activity
    initial begin
        $monitor("Time=%0t PC=%h Instruction=%h ALU=%h",
                 $time, pc, instruction, alu_result);
    end

endmodule
