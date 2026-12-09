
module cpu_top (
    input clk,
    input reset,

    output [31:0] pc,
    output [31:0] instruction,
    output [31:0] alu_result,
    output [31:0] writeback_data
);

    // Internal wires
    wire [31:0] next_pc;
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] immediate;
    wire [31:0] alu_b;
    wire [31:0] memory_data;

    wire reg_write;
    wire alu_src;
    wire mem_read;
    wire mem_write;
    wire mem_to_reg;
    wire branch;
    wire zero;
    wire branch_taken;

    wire [2:0] alu_ctrl;

    // 1. Program Counter
    program_counter pc_unit (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    // 2. Instruction Memory
    instruction_memory imem (
        .pc(pc),
        .instruction(instruction)
    );

    // 3. Control Unit
    control_unit control (
        .instruction(instruction),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_ctrl(alu_ctrl)
    );

    // 4. Immediate Generator
    immediate_generator imm_gen (
        .instruction(instruction),
        .immediate(immediate)
    );

    // 5. Register File
    register_file rf (
        .clk(clk),
        .read_addr1(instruction[19:15]),
        .read_data1(read_data1),
        .read_addr2(instruction[24:20]),
        .read_data2(read_data2),
        .write_enable(reg_write),
        .write_addr(instruction[11:7]),
        .write_data(writeback_data)
    );

    // 6. ALU input selection
    assign alu_b = alu_src ? immediate : read_data2;

    // 7. Arithmetic Logic Unit
    alu alu_unit (
        .a(read_data1),
        .b(alu_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero(zero)
    );

    // 8. Data Memory
    data_memory dmem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(memory_data)
    );

    // 9. Writeback selection
    assign writeback_data =
        mem_to_reg ? memory_data : alu_result;

    // 10. Branch decision and next PC
    assign branch_taken = branch && zero;

    assign next_pc =
        branch_taken ? (pc + immediate) : (pc + 32'd4);

endmodule
