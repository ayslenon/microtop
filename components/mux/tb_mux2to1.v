`timescale 1ns/1ns
module tb_mux2to1;
    reg [31:0] t_a;
    reg [31:0] t_b;
    reg t_sel;
    wire [31:0] t_y;

    mux2to1 uut (
        .a(t_a),
        .b(t_b),
        .sel(t_sel),
        .y(t_y)
    );

    initial begin
        $dumpfile("ondas_mux2to1.vcd");
        $dumpvars(0, tb_mux2to1);
    end

    initial begin
        $monitor("Tempo=%0t | Sel=%b A=%b B=%b | Saida=%b", $time, t_sel, t_a, t_b, t_y);
        // Inicializa valores
        t_a = 0; t_b = 0; t_sel = 0;
        #10; // Espera 10ns

        // Caso 1: Sel = 0, deve passar A
        t_a = 1; t_b = 0; t_sel = 0;
        #10;

        // Caso 2: Sel = 1, deve passar B
        t_a = 1; t_b = 1; t_sel = 1; // Saída deve ser 1 (valor de B)
        #10;
        
        t_b = 0; // Saída deve cair para 0 (seguindo B)
        #10;

        $finish; // Termina a simulação
    end

endmodule