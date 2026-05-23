`timescale 1ns/1ns

module tb_datapath_mux;

    reg [3:0] sel_op_alu;
    reg sel_a_alu;
    reg sel_reg_a_alu;
    reg [1:0] sel_b_alu;
    reg [1:0] sel_source;

    reg clk, reset, pc_ld, ir_ld, wr_reg_en;
    reg [31:0] data_in, data_prog;
    reg sel_ret_r15; 
    reg [1:0] sel_pc;
    reg [3:0] rn_ld;

    wire [31:0] address_data;
    wire a_eq_b;

    datapath uut (
        .clk(clk), .reset(reset),
        .data_in(data_in), .data_prog(data_prog),
        .sel_op_alu(sel_op_alu),
        .sel_a_alu(sel_a_alu),
        .sel_reg_a_alu(sel_reg_a_alu),
        .sel_b_alu(sel_b_alu),
        .sel_source(sel_source),
        .sel_ret_r15(sel_ret_r15), .sel_pc(sel_pc),
        .pc_ld(pc_ld), .ir_ld(ir_ld), .rn_ld(rn_ld), .wr_reg_en(wr_reg_en),
        .address_data(address_data), .a_eq_b(a_eq_b)
    );

    initial begin
        $dumpfile("ondas_datapath_mux_ula.vcd");
        $dumpvars(0, tb_datapath_mux);

        $monitor("Tempo=%0t | Op=%b | MuxA=%b MuxB=%b | Out=0x%h | A=0x%h B=0x%h", 
                 $time, sel_op_alu, sel_a_alu, sel_b_alu, address_data,
                 uut.mux_alu_a_to_main_alu, uut.mux_alu_b_to_main_alu);

        // Simula que o Registrador 1 tem o valor 10 (0xA)
        force uut.r1 = 32'h0000_000A;
        
        // Simula que o Registrador 2 tem o valor 20 (0x14)
        force uut.r2 = 32'h0000_0014;
        
        // Simula que o Imediato (vindo da instrução) é 5
        force uut.immediate = 16'h0005;
        
        // Força os seletores de registradores (RS e RT)
        // RS aponta para R1, RT aponta para R2
        force uut.rs = 5'd1;
        force uut.rt = 5'd2;
        force uut.shamt = 5'd2; // Shift amount

        
        $display("\n--- TESTE 1: Mux A (Reg vs Imediato/PC) ---");
        // Config: Mux A pega do Banco | Mux B pega do Banco | Soma
        sel_reg_a_alu = 0; // Seleciona RS (R1)
        sel_a_alu = 0;     // Passa Reg para ULA
        sel_b_alu = 0;     // Passa Reg para ULA (RT = R2)
        sel_op_alu = 0;    // ADD
        #10;
        // Esperado: 10 + 20 = 30 (0x1E)
        if(address_data !== 30) $display("ERRO: R1 + R2 falhou. Deu %h", address_data);
        else $display("OK: R1 + R2 = %d", address_data);


        $display("\n--- TESTE 2: Mux B (Reg vs Imediato) ---");
        // Config: R1 + Imediato (5)
        sel_b_alu = 1;     // Seleciona Imediato (entrada 'b' do mux4to1)
        #10;
        // Esperado: 10 + 5 = 15 (0xF)
        if(address_data !== 15) $display("ERRO: R1 + Imm falhou. Deu %h", address_data);
        else $display("OK: R1 + Imm = %d", address_data);


        $display("\n--- TESTE 3: Troca de Registrador Fonte (Mux RS/RT) ---");
        sel_reg_a_alu = 1; // Seleciona RT (R2 = 20)
        sel_b_alu = 1;     // Mantém Imediato (5)
        #10;
        // Esperado: 20 + 5 = 25 (0x19)
        if(address_data !== 25) $display("ERRO: RT + Imm falhou. Deu %h", address_data);
        else $display("OK: R2 (via RT) + Imm = %d", address_data);


        $display("\n--- TESTE 4: Operacoes da ULA ---");
        // Resetar para R1 e R2
        sel_reg_a_alu = 0; // R1 (10)
        sel_a_alu = 0;
        sel_b_alu = 0;     // R2 (20)
        
        // SUB (10 - 20)
        sel_op_alu = 4'b0001; 
        #10; $display("SUB (10-20): %d (Hex: %h)", $signed(address_data), address_data);

        // AND (10 & 20) -> 01010 & 10100 = 00000
        sel_op_alu = 4'b0011;
        #10; $display("AND (10 & 20): %h", address_data);

        // OR  (10 | 20) -> 01010 | 10100 = 11110 (30)
        sel_op_alu = 4'b0100;
        #10; $display("OR  (10 | 20): %h", address_data);

        // SHIFT (SLL)
        sel_a_alu = 0;    // R1 (10)
        sel_b_alu = 3;    // SHAMT
        sel_op_alu = 4'b0101; // SLL
        #10;
        // R1 (10) deslocado por SHAMT (forcei 2 lá em cima) -> 10 << 2 = 40
        $display("SLL (10 << 2): %d", address_data);

        sel_a_alu = 1; // I (5)
        sel_b_alu = 2; // OP LUI (16)
        sel_op_alu = 4'b0101; // SLL
        #10;
        $display("SLL (5 << 16): %d", address_data);

        release uut.r1;
        release uut.r2;
        release uut.immediate;
        
        $finish;
    end

endmodule