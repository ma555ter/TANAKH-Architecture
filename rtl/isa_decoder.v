module isa_decoder (
    input  wire [7:0] ir,
    input  wire       clk,
    input  wire       reset,
    input  wire       irq_in,
    output reg  [3:0] opcode,
    output reg  [3:0] operand,
    output reg  [7:0] ctrl,
    output reg  [2:0] cycles,
    output reg        valid,
    output reg        halt,
    output reg        irq_out
);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            opcode <= 4'h0; operand <= 4'h0; ctrl <= 8'h00;
            cycles <= 3'd1; valid <= 1'b0; halt <= 1'b0; irq_out <= 1'b0;
        end else begin
            opcode <= ir[7:4]; operand <= ir[3:0]; valid <= 1'b1;
            case (ir[7:4])
                4'h0: begin ctrl <= 8'h00; cycles <= 3'd1; end
                4'h1: begin ctrl <= 8'h01; cycles <= 3'd3; end
                4'h2: begin ctrl <= 8'h02; cycles <= 3'd3; end
                4'h3: begin ctrl <= 8'h04; cycles <= 3'd1; end
                4'h4: begin ctrl <= 8'h08; cycles <= 3'd2; end
                4'h5: begin ctrl <= 8'h10; cycles <= 3'd1; irq_out <= 1'b1; end
                4'h6: begin ctrl <= 8'h20; cycles <= 3'd4; end
                4'h7: begin ctrl <= 8'h40; cycles <= 3'd1; end
                4'hD: begin ctrl <= 8'h80; cycles <= 3'd1; halt <= 1'b1; end
                default: begin ctrl <= 8'h00; cycles <= 3'd1; end
            endcase
        end
    end
endmodule
