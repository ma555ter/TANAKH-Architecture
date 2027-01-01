`timescale 1ns/1ps
module tb_isa_decoder;
    reg  [7:0] ir;
    reg        clk, reset, irq_in;
    wire [3:0] opcode, operand;
    wire [7:0] ctrl;
    wire [2:0] cycles;
    wire       valid, halt, irq_out;

    isa_decoder dut (
        .ir(ir), .clk(clk), .reset(reset), .irq_in(irq_in),
        .opcode(opcode), .operand(operand), .ctrl(ctrl),
        .cycles(cycles), .valid(valid), .halt(halt), .irq_out(irq_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1; irq_in = 0; ir = 8'h00;
        #20 reset = 0;

        ir = 8'h00; #10; $display("NOP:    ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'h10; #10; $display("READ:   ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'h20; #10; $display("WRITE:  ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'h30; #10; $display("INC_AR: ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'h40; #10; $display("JMP:    ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'h50; #10; $display("IRQ:    ctrl=%b cycles=%d irq=%b", ctrl, cycles, irq_out);
        ir = 8'h60; #10; $display("REIFY:  ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'h70; #10; $display("INVERT: ctrl=%b cycles=%d", ctrl, cycles);
        ir = 8'hD0; #10; $display("HALT:   ctrl=%b cycles=%d halt=%b", ctrl, cycles, halt);
        $finish;
    end
endmodule
