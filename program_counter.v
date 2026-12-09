
module program_counter (
    input clk,
    input reset,
    input [31:0] next_pc,
    output reg [31:0] pc
);

    // Update PC on every rising clock edge
    // Reset PC to zero
    always @(posedge clk or posedge reset) begin

        if (reset)
            pc <= 32'd0;

        else
            pc <= next_pc;

    end

endmodule
