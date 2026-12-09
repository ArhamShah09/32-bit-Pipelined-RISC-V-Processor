
module instruction_memory (
    input [31:0] pc,
    output [31:0] instruction
);

    reg [31:0] memory [0:15];
    integer i;

    initial begin
        for (i = 0; i < 16; i = i + 1)
            memory[i] = 32'h00000013;

        // Test program
        memory[0] = 32'h00A00093; // ADDI x1, x0, 10
        memory[1] = 32'h00500113; // ADDI x2, x0, 5
        memory[2] = 32'h002081B3; // ADD x3, x1, x2
        memory[3] = 32'h00302023; // SW x3, 0(x0)
        memory[4] = 32'h00002203; // LW x4, 0(x0)
        memory[5] = 32'h001202B3; // ADD x5, x4, x1
        memory[6] = 32'h00000013; // NOP
    end

    assign instruction =
        (pc[31:6] == 0) ? memory[pc[5:2]] : 32'h00000013;

endmodule
