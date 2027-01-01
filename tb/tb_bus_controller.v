`timescale 1ns/1ps
module tb_bus_controller;
    reg         clk, reset, irq_in, read_req, write_req;
    reg  [31:0] addr_in;
    reg  [23:0] data_in;
    wire [31:0] addr_out;
    wire [23:0] data_out;
    wire        read_en, write_en, data_valid, addr_valid, clk_div3, irq_out, ack;
    wire [1:0]  state;

    bus_controller dut (
        .clk(clk), .reset(reset), .irq_in(irq_in),
        .read_req(read_req), .write_req(write_req),
        .addr_in(addr_in), .data_in(data_in),
        .addr_out(addr_out), .data_out(data_out),
        .read_en(read_en), .write_en(write_en),
        .data_valid(data_valid), .addr_valid(addr_valid),
        .clk_div3(clk_div3), .irq_out(irq_out), .ack(ack), .state(state)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1; irq_in = 0; read_req = 0; write_req = 0;
        addr_in = 32'h0; data_in = 24'h0;
        #20 reset = 0;

        // READ
        addr_in = 32'h1E; data_in = 24'hAABBCC; read_req = 1;
        @(posedge clk); @(posedge clk); read_req = 0;
        repeat (4) begin
            @(posedge clk);
            $display("READ: state=%b read_en=%b data_valid=%b ack=%b data_out=%h",
                     state, read_en, data_valid, ack, data_out);
        end

        // WRITE
        addr_in = 32'h3C; data_in = 24'h112233; write_req = 1;
        @(posedge clk); @(posedge clk); write_req = 0;
        repeat (4) begin
            @(posedge clk);
            $display("WRITE: state=%b write_en=%b data_valid=%b ack=%b data_out=%h",
                     state, write_en, data_valid, ack, data_out);
        end

        // IRQ
        irq_in = 1; read_req = 1; write_req = 1;
        @(posedge clk); @(posedge clk);
        $display("IRQ: irq_out=%b read_en=%b write_en=%b", irq_out, read_en, write_en);
        irq_in = 0; read_req = 0; write_req = 0;
        $finish;
    end
endmodule
