module triad_memory #(
    parameter SECTOR_SIZE = 256,
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 24
) (
    input  wire                  clk,
    input  wire                  reset,
    input  wire                  read_en,
    input  wire                  write_en,
    input  wire                  reify_en,
    input  wire                  tombstone_en,
    input  wire [ADDR_WIDTH-1:0] addr_in,
    input  wire [DATA_WIDTH-1:0] data_in,
    output reg  [DATA_WIDTH-1:0] data_out,
    output reg                   data_valid,
    output reg                   ack,
    output reg                   error,
    output reg                   reify_done,
    output reg  [ADDR_WIDTH-1:0] reify_addr
);
    reg [DATA_WIDTH-1:0] mem [0:SECTOR_SIZE-1];
    wire [7:0] triad_idx = addr_in / 3;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            data_out <= 24'h0; data_valid <= 1'b0; ack <= 1'b0;
            error <= 1'b0; reify_done <= 1'b0; reify_addr <= 32'h0;
        end else begin
            ack <= 1'b0; data_valid <= 1'b0; error <= 1'b0; reify_done <= 1'b0;
            if (read_en) begin
                if (triad_idx < SECTOR_SIZE) begin data_out <= mem[triad_idx]; data_valid <= 1'b1; ack <= 1'b1; end
                else error <= 1'b1;
            end
            if (write_en) begin
                if (triad_idx < SECTOR_SIZE) begin mem[triad_idx] <= data_in; ack <= 1'b1; end
                else error <= 1'b1;
            end
            if (tombstone_en) begin
                if (triad_idx < SECTOR_SIZE) begin mem[triad_idx] <= 24'h000000; ack <= 1'b1; end
                else error <= 1'b1;
            end
            if (reify_en) begin reify_done <= 1'b1; reify_addr <= addr_in + 32'h3 * SECTOR_SIZE; end
        end
    end
endmodule
