
module pipelined_cpu (
    input clk,
    input reset,
    output [31:0] pc,
    output [31:0] instruction,
    output [31:0] alu_result,
    output [31:0] writeback_data
);

    // =====================================================
    // IF: INSTRUCTION FETCH
    // =====================================================

    reg [31:0] pc_reg;
    wire [31:0] next_pc;
    wire [31:0] fetch_instruction;

    assign pc = pc_reg;
    assign instruction = fetch_instruction;

    instruction_memory imem (
        .pc(pc_reg),
        .instruction(fetch_instruction)
    );

    // =====================================================
    // IF/ID PIPELINE REGISTER
    // =====================================================

    reg [31:0] ifid_pc;
    reg [31:0] ifid_instruction;

    // =====================================================
    // ID: INSTRUCTION DECODE
    // =====================================================

    wire dec_reg_write;
    wire dec_alu_src;
    wire dec_mem_read;
    wire dec_mem_write;
    wire dec_mem_to_reg;
    wire dec_branch;
    wire [2:0] dec_alu_ctrl;

    wire [31:0] dec_immediate;
    wire [31:0] dec_read_data1;
    wire [31:0] dec_read_data2;

    control_unit control (
        .instruction(ifid_instruction),
        .reg_write(dec_reg_write),
        .alu_src(dec_alu_src),
        .mem_read(dec_mem_read),
        .mem_write(dec_mem_write),
        .mem_to_reg(dec_mem_to_reg),
        .branch(dec_branch),
        .alu_ctrl(dec_alu_ctrl)
    );

    immediate_generator imm_gen (
        .instruction(ifid_instruction),
        .immediate(dec_immediate)
    );

    // =====================================================
    // WRITEBACK CONNECTION TO REGISTER FILE
    // =====================================================

    reg [31:0] memwb_alu_result;
    reg [31:0] memwb_memory_data;
    reg [4:0] memwb_rd;
    reg memwb_reg_write;
    reg memwb_mem_to_reg;

    wire [31:0] wb_data;

    assign wb_data =
        memwb_mem_to_reg ? memwb_memory_data :
                           memwb_alu_result;

    assign writeback_data = wb_data;

    register_file rf (
        .clk(clk),
        .read_addr1(ifid_instruction[19:15]),
        .read_data1(dec_read_data1),
        .read_addr2(ifid_instruction[24:20]),
        .read_data2(dec_read_data2),
        .write_enable(memwb_reg_write),
        .write_addr(memwb_rd),
        .write_data(wb_data)
    );

    // =====================================================
    // ID/EX PIPELINE REGISTER
    // =====================================================

    reg [31:0] idex_pc;
    reg [31:0] idex_read_data1;
    reg [31:0] idex_read_data2;
    reg [31:0] idex_immediate;

    reg [4:0] idex_rs1;
    reg [4:0] idex_rs2;
    reg [4:0] idex_rd;

    reg [2:0] idex_alu_ctrl;

    reg idex_reg_write;
    reg idex_alu_src;
    reg idex_mem_read;
    reg idex_mem_write;
    reg idex_mem_to_reg;
    reg idex_branch;

    // =====================================================
    // EX: EXECUTE
    // =====================================================

    // Forwarding unit

    reg [31:0] forward_a;
    reg [31:0] forward_b;

    reg [31:0] exmem_alu_result;
    reg [4:0] exmem_rd;
    reg exmem_reg_write;
    reg exmem_mem_read;
    reg exmem_mem_write;
    reg exmem_mem_to_reg;
    reg [31:0] exmem_store_data;

    always @(*) begin

        forward_a = idex_read_data1;
        forward_b = idex_read_data2;

        // Forward from EX/MEM
        if (
            exmem_reg_write &&
            !exmem_mem_to_reg &&
            exmem_rd != 0 &&
            exmem_rd == idex_rs1
        )
            forward_a = exmem_alu_result;

        else if (
            memwb_reg_write &&
            memwb_rd != 0 &&
            memwb_rd == idex_rs1
        )
            forward_a = wb_data;

        // Forward second source operand
        if (
            exmem_reg_write &&
            !exmem_mem_to_reg &&
            exmem_rd != 0 &&
            exmem_rd == idex_rs2
        )
            forward_b = exmem_alu_result;

        else if (
            memwb_reg_write &&
            memwb_rd != 0 &&
            memwb_rd == idex_rs2
        )
            forward_b = wb_data;

    end

    wire [31:0] alu_b;
    wire [31:0] ex_alu_result;
    wire ex_zero;

    assign alu_b =
        idex_alu_src ? idex_immediate : forward_b;

    alu alu_unit (
        .a(forward_a),
        .b(alu_b),
        .alu_ctrl(idex_alu_ctrl),
        .result(ex_alu_result),
        .zero(ex_zero)
    );

    assign alu_result = ex_alu_result;

    wire branch_taken;

    assign branch_taken = idex_branch && ex_zero;

    wire [31:0] branch_target;

    assign branch_target = idex_pc + idex_immediate;

    // =====================================================
    // LOAD-USE HAZARD DETECTION
    // =====================================================

    wire [6:0] ifid_opcode;

    assign ifid_opcode = ifid_instruction[6:0];

    wire uses_rs1;
    wire uses_rs2;

    assign uses_rs1 =
        (ifid_opcode == 7'b0110011) ||
        (ifid_opcode == 7'b0010011) ||
        (ifid_opcode == 7'b0000011) ||
        (ifid_opcode == 7'b0100011) ||
        (ifid_opcode == 7'b1100011);

    assign uses_rs2 =
        (ifid_opcode == 7'b0110011) ||
        (ifid_opcode == 7'b0100011) ||
        (ifid_opcode == 7'b1100011);

    wire load_use_stall;

    assign load_use_stall =
        idex_mem_read &&
        idex_rd != 0 &&
        (
            (uses_rs1 && idex_rd == ifid_instruction[19:15]) ||
            (uses_rs2 && idex_rd == ifid_instruction[24:20])
        );

    // =====================================================
    // EX/MEM PIPELINE REGISTER
    // =====================================================

    // Registers declared above for forwarding are
    // also used by the MEM stage.

    // =====================================================
    // MEM: MEMORY ACCESS
    // =====================================================

    wire [31:0] memory_read_data;

    data_memory dmem (
        .clk(clk),
        .mem_read(exmem_mem_read),
        .mem_write(exmem_mem_write),
        .address(exmem_alu_result),
        .write_data(exmem_store_data),
        .read_data(memory_read_data)
    );

    // =====================================================
    // MEM/WB PIPELINE REGISTER
    // =====================================================

    // memwb registers declared above.

    // =====================================================
    // PC UPDATE AND PIPELINE REGISTER CONTROL
    // =====================================================

    assign next_pc =
        branch_taken ? branch_target : pc_reg + 32'd4;

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            pc_reg <= 0;

            ifid_pc <= 0;
            ifid_instruction <= 32'h00000013;

            idex_pc <= 0;
            idex_read_data1 <= 0;
            idex_read_data2 <= 0;
            idex_immediate <= 0;
            idex_rs1 <= 0;
            idex_rs2 <= 0;
            idex_rd <= 0;
            idex_alu_ctrl <= 0;

            idex_reg_write <= 0;
            idex_alu_src <= 0;
            idex_mem_read <= 0;
            idex_mem_write <= 0;
            idex_mem_to_reg <= 0;
            idex_branch <= 0;

            exmem_alu_result <= 0;
            exmem_store_data <= 0;
            exmem_rd <= 0;
            exmem_reg_write <= 0;
            exmem_mem_read <= 0;
            exmem_mem_write <= 0;
            exmem_mem_to_reg <= 0;

            memwb_alu_result <= 0;
            memwb_memory_data <= 0;
            memwb_rd <= 0;
            memwb_reg_write <= 0;
            memwb_mem_to_reg <= 0;

        end

        else begin

            // MEM/WB stage
            memwb_alu_result <= exmem_alu_result;
            memwb_memory_data <= memory_read_data;
            memwb_rd <= exmem_rd;
            memwb_reg_write <= exmem_reg_write;
            memwb_mem_to_reg <= exmem_mem_to_reg;

            // EX/MEM stage
            exmem_alu_result <= ex_alu_result;
            exmem_store_data <= forward_b;
            exmem_rd <= idex_rd;
            exmem_reg_write <= idex_reg_write;
            exmem_mem_read <= idex_mem_read;
            exmem_mem_write <= idex_mem_write;
            exmem_mem_to_reg <= idex_mem_to_reg;

            if (branch_taken) begin

                // Redirect the PC and flush wrong-path instructions
                pc_reg <= branch_target;
                ifid_pc <= 0;
                ifid_instruction <= 32'h00000013;

                // Insert a bubble into ID/EX
                idex_reg_write <= 0;
                idex_alu_src <= 0;
                idex_mem_read <= 0;
                idex_mem_write <= 0;
                idex_mem_to_reg <= 0;
                idex_branch <= 0;

            end

            else if (load_use_stall) begin

                // Hold PC and IF/ID
                pc_reg <= pc_reg;

                // Insert bubble into ID/EX
                idex_reg_write <= 0;
                idex_alu_src <= 0;
                idex_mem_read <= 0;
                idex_mem_write <= 0;
                idex_mem_to_reg <= 0;
                idex_branch <= 0;

            end

            else begin

                // IF stage
                pc_reg <= next_pc;
                ifid_pc <= pc_reg;
                ifid_instruction <= fetch_instruction;

                // ID stage
                idex_pc <= ifid_pc;
                idex_read_data1 <= dec_read_data1;
                idex_read_data2 <= dec_read_data2;
                idex_immediate <= dec_immediate;

                idex_rs1 <= ifid_instruction[19:15];
                idex_rs2 <= ifid_instruction[24:20];
                idex_rd <= ifid_instruction[11:7];

                idex_alu_ctrl <= dec_alu_ctrl;

                idex_reg_write <= dec_reg_write;
                idex_alu_src <= dec_alu_src;
                idex_mem_read <= dec_mem_read;
                idex_mem_write <= dec_mem_write;
                idex_mem_to_reg <= dec_mem_to_reg;
                idex_branch <= dec_branch;

            end

        end

    end

endmodule
