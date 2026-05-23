`timescale 1ns/1ns
module tb_mux16to1;
    reg [31:0] t_a;
    reg [31:0] t_b;
    reg [31:0] t_c;
    reg [31:0] t_d;
    reg [31:0] t_e;
    reg [31:0] t_f;
    reg [31:0] t_g;
    reg [31:0] t_h;
    reg [31:0] t_i;
    reg [31:0] t_j;
    reg [31:0] t_k;
    reg [31:0] t_l;
    reg [31:0] t_m;
    reg [31:0] t_n;
    reg [31:0] t_o;
    reg [31:0] t_p;
    reg [3:0] t_sel;
    wire [31:0] t_y;

    mux16to1 uut (
        .a(t_a),
        .b(t_b),
        .c(t_c),
        .d(t_d),
        .e(t_e),
        .f(t_f),
        .g(t_g),
        .h(t_h),
        .i(t_i),
        .j(t_j),
        .k(t_k),
        .l(t_l),
        .m(t_m),
        .n(t_n),
        .o(t_o),
        .p(t_p),
        .sel(t_sel),
        .y(t_y)
    );

    initial begin
        $dumpfile("ondas_mux16to1.vcd");
        $dumpvars(0, tb_mux16to1);
    end

    initial begin
        $monitor("Tempo=%0t | Sel=%b A=%h B=%h C=%h D=%h E=%h F=%h G=%h H=%h I=%h J=%h K=%h L=%h M=%h N=%h O=%h P=%h | Saida=%h", 
        $time, t_sel, t_a, t_b, t_c, t_d, t_e, t_f, t_g, t_h, t_i, t_j, t_k, t_l, t_m, t_n, t_o, t_p, t_y);
        t_a = 0; t_b = 0; t_c = 0; t_d = 0; t_e = 0; t_f = 0; t_g = 0; t_h = 0; 
        t_i = 0; t_j = 0; t_k = 0; t_l = 0; t_m = 0; t_n = 0; t_o = 0; t_p = 0;
        t_sel = 0;
        #10;

        t_a = 32'hA0000000; t_b = 32'h50000000; t_c = 32'h0A000000; t_d = 32'h05000000; t_sel = 0;
        t_e = 32'h00A00000; t_f = 32'h00500000; t_g = 32'h000A0000; t_h = 32'h00050000; t_sel = 0;
        t_i = 32'h0000A000; t_j = 32'h00005000; t_k = 32'h00000A00; t_l = 32'h00000500; t_sel = 0;
        t_m = 32'h000000A0; t_n = 32'h00000050; t_o = 32'h0000000A; t_p = 32'h00000005; t_sel = 0;

        #10; t_sel = 1;
        #10; t_sel = 2;
        #10; t_sel = 3;
        #10; t_sel = 4;
        #10; t_sel = 5;
        #10; t_sel = 6;
        #10; t_sel = 7;
        #10; t_sel = 8;
        #10; t_sel = 9;
        #10; t_sel = 10;
        #10; t_sel = 11;
        #10; t_sel = 12;
        #10; t_sel = 13;
        #10; t_sel = 14;
        #10; t_sel = 15;
        #10;
        $finish;
    end

endmodule