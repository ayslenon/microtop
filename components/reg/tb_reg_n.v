`timescale 1ns/1ns

module tb_reg_n;
    reg clk;
    reg reset;
    reg load;
    reg [31:0] d;
    wire [31:0] q;

    reg_n #(.N(32)) uut (
        .clk(clk),
        .reset(reset),
        .load(load),
        .d(d),
        .q(q)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("ondas_reg_n.vcd");
        $dumpvars(0, tb_reg_n);

        $monitor("T=%0t | reset=%b load=%b | D=0x%h | Q=0x%h", 
                 $time, reset, load, d, q);

        d = 32'h0000_0100; #10;

        reset = 1; load = 0; #12;

        reset = 0; load = 1; d = 32'hDEAD_BEEF;
        #10;

        load = 0; d = 32'hAAAA_BBBB; #10;

        load = 1; d = 32'hCAFE_D00D; #10;

        reset = 1; #5;

        $finish;
    end

endmodule