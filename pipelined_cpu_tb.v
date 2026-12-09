
module pipelined_cpu_tb;

    reg clk;
    reg reset;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] alu_result;
    wire [31:0] writeback_data;

    pipelined_cpu dut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .alu_result(alu_result),
        .writeback_data(writeback_data)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("pipeline.vcd");
        $dumpvars(0, pipelined_cpu_tb);

        clk = 0;
        reset = 1;

        #12;
        reset = 0;

        #300;

        $display("\n===== PIPELINED RISC-V RESULTS =====");

        $display("x1 = %0d", dut.rf.registers[1]);
        $display("x2 = %0d", dut.rf.registers[2]);
        $display("x3 = %0d", dut.rf.registers[3]);
        $display("x4 = %0d", dut.rf.registers[4]);
        $display("x5 = %0d", dut.rf.registers[5]);
        $display("Memory[0] = %0d", dut.dmem.memory[0]);

        if (
            dut.rf.registers[1] == 10 &&
            dut.rf.registers[2] == 5 &&
            dut.rf.registers[3] == 15 &&
            dut.rf.registers[4] == 15 &&
            dut.rf.registers[5] == 25 &&
            dut.dmem.memory[0] == 15
        )
            $display("\nPIPELINED CPU TEST PASSED!");
        else
            $display("\nPIPELINED CPU TEST FAILED!");

        $finish;

    end

endmodule
