module bus_controller (
    input  wire        clk,
    input  wire        reset,
    input  wire        irq_in,
    input  wire        read_req,
    input  wire        write_req,
    input  wire [31:0] addr_in,
    input  wire [23:0] data_in,
    output reg  [31:0] addr_out,
    output reg  [23:0] data_out,
    output reg         read_en,
    output reg         write_en,
    output reg         data_valid,
    output reg         addr_valid,
    output reg         clk_div3,
    output reg         irq_out,
    output reg         ack,
    output reg  [1:0]  state
);
    localparam S_IDLE = 2'b00, S_T0 = 2'b01, S_T1 = 2'b10, S_T2 = 2'b11;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S_IDLE; addr_out <= 32'h0; data_out <= 24'h0;
            read_en <= 1'b0; write_en <= 1'b0; data_valid <= 1'b0;
            addr_valid <= 1'b0; clk_div3 <= 1'b0; irq_out <= 1'b0; ack <= 1'b0;
        end else begin
            case (state)
                S_IDLE: begin
                    ack <= 1'b0;
                    if (irq_in) begin irq_out <= 1'b1; state <= S_IDLE; end
                    else if (write_req || read_req) begin
                        addr_out <= addr_in; addr_valid <= 1'b1;
                        read_en <= read_req; write_en <= write_req;
                        state <= S_T0;
                    end
                end
                S_T0: begin data_out <= {8'h00, data_in[23:16]}; data_valid <= 1'b1; state <= S_T1; end
                S_T1: begin data_out <= {8'h00, data_in[15:8]}; state <= S_T2; end
                S_T2: begin data_out <= {8'h00, data_in[7:0]}; state <= S_IDLE; ack <= 1'b1; end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
