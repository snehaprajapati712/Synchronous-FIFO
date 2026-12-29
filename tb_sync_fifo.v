`timescale 1ns/1ps
`include "sync_fifo.v"
module tb_sync_fifo;
    reg        clk, rst, wr_en, rd_en;
    reg  [7:0] din;
    wire [7:0] dout;
    wire       full, empty;
    integer    i;

    sync_fifo dut (.clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
                   .din(din), .dout(dout), .full(full), .empty(empty));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, tb_sync_fifo);
        $monitor("t=%0t rst=%b wr=%b rd=%b din=%h dout=%h count=%0d full=%b empty=%b",
                 $time, rst, wr_en, rd_en, din, dout, dut.count, full, empty);

        clk = 0; rst = 1; wr_en = 0; rd_en = 0; din = 0;
        @(negedge clk); rst = 0;

        // write 9 values: the 9th is an overflow attempt
        wr_en = 1;
        for (i = 1; i <= 9; i = i + 1) begin
            din = i;
            @(negedge clk);
        end

        // read 3 values
        wr_en = 0; rd_en = 1;
        repeat (3) @(negedge clk);

        // read and write together
        wr_en = 1; din = 8'hAA;
        @(negedge clk);

        // read until empty, plus one underflow attempt
        wr_en = 0;
        repeat (6) @(negedge clk);

        rd_en = 0;
        @(negedge clk);
        $finish;
    end
endmodule