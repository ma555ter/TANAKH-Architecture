`timescale 1ns/1ps
module m2_testbench;
    reg         clk, reset;
    wire        halt;
    wire [8:0]  pc_out;
    wire [7:0]  ir_out;
    wire [7:0]  flags_out;
    wire [23:0] data_out;
    wire        irq_out;

    integer tick_count, pivot_e7_count, pivot_7e_count, pivot_99_count, error_count;

    tanakh_top dut (
        .clk(clk), .reset(reset), .halt(halt),
        .pc_out(pc_out), .ir_out(ir_out), .flags_out(flags_out),
        .data_out(data_out), .irq_out(irq_out)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!reset) begin
            tick_count <= tick_count + 1;
            if (ir_out == 8'hE7) pivot_e7_count <= pivot_e7_count + 1;
            if (ir_out == 8'h7E) pivot_7e_count <= pivot_7e_count + 1;
            if (ir_out == 8'h99) pivot_99_count <= pivot_99_count + 1;
            if (flags_out[2]) error_count <= error_count + 1;
        end
    end

    initial begin
        clk = 0; reset = 1;
        tick_count = 0; pivot_e7_count = 0; pivot_7e_count = 0;
        pivot_99_count = 0; error_count = 0;
        #20 reset = 0;

        repeat (504) @(posedge clk);

        $display("=== M2 REPORT ===");
        $display("Ticks: %0d", tick_count);
        $display("Pivots: E7=%0d, 7E=%0d, 99=%0d",
                 pivot_e7_count, pivot_7e_count, pivot_99_count);
        $display("Errors: %0d", error_count);
        $display("KPI 1: 504 ticks: %s", (tick_count >= 504) ? "PASS" : "FAIL");
        $display("KPI 2: Pivots 3/3: %s",
                 (pivot_e7_count > 0 && pivot_7e_count > 0 && pivot_99_count > 0) ? "PASS" : "FAIL");
        $display("KPI 3: Errors 0: %s", (error_count == 0) ? "PASS" : "FAIL");

        $finish;
    end
endmodule
