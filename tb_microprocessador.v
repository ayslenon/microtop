`timescale 1ns/1ns

module tb_microprocessador;

    // ========================================================================
    // 1. SINAIS E CONSTANTES
    // ========================================================================
    reg clk;
    reg reset;

    // Entradas do Datapath (Simuladas)
    reg [5:0] op;
    reg [4:0] rs, rt, rd;
    reg a_eq_b;

    // Saídas da Unidade de Controle (Observadas)
    wire wr_en; // Memória
    wire [3:0] sel_op_alu;
    wire sel_a_alu;
    wire sel_reg_a_alu;
    wire [1:0] sel_b_alu;
    wire [1:0] sel_source;
    wire sel_ret_r15;
    wire [1:0] sel_pc;
    wire pc_ld, ir_ld, wr_reg_en;
    wire [3:0] rn_ld;

    // Códigos de Opcode (Devem bater com seu módulo)
    localparam OP_ADD  = 5'h00;
    localparam OP_ADDI = 5'h09;
    localparam OP_LW   = 5'h0D;
    localparam OP_BEQ  = 5'h0F;
    localparam OP_JAL  = 5'h12;
    localparam OP_HALT = 5'h17;

    // ========================================================================
    // 2. INSTÂNCIA DO DUT (Device Under Test)
    // ========================================================================
    microprocessador uut (
        .clk(clk),
        .reset(reset),
        .op(op),
        .rs(rs), .rt(rt), .rd(rd),
        .a_eq_b(a_eq_b),
        
        // Saídas
        .wr_en(wr_en),
        .sel_op_alu(sel_op_alu),
        .sel_a_alu(sel_a_alu),
        .sel_reg_a_alu(sel_reg_a_alu),
        .sel_b_alu(sel_b_alu),
        .sel_source(sel_source),
        .sel_ret_r15(sel_ret_r15),
        .sel_pc(sel_pc),
        .pc_ld(pc_ld), .ir_ld(ir_ld), .wr_reg_en(wr_reg_en),
        .rn_ld(rn_ld)
    );

    // ========================================================================
    // 3. GERAÇÃO DE CLOCK (Período 10ns)
    // ========================================================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ========================================================================
    // 4. SEQUÊNCIA DE TESTES
    // ========================================================================
    initial begin
        $dumpfile("ondas_micro.vcd");
        $dumpvars(0, tb_microprocessador);
        $monitor("Time=%0t | Op=%h State=%s | PC_LD=%b IR_LD=%b | ALU_OP=%d", 
                 $time, op, uut.estado_nome, pc_ld, ir_ld, sel_op_alu);

        // --- 1. Inicialização ---
        reset = 1;
        op = 0; rs = 0; rt = 0; rd = 0; a_eq_b = 0;
        #15; // 1.5 ciclos
        reset = 0;

        // O processador deve ir para S_BUSCA automaticamente
        #10; 
        if (uut.state !== 5'd1) $display("ERRO: Nao foi para S_BUSCA apos reset");


        // --- 2. Teste Instrução ADD (R-Type) ---
        // ADD R3, R1, R2 (rd=3, rs=1, rt=2)
        $display("\n--- Teste ADD ---");
        // Ciclo DECODE: Fornecemos o Opcode
        op = OP_ADD; rd = 3; rs = 1; rt = 2;
        #10; // Clock: Busca -> Decode
        #10; // Clock: Decode -> S_ADD
        
        // Verificações no estado S_ADD
        if (wr_reg_en !== 1) $display("ERRO ADD: wr_reg_en deve ser 1");
        if (sel_op_alu !== 4'd0) $display("ERRO ADD: sel_op_alu incorreto");
        if (rn_ld !== 3) $display("ERRO ADD: destino errado (esperado R3)");
        
        #10; // Clock: S_ADD -> S_BUSCA (Volta pro inicio)


        // --- 3. Teste Instrução ADDI (I-Type) ---
        // ADDI R2, R1, IMM
        $display("\n--- Teste ADDI ---");
        op = OP_ADDI; rt = 2; rs = 1;
        // Precisamos esperar passar o ciclo de Busca e Decode novamente
        #10; // Busca -> Decode
        #10; // Decode -> S_ADDI
        
        if (sel_b_alu !== 2'b01) $display("ERRO ADDI: sel_b_alu deve ser IMM (01)");
        if (rn_ld !== 2) $display("ERRO ADDI: destino deve ser RT (R2)");
        
        #10; // Volta pra Busca


        // --- 4. Teste Instrução LW (2 Ciclos) ---
        $display("\n--- Teste LW ---");
        op = OP_LW; rt = 5;
        #10; // Busca -> Decode
        #10; // Decode -> S_LW_ADDR (Calcula Endereço)
        
        if (sel_op_alu !== 4'd0) $display("ERRO LW1: deve fazer soma de endereco");
        
        #10; // S_LW_ADDR -> S_LW_WB (Escreve no Banco)
        
        if (sel_source !== 2'b01) $display("ERRO LW2: sel_source deve ser MEM (01)");
        if (wr_reg_en !== 1) $display("ERRO LW2: deve escrever no banco");
        
        #10; // Volta pra Busca


        // --- 5. Teste Branch (BEQ) ---
        $display("\n--- Teste BEQ (Taken) ---");
        op = OP_BEQ; a_eq_b = 1; // Flag de igualdade TRUE
        #10; // Busca -> Decode
        #10; // Decode -> S_BEQ
        
        if (pc_ld !== 1) $display("ERRO BEQ: pc_ld deve ser 1 (Branch Taken)");
        if (sel_pc !== 2'b11) $display("ERRO BEQ: sel_pc deve ser PC+Offset (11)");
        
        #10; // Volta pra Busca

        $display("\n--- Teste BEQ (Not Taken) ---");
        a_eq_b = 0; // Flag FALSE
        #10; #10; // Passa busca e decode
        // No estado S_BEQ
        if (pc_ld === 1) $display("ERRO BEQ: pc_ld deve ser 0 (Branch Not Taken)");


        // --- 6. Teste HALT ---
        $display("\n--- Teste HALT ---");
        op = OP_HALT;
        #10; #10; // Chega no S_HALT
        
        // Verifica se fica preso no HALT
        #10; 
        if (uut.state !== 5'd27) $display("ERRO HALT: Saiu do estado HALT");
        #10;
        if (uut.state !== 5'd27) $display("ERRO HALT: Saiu do estado HALT");


        // ... (Seu código anterior terminava após o teste do HALT) ...

        // ====================================================================
        // 7. TESTE DE ESCRITA NA MEMÓRIA (SW) - Crítico para 'wren'
        // ====================================================================
        $display("\n--- Teste SW (Store Word) ---");
        // Resetar para sair do HALT
        reset = 1; #15; reset = 0; #10; // Volta para S_BUSCA

        op = 5'h0E; // OP_SW
        #10; // Decode
        #10; // Execução (S_SW)
        
        // Verificações
        if (wr_en !== 1) $display("ERRO SW: wren deve ser 1 (Habilitar escrita RAM)");
        if (wr_reg_en === 1) $display("ERRO SW: wr_reg_en deve ser 0 (Nao escreve no banco)");
        if (sel_b_alu !== 2'b01) $display("ERRO SW: sel_b_alu deve ser IMM (Calculo de Endereco)");

        #10; // Volta para Busca


        // ====================================================================
        // 8. TESTE DE JUMPS E SUB-ROTINAS (Fluxo Complexo)
        // ====================================================================
        
        // --- Teste JAL (Jump And Link) ---
        $display("\n--- Teste JAL ---");
        op = 5'h12; // OP_JAL
        rs = 7;     // Registrador que deve salvar o retorno (Link)
        #10; #10;   // Busca -> Decode -> S_JAL

        if (pc_ld !== 1) $display("ERRO JAL: pc_ld deve ser 1");
        if (sel_pc !== 2'b01) $display("ERRO JAL: sel_pc deve ser IMM (Jump Addr)");
        if (wr_reg_en !== 1) $display("ERRO JAL: Deve salvar retorno no banco");
        if (sel_source !== 2'b10) $display("ERRO JAL: Fonte deve ser PC+1");
        if (rn_ld !== 7) $display("ERRO JAL: Destino errado. Esperado RS (7), Recebido %d", rn_ld);

        #10; // Volta


        // --- Teste CALL (Salva fixo em R15) ---
        $display("\n--- Teste CALL ---");
        op = 5'h14; // OP_CALL
        #10; #10;   // S_CALL

        if (rn_ld !== 15) $display("ERRO CALL: Destino DEVE ser R15. Recebido %d", rn_ld);
        if (wr_reg_en !== 1) $display("ERRO CALL: wr_reg_en deve ser 1");

        #10; // Volta


        // --- Teste RET (Retorno de Sub-rotina) ---
        $display("\n--- Teste RET ---");
        op = 5'h15; // OP_RET
        #10; #10;   // S_RET

        if (pc_ld !== 1) $display("ERRO RET: pc_ld deve ser 1");
        if (sel_ret_r15 !== 1) $display("ERRO RET: sel_ret_r15 deve ser 1 (Usar R15)");
        if (sel_pc !== 2'b00) $display("ERRO RET: sel_pc deve selecionar o Mux de Retorno (00)");

        #10; // Volta


        // ====================================================================
        // 9. VARREDURA DE OPERAÇÕES DA ULA (R-TYPE)
        // ====================================================================
        $display("\n--- Varredura de Opcoes da ULA ---");
        
        // Função auxiliar simples para checar se o estado bate com o esperado
        // SUB
        op = 5'h01; // OP_SUB
        #10; #10; 
        if (sel_op_alu !== 4'd1) $display("ERRO SUB: sel_op_alu incorreto (%d)", sel_op_alu);
        #10;

        // AND
        op = 5'h02; 
        #10; #10;
        if (sel_op_alu !== 4'd2) $display("ERRO AND: sel_op_alu incorreto");
        #10;

        // SLL (Shift Left) - Verifica se pega o SHAMT
        op = 5'h05; // OP_SLL
        #10; #10;
        if (sel_op_alu !== 4'd5) $display("ERRO SLL: Operacao ULA errada");
        if (sel_b_alu !== 2'b11) $display("ERRO SLL: sel_b_alu deve ser SHAMT (11)");
        #10;

        $display("\nTestes Finalizados.");
        $finish;

        
    end

endmodule