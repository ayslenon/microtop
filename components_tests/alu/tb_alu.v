`timescale 1ns/1ns

module tb_alu;

    reg [31:0] t_A;
    reg [31:0] t_B;
    reg [3:0]  t_sel_op_alu;
    wire [31:0] t_s;
    wire t_a_eq_b;

    // Instancia a ULA
    alu uut (
        .A(t_A),
        .B(t_B),
        .sel_op_alu(t_sel_op_alu),
        .s(t_s),
        .a_eq_b(t_a_eq_b)
    );

    initial begin
        $dumpfile("ondas_alu.vcd");
        $dumpvars(0, tb_alu);
        
        $monitor("Tempo=%0t | Op=%b | A=%h B=%h | Res=%h | Zero=%b", 
                 $time, t_sel_op_alu, t_A, t_B, t_s, t_a_eq_b);

        // Teste 1: ADD -> 10 + 5 = 0F
        t_sel_op_alu = 4'b0000; t_A = 10; t_B = 5; #10;

        // Teste 2: SUB -> 10 - 5 = 05
        t_sel_op_alu = 4'b0001; #10;

        // Teste 3: AND -> 0x00FF & 0x0F0F = 0x000F
        t_sel_op_alu = 4'b0010; t_A = 32'h0000_00FF; t_B = 32'h0000_0F0F; #10;

        // Teste 4: OR -> 0x00F0 | 0x000F = 0x00FF
        t_sel_op_alu = 4'b0011; t_A = 32'h0000_00F0; t_B = 32'h0000_000F; #10;

        // Teste 5: XOR -> 0x00FA ^ 0x000F = F5
        t_sel_op_alu = 4'b0100; t_A = 32'h0000_00FA; t_B = 32'h0000_000F; #10;

        // Teste 5: SLL -> Deslocar 1 em 4 posições = 10
        t_sel_op_alu = 4'b0101; t_A = 1; t_B = 4; #10;
        
        // Teste 6: SRL -> Deslocar 1024 em 4 posições = 20
        t_sel_op_alu = 4'b0110; t_A = 32'h0000_0200; t_B = 4; #10;

        // Teste 7: SLT -> 10 < 20? Sim (Res=1)
        t_sel_op_alu = 4'b0111; t_A = 10; t_B = 20; #10;
        
        // Teste 8: SLT -> 20 < 10? Não (Res=0)
        t_A = 20; t_B = 10; #10;

        // Teste 9: MUL -> 10 * 5 = 32 (50 dec)
        t_sel_op_alu = 4'b1000; #10;

        // Teste 10: Flag (A == B)
        t_sel_op_alu = 4'b0001; t_A = 50; t_B = 50; 
        #10;

        $finish;
    end
endmodule