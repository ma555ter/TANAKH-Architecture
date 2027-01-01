`timescale 1ns/1ps
module tb_triad_memory;
    reg         clk, reset, read_en, write_en, reify_en, tombstone_en;
    reg  [31:0] addr_in;
    reg  [23:0] data_in;
    wire [23:0] data_out;
    wire        data_valid, ack, error, reify_done;
    wire [31:0] reify_addr;

    triad_memory dut (
        .clk(clk), .reset(reset),
        .read_en(read_en), .write_en(write_en),
        .reify_en(reify_en), .tombstone_en(tombstone_en),
        .addr_in(addr_in), .data_in(data_in),
        .data_out(data_out), .data_valid(data_valid),
        .ack(ack), .error(error),
        .reify_done(reify_done), .reify_addr(reify_addr)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1; read_en = 0; write_en = 0;
        reify_en = 0; tombstone_en = 0; addr_in = 32'h0; data_in = 24'h0;
        #20 reset = 0;

        // WRITE
        addr_in = 32'd30; data_in = 24'hAABBCC; write_en = 1;
        @(posedge clk); write_en = 0; @(posedge clk);
        $display("WRITE: ack=%b error=%b", ack, error);

        // READ
        addr_in = 32'd30; read_en = 1;
        @(posedge clk); read_en = 0; @(posedge clk);
        $display("READ: data_out=%h data_valid=%b ack=%b", data_out, data_valid, ack);

        // TOMBSTONE
        addr_in = 32'd30; tombstone_en = 1;
        @(posedge clk); tombstone_en = 0; @(posedge clk);
        $display("TOMBSTONE: ack=%b error=%b", ack, error);

        // READ after tombstone
        addr_in = 32'd30; read_en = 1;
        @(posedge clk); read_en = 0; @(posedge clk);
        $display("READ after tombstone: data_out=%h (should be 000000)", data_out);

        // REIFY
        addr_in = 32'h0; reify_en = 1;
        @(posedge clk); reify_en = 0; @(posedge clk);
        $display("REIFY: reify_done=%b reify_addr=%h", reify_done, reify_addr);

        $finish;
    end
endmodule
