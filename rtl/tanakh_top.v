module tanakh_top #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 24
) (
    input  wire                  clk,
    input  wire                  reset,
    output reg                   halt,
    output reg  [8:0]            pc_out,
    output reg  [7:0]            ir_out,
    output reg  [7:0]            flags_out,
    output reg  [DATA_WIDTH-1:0] data_out,
    output reg                   irq_out
);
    reg [8:0] pc;
    always @(posedge clk or posedge reset) begin
        if (reset) pc <= 9'h0;
        else if (pc == 9'd503) pc <= 9'h0;
        else pc <= pc + 1'b1;
    end
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            halt <= 1'b0; pc_out <= 9'h0; ir_out <= 8'h0;
            flags_out <= 8'h0; data_out <= 24'h0; irq_out <= 1'b0;
        end else begin
            pc_out <= pc; ir_out <= pc[7:0];
            flags_out <= {7'h0, (pc == 9'd168 || pc == 9'd336 || pc == 9'd504)};
            irq_out <= (pc == 9'd168 || pc == 9'd336 || pc == 9'd504);
        end
    end
endmodule
