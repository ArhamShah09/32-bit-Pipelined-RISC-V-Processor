
module instruction_decoder (
    input [31:0] instruction,

    output reg [4:0] rs1,
    output reg [4:0] rs2,
    output reg [4:0] rd,

    output reg [2:0] alu_ctrl,
    output reg reg_write,
    output reg valid
);

    // Extract register addresses from the instruction
    wire [6:0] opcode = instruction[6:0];
    wire [2:0] funct3 = instruction[14:12];
    wire [6:0] funct7 = instruction[31:25];

    always @(*) begin

        // Default values
        rs1 = instruction[19:15];
        rs2 = instruction[24:20];
        rd = instruction[11:7];

        alu_ctrl = 3'b000;
        reg_write = 1'b0;
        valid = 1'b0;

        // Check for R-type instruction
        if (opcode == 7'b0110011) begin

            case (funct3)

                // ADD or SUB
                3'b000: begin
                    if (funct7 == 7'b0000000) begin
                        alu_ctrl = 3'b000;
                        valid = 1'b1;
                    end
                    else if (funct7 == 7'b0100000) begin
                        alu_ctrl = 3'b001;
                        valid = 1'b1;
                    end
                end

                // AND
                3'b111: begin
                    if (funct7 == 7'b0000000) begin
                        alu_ctrl = 3'b010;
                        valid = 1'b1;
                    end
                end

                // OR
                3'b110: begin
                    if (funct7 == 7'b0000000) begin
                        alu_ctrl = 3'b011;
                        valid = 1'b1;
                    end
                end

                // XOR
                3'b100: begin
                    if (funct7 == 7'b0000000) begin
                        alu_ctrl = 3'b100;
                        valid = 1'b1;
                    end
                end

                // SLT
                3'b010: begin
                    if (funct7 == 7'b0000000) begin
                        alu_ctrl = 3'b101;
                        valid = 1'b1;
                    end
                end

                default: begin
                    valid = 1'b0;
                end

            endcase

            if (valid)
                reg_write = 1'b1;

        end

    end

endmodule
