`timescale 1ns/1ns
module tb_mux4to1;
    reg [31:0] t_a;
    reg [31:0] t_b;
    reg [31:0] t_c;
    reg [31:0] t_d;
    reg [1:0] t_sel;
    wire [31:0] t_y;

    mux4to1 uut (
        .a(t_a),
        .b(t_b),
        .c(t_c),
        .d(t_d),
        .sel(t_sel),
        .y(t_y)
    );

    initial begin
        $dumpfile("ondas_mux4to1.vcd");
        $dumpvars(0, tb_mux4to1);
    end

    initial begin
        $monitor("Tempo=%0t | Sel=%b A=%h B=%h C=%h D=%h | Saida=%h", $time, t_sel, t_a, t_b, t_c, t_d, t_y);
        t_a = 0; t_b = 0; t_c = 0; t_d = 0; t_sel = 0;
        #10;

        t_a = 32'hFF000000; t_b = 32'h00FF0000; t_c = 32'h0000FF00; t_d = 32'h000000FF; t_sel = 0;
        #10;

        t_sel = 1;
        #10;
        
        t_sel = 2;
        #10;

        t_sel = 3;
        #10;

        $finish;
    end

endmodule