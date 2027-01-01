`timescale 1ns/1ps
module tb_tanakh_top;
    reg         clk, reset;
    wire        halt;
    wire [8:0]  pc_out;
    wire [7:0]  ir_out;
    wire [7:0]  flags_out;
    wire [23:0] data_out;
    wire        irq_out;

    tanakh_top dut (
        .clk(clk), .reset(reset), .halt(halt),
        .pc_out(pc_out), .ir_out(ir_out), .flags_out(flags_out),
        .data_out(data_out), .irq_out(irq_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1;
        #20 reset = 0;

        repeat (504) begin
            @(posedge clk);
            if (pc_out == 9'd0)
                $display("Supercycle start: PC=%0d IR=%h FLAGS=%b IRQ=%b",
                         pc_out, ir_out, flags_out, irq_out);
            if (pc_out == 9'd168)
                $display("Segment B start: PC=%0d IR=%h FLAGS=%b IRQ=%b",
                         pc_out, ir_out, flags_out, irq_out);
            if (pc_out == 9'd252)
                $display("Half cycle (360): PC=%0d IR=%h FLAGS=%b IRQ=%b",
                         pc_out, ir_out, flags_out, irq_out);
            if (pc_out == 9'd336)
                $display("Segment C start: PC=%0d IR=%h FLAGS=%b IRQ=%b",
                         pc_out, ir_out, flags_out, irq_out);
        end

        $display("End of 504 ticks");
        $finish;
    end
endmodule
