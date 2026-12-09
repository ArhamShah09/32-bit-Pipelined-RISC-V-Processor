
module control_unit (

    input [31:0] instruction,

    output reg reg_write,
    output reg alu_src,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg branch,

    output reg [2:0] alu_ctrl

);

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    always @(*) begin

        // Default values: disable all operations
        reg_write = 0;
        alu_src = 0;
        mem_read = 0;
        mem_write = 0;
        mem_to_reg = 0;
        branch = 0;
        alu_ctrl = 3'b000;

        case (opcode)

            // R-type instructions
            7'b0110011: begin

                reg_write = 1;

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0100000)
                            alu_ctrl = 3'b001; // SUB
                        else
                            alu_ctrl = 3'b000; // ADD
                    end

                    3'b111: alu_ctrl = 3'b010; // AND
                    3'b110: alu_ctrl = 3'b011; // OR
                    3'b100: alu_ctrl = 3'b100; // XOR
                    3'b010: alu_ctrl = 3'b101; // SLT

                    default: begin
                        reg_write = 0;
                    end

                endcase

            end

            // ADDI
            7'b0010011: begin
                reg_write = 1;
                alu_src = 1;
                alu_ctrl = 3'b000;
            end

            // LW
            7'b0000011: begin
                reg_write = 1;
                alu_src = 1;
                mem_read = 1;
                mem_to_reg = 1;
                alu_ctrl = 3'b000;
            end

            // SW
            7'b0100011: begin
                alu_src = 1;
                mem_write = 1;
                alu_ctrl = 3'b000;
            end

            // BEQ
            7'b1100011: begin
                branch = 1;
                alu_ctrl = 3'b001;
            end

            // Unsupported instruction
            default: begin
                reg_write = 0;
            end

        endcase

    end

endmodule
