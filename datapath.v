module datapath(
    input wire clk,
    input wire reset,

    input wire [31:0] data_in,
    input wire [31:0] data_prog,

    input wire [3:0] sel_op_alu,
    input wire sel_a_alu,
    input wire sel_reg_a_alu,
    input wire [1:0] sel_b_alu,
    input wire [1:0] sel_source,

    input wire sel_ret_r15,
    input wire [1:0] sel_pc,

    input wire pc_ld, ir_ld, wr_reg_en,
    input wire [3:0] rn_ld,

    output wire [5:0] op,
    output wire [4:0] rs, rt, rd,
    output wire a_eq_b,
    
    output wire [31:0] data_out, address_data,
    output wire [15:0] address_prog
);

    // // Porta A da ULA
    // localparam REG_RS = 0;
    // localparam REG_RT_A = 1;
    
    // localparam REG_RS_RT_A = 0;
    // localparam IMM = 1;

    // // Porta B da ULA
    // localparam REG_RT_B = 0;
    // // imm = 1
    // localparam D16_B = 2;
    // localparam SHAMT_B = 3;

    // // PC Flow Control
    // // rs = 0
    // localparam R15_PC = 1;

    // localparam RS_R15 = 0;
    // // imm = 1
    // localparam PC_NEXT = 2;
    // localparam PC_NEXT_OFFSET = 3;

    
    // entradas dos registradores
    wire [15:0] pc_in;
    wire [31:0] rn_in;
    
    // saídas dos registradores
    wire [31:0] ir, r0, r1, r2, r3, r4, r5, r6, r7, r8;
    wire [31:0] r9, r10, r11, r12, r13, r14, r15;

    // controle de PC : address_prog -> saída de PC_REG
    wire [15:0] pc_plus_1, pc_plus_offset;

    // dados obtidos à partir de IR
    wire [15:0] immediate;
    //wire [5:0] func;
    wire [4:0] shamt;
    
    // conexões entre componentes
    wire [31:0] mux_reg_alu_a_to_rs_rt, mux_alu_a_to_main_alu, mux_rs_rt_to_alu_a;
    wire [31:0] mux_reg_alu_b_to_alu_b, mux_alu_b_to_main_alu;
    
    wire [31:0] mux_rs_r15_to_pc_flow_control;


    // dados obtidos à partir de IR
    assign op = ir[31:26];
    assign rs = ir[25:21];
    assign rt = ir[20:16];
    assign immediate = ir[15:0];
    assign rd = ir[15:11];
    assign shamt = ir[10:6];
    //assign func = ir[5:0];

    assign data_out = mux_reg_alu_b_to_alu_b; // dado de RT pronto para ser salvo em Mem[addr_data]


    // ---------------------------------
    // BLOCO REFERENTE AOS REGISTRADORES

    reg_n #(.N(32)) reg_ir (
        .clk(clk),
        .reset(reset),
        .load(ir_ld),
        .d(data_prog),
        .q(ir)
    );
    
    reg_n #(.N(16)) reg_pc (
        .clk(clk),
        .reset(reset),
        .load(pc_ld),
        .d(pc_in),
        .q(address_prog)
    );

    rn_16x32b reg_rn (
        .clk(clk), .reset(reset),
        .wr_reg_en(wr_reg_en),
        .rn_ld(rn_ld), .rn_in(rn_in),
        .r0(r0), .r1(r1), .r2(r2), .r3(r3), .r4(r4), .r5(r5), .r6(r6), .r7(r7),
        .r8(r8), .r9(r9), .r10(r10), .r11(r11), .r12(r12), .r13(r13), .r14(r14), .r15(r15)
    );

    // ---------------------------------------
    // BLOCO REFERENTE À ULA E ENTRADAS DA ULA

    mux2to1 #(.WIDTH(32)) rs_rt (
        .a(mux_reg_alu_a_to_rs_rt),
        .b(mux_reg_alu_b_to_alu_b),
        .sel(sel_reg_a_alu),
        .y(mux_rs_rt_to_alu_a)
    );

    mux16to1 #(.WIDTH(32)) reg_alu_a (
        .a(r0), .b(r1), .c(r2), .d(r3),
        .e(r4), .f(r5), .g(r6), .h(r7),
        .i(r8), .j(r9), .k(r10), .l(r11),
        .m(r12), .n(r13), .o(r14), .p(r15),
        .sel(rs[3:0]),
        .y(mux_reg_alu_a_to_rs_rt)
    );

    mux2to1 #(.WIDTH(32)) alu_a (
        .a(mux_rs_rt_to_alu_a),
        .b({16'b0, immediate}),
        .sel(sel_a_alu),
        .y(mux_alu_a_to_main_alu)
    );

    mux16to1 #(.WIDTH(32)) reg_alu_b (
        .a(r0), .b(r1), .c(r2), .d(r3),
        .e(r4), .f(r5), .g(r6), .h(r7),
        .i(r8), .j(r9), .k(r10), .l(r11),
        .m(r12), .n(r13), .o(r14), .p(r15),
        .sel(rt[3:0]),
        .y(mux_reg_alu_b_to_alu_b)
    );

    mux4to1 #(.WIDTH(32)) alu_b (
        .a(mux_reg_alu_b_to_alu_b),
        .b({16'b0, immediate}),
        .c(32'd16),
        .d({27'b0, shamt}),
        .sel(sel_b_alu),
        .y(mux_alu_b_to_main_alu)
    );

    alu main_alu (
        .A(mux_alu_a_to_main_alu),
        .B(mux_alu_b_to_main_alu),
        .sel_op_alu(sel_op_alu),
        .s(address_data),
        .a_eq_b(a_eq_b)
    );

    reg [39:0] debug_src_b;
    reg [39:0] debug_src_a;
    reg [15:0] debug_reg_sel;

    // mux4to1 alu_b (.a=Reg, .b=Imm, .c=16, .d=Shamt)
    always @(*) begin
        case (sel_b_alu)
            2'b00: debug_src_b = "REG_B"; // RT
            2'b01: debug_src_b = "IMM  "; // Imediato
            2'b10: debug_src_b = "VAL16"; // Valor fixo 16
            2'b11: debug_src_b = "SHAMT"; // Shift Amount
            default: debug_src_b = "?????";
        endcase
    end

    // mux2to1 alu_a
    always @(*) begin
        case (sel_a_alu)
            1'b0: debug_src_a = "REG_A"; // RS ou RT
            1'b1: debug_src_a = "IMM  "; // Imediato
            default: debug_src_a = "?????";
        endcase
    end

    // mux2to1 rs_rt
    always @(*) begin
        case (sel_reg_a_alu)
            1'b0: debug_reg_sel = "RS"; // Endereço RS
            1'b1: debug_reg_sel = "RT"; // Endereço RT
            default: debug_reg_sel = "??";
        endcase
    end

    
    // ---------------------------------------
    // BLOCO DE REALIMENTAÇÃO DE REGISTRADORES
    

    mux4to1 #(.WIDTH(32)) source_mux (
        .a(address_data),
        .b(data_in),
        .c({16'b0,address_prog}),
        .d({32'b0}),
        .sel(sel_source),
        .y(rn_in)
    );

    reg [31:0] debug_sel_source;

    // mux2to1 source_mux
    always @(*) begin
        case (sel_source)
            1'b0: debug_sel_source = "ULA "; // Dado da ULA
            1'b1: debug_sel_source = "D_IN"; // Dado de Data_in
            2'b10: debug_sel_source = "PC+1"; // Dado de PC+1
            2'b11: debug_sel_source = "????";
            default: debug_sel_source = "????";
        endcase
    end

    // ---------------------------------
    // BLOCO REFERENTE À PC FLOW CONTROL
    mux2to1 #(.WIDTH(32)) rs_r15 (
        .a(mux_reg_alu_a_to_rs_rt),
        .b(r15),
        .sel(sel_ret_r15),
        .y(mux_rs_r15_to_pc_flow_control)
    );


    assign pc_plus_1 = address_prog + 1'b1;
    assign pc_plus_offset = pc_plus_1 + immediate;

    // selecionar a fonte de dados que realimenta os registradores
    mux4to1 #(.WIDTH(16)) pc_flow_control (
        .a(mux_rs_r15_to_pc_flow_control[15:0]),
        .b(immediate),
        .c(pc_plus_1),
        .d(pc_plus_offset),
        .sel(sel_pc),
        .y(pc_in)
    );

    reg [47:0] debug_sel_pc;
    reg [23:0] debug_sel_ret_r15;

    // mux2to1 pc_flow_control
    always @(*) begin
        case (sel_ret_r15)
            1'b0: debug_sel_ret_r15 = "RS "; // Endereço RS
            1'b1: debug_sel_ret_r15 = "R15"; // Endereço R15
            default: debug_sel_ret_r15 = "???";
        endcase
    end

    always @(*) begin
        case (sel_pc)
            1'b0: debug_sel_pc = "RS_R15"; // Endereço RS ou R15
            1'b1: debug_sel_pc = "IMM   "; // Valor imediato
            2'b10: debug_sel_pc = "PC+1  "; // PC+1
            2'b11: debug_sel_pc = "PC+OFF"; // PC+OFFSET
            default: debug_sel_pc = "??????";
        endcase
    end


endmodule