module microprocessador (
    input wire clk,
    input wire reset,

    input wire [5:0] op,
    input wire [4:0] rs, rt, rd,
    input wire a_eq_b,

		output reg wr_en,

    output reg [3:0] sel_op_alu,
    output reg sel_a_alu,
    output reg sel_reg_a_alu,
    output reg [1:0] sel_b_alu,
    output reg [1:0] sel_source,

    output reg sel_ret_r15,
    output reg [1:0] sel_pc,

    output reg pc_ld, ir_ld, wr_reg_en,
    output reg [3:0] rn_ld
);

    // ========================================================================
    // 1. DEFINIÃ‡ÃƒO DOS ESTADOS
    // ========================================================================
    localparam S_INIT    = 5'd0;
    localparam S_BUSCA    = 5'd1;
    localparam S_DECODE   = 5'd2;
    
    localparam S_ADD      = 5'd3;
    localparam S_SUB      = 5'd4;
    localparam S_AND      = 5'd5;
    localparam S_OR       = 5'd6;
    localparam S_XOR      = 5'd7;
    localparam S_SLL      = 5'd8;
    localparam S_SRL      = 5'd9;
    localparam S_SLT      = 5'd10;
    localparam S_MUL      = 5'd11;

    localparam S_ADDI     = 5'd12;
    localparam S_ANDI     = 5'd13;
    localparam S_ORI      = 5'd14;
    localparam S_LUI      = 5'd15;

    localparam S_LW_ADDR  = 5'd16;
    localparam S_LW_WB    = 5'd17;
    localparam S_SW       = 5'd18;

    localparam S_BEQ      = 5'd19;
    localparam S_BNE      = 5'd20;
    localparam S_J        = 5'd21;
    localparam S_JAL      = 5'd22;
    localparam S_JR       = 5'd23;
    localparam S_CALL     = 5'd24;
    localparam S_RET      = 5'd25;
    
    localparam S_NOP      = 5'd26;
    localparam S_HALT     = 5'd27;

    // ========================================================================
    // 2. MAPEAMENTO DE OPCODES
    // ========================================================================
    localparam OP_ADD  = 5'h00;
    localparam OP_SUB  = 5'h01;
    localparam OP_AND  = 5'h02;
    localparam OP_OR   = 5'h03;
    localparam OP_XOR  = 5'h04;
    localparam OP_SLL  = 5'h05;
    localparam OP_SRL  = 5'h06;
    localparam OP_SLT  = 5'h07;
    localparam OP_MUL  = 5'h08;

    localparam OP_ADDI = 5'h09;
    localparam OP_ANDI = 5'h0A;
    localparam OP_ORI  = 5'h0B;
    localparam OP_LUI  = 5'h0C;
		
		localparam OP_LW   = 5'h0D;
    localparam OP_SW   = 5'h0E;

    localparam OP_BEQ  = 5'h0F;
    localparam OP_BNE  = 5'h10;
    localparam OP_J    = 5'h11;
    localparam OP_JAL  = 5'h12;
    localparam OP_JR   = 5'h13;
    localparam OP_CALL = 5'h14;
    localparam OP_RET  = 5'h15;
    localparam OP_NOP  = 5'h16;
    localparam OP_HALT = 5'h17;

    // ========================================================================
    // 3. LOGICA SEQUENCIAL
    // ========================================================================
    reg [4:0] state, next_state;
    reg [15*8:1] estado_nome; // String de 15 caracteres

    always @(posedge clk or posedge reset) begin
        if (reset) state <= S_INIT;
        else state <= next_state;
    end

    // ========================================================================
    // 4. LOGICA COMBINACIONAL
    // ========================================================================
    always @(*) begin
        case (state)
            S_INIT: next_state = S_BUSCA;

            S_BUSCA: next_state = S_DECODE;

            S_DECODE: begin
                case (op)
                    OP_ADD:  next_state = S_ADD;
                    OP_SUB:  next_state = S_SUB;
                    OP_AND:  next_state = S_AND;
                    OP_OR:   next_state = S_OR;
                    OP_XOR:  next_state = S_XOR;
                    OP_SLL:  next_state = S_SLL;
                    OP_SRL:  next_state = S_SRL;
                    OP_SLT:  next_state = S_SLT;
                    OP_MUL:  next_state = S_MUL;
                    
										OP_ADDI: next_state = S_ADDI;
                    OP_ANDI: next_state = S_ANDI;
                    OP_ORI:  next_state = S_ORI;
                    OP_LUI:  next_state = S_LUI;
                    
										OP_LW:   next_state = S_LW_ADDR;
                    OP_SW:   next_state = S_SW;
                    
										OP_BEQ:  next_state = S_BEQ;
                    OP_BNE:  next_state = S_BNE;
                    OP_J:    next_state = S_J;
                    OP_JAL:  next_state = S_JAL;
                    OP_JR:   next_state = S_JR;
                    OP_CALL: next_state = S_CALL;
                    OP_RET:  next_state = S_RET;
                    OP_NOP:  next_state = S_NOP;
                    OP_HALT: next_state = S_HALT;
                    default: next_state = S_BUSCA;
                endcase
            end

            // InstruÃ§Ãµes de 1 ciclo de execuÃ§Ã£o voltam para Busca
            S_ADD, S_SUB, S_AND, S_OR, S_XOR, S_SLL, S_SRL, S_SLT, S_MUL: 
                next_state = S_BUSCA;
            
            S_ADDI, S_ANDI, S_ORI, S_LUI, S_SW: 
                next_state = S_BUSCA;
            
            S_BEQ, S_BNE, S_J, S_JAL, S_JR, S_CALL, S_RET, S_NOP:
                next_state = S_BUSCA;

            // InstruÃ§Ãµes de 2 ciclos (LW)
            S_LW_ADDR: next_state = S_LW_WB;
            S_LW_WB:   next_state = S_BUSCA;

            S_HALT:    next_state = S_HALT;

            default:   next_state = S_BUSCA;
        endcase
    end

    // ========================================================================
    // 5. LOGICA DE SAÃDA
    // ========================================================================
    always @(*) begin
        sel_op_alu = 4'd0;
        sel_a_alu = 0; sel_reg_a_alu = 0;
        sel_b_alu = 2'd0; sel_source = 2'd0;
        sel_ret_r15 = 0; sel_pc = 2'd0;
        pc_ld = 0; ir_ld = 0; wr_reg_en = 0;
				rn_ld = 4'd0;
        wr_en = 0;
        
        // Mapeamento dos MUXes baseado no datapath:
        // sel_source: 00=ULA, 01=DataIn, 10=PC+1
        // sel_pc: 00=addr_data/R15, 01=IMM, 10=PC+1, 11=PC+1+Offset
				// sel_ret_r15: 0 = addr_data, 1 = R15
        // sel_a_alu: 0 = RS/RT, 1 = IMM
        // sel_reg_a_alu: 0 = RS, 1 = RT
				// sel_b_alu: 00 = RT, 01 = IMM, 10 = 5'd16, 11 = SHAMT

        case (state)
            S_INIT: begin
                estado_nome  = "S_INIT";
            end
						S_NOP: begin
                estado_nome = "S_NOP";
            end
						S_HALT: begin
                estado_nome = "S_HALT";
            end

            S_BUSCA: begin
                ir_ld = 1;
                pc_ld = 1;
                sel_pc = 2'b10; // PC = PC + 1
                estado_nome  = "S_BUSCA";
            end

						S_DECODE: begin
                ir_ld = 0;
                pc_ld = 0;
                estado_nome  = "S_DECODE";
            end
            
            S_ADD: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd0;  // ULA ADD
                sel_source = 2'b00; // WB ULA (RS + RT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_ADD";
            end

						S_SUB: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd1;  // ULA SUB
                sel_source = 2'b00; // WB ULA (RS - RT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_SUB";
            end

						S_AND: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd2;  // ULA AND
                sel_source = 2'b00; // WB ULA (RS & RT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_AND";
            end

						S_OR: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd3;  // ULA OR
                sel_source = 2'b00; // WB ULA (RS | RT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_OR";
            end

						S_XOR: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd4;  // ULA XOR
                sel_source = 2'b00; // WB ULA (RS ^ RT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_XOR";
            end

            S_SLL: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b11;  // SHAMT
                sel_reg_a_alu = 0;  // RS (dado a deslocar)
                sel_op_alu = 4'd5;  // ULA SLL
                sel_source = 2'b00; // WB ULA (RS << SHAMT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_SLL";
            end

						S_SRL: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b11;  // SHAMT
                sel_reg_a_alu = 0;  // RS (dado a deslocar)
                sel_op_alu = 4'd6;  // ULA SRL
                sel_source = 2'b00; // WB ULA (RS >> SHAMT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_SRL";
            end

						S_SLT: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd7;  // ULA SLT
                sel_source = 2'b00; // WB ULA (RS < RT ? 1 : 0)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_SLT";
            end

						S_MUL: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd8;  // ULA MUL
                sel_source = 2'b00; // WB ULA (RS * RT)
                wr_reg_en = 1;
								rn_ld = rd[3:0];
                estado_nome  = "S_MUL";
            end

						S_ADDI: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b01;  // IMM
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd0;  // ULA ADD
                sel_source = 2'b00; // WB ULA (RS + IMM)
                wr_reg_en = 1;
								rn_ld = rt[3:0];
                estado_nome  = "S_ADDI";
            end

						S_ANDI: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b01;  // IMM
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd2;  // ULA AND
                sel_source = 2'b00; // WB ULA (RS & IMM)
                wr_reg_en = 1;
								rn_ld = rt[3:0];
                estado_nome  = "S_ANDI";
            end

						S_ORI: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b01;  // IMM
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd3;  // ULA OR
                sel_source = 2'b00; // WB ULA (RS | IMM)
                wr_reg_en = 1;
								rn_ld = rt[3:0];
                estado_nome  = "S_ORI";
            end
            
            S_LUI: begin
                sel_a_alu = 1;      // IMM
                sel_b_alu = 2'b10;  // 16
                sel_op_alu = 4'd5;  // ULA SLL
                sel_source = 2'b00; // WB ULA (IMM << 16)
                wr_reg_en = 1;
								rn_ld = rt[3:0];
                estado_nome  = "S_LUI";
            end

            S_LW_ADDR: begin
                sel_a_alu = 0;     // Reg (RS/RT)
                sel_b_alu = 2'b01; // IMM
                sel_reg_a_alu = 0; // RS
                sel_op_alu = 4'd0; // ADD (RS + IMM) -> ADDR_DATA[RS + IMM]
                estado_nome  = "S_LW_ADDR";
            end

            S_LW_WB: begin
                sel_source = 2'b01; // DATA_IN (MemÃ³ria) ADDR_DATA[RS + IMM]
                wr_reg_en = 1;
								rn_ld = rt[3:0];         // RT = ADDR_DATA[RS + IMM]
                estado_nome  = "S_LW_WB";
            end

            S_SW: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b01;  // IMM
                sel_reg_a_alu = 0;  // RS
                sel_op_alu = 4'd0;  // ULA ADD
                sel_source = 2'b00; // WB ULA (RS + IMM)
                wr_en = 1;          // wr_data -> addr_data[RS + IMM] = RT
                // Datapath jÃ¡ coloca RT em data_out
                estado_nome  = "S_SW";
            end

            S_BEQ: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                if (a_eq_b) begin
                    sel_pc = 2'b11; // PC+1+OFFSET
                    pc_ld = 1;      // PC = PC+1+OFFSET
                end
                estado_nome  = "S_BEQ";
            end

						S_BNE: begin
                sel_a_alu = 0;      // Reg (RS/RT)
                sel_b_alu = 2'b00;  // Reg (RT)
                sel_reg_a_alu = 0;  // RS
                if (!a_eq_b) begin
                    sel_pc = 2'b11; // PC+1+OFFSET
                    pc_ld = 1;      // PC = PC+1+OFFSET
                end
                estado_nome  = "S_BNE";
            end

						S_J: begin
                sel_pc = 2'b01; // IMM
								pc_ld = 1;      // PC = IMM
                estado_nome  = "S_J";
            end
            
            S_JAL: begin
                wr_reg_en = 1;
                sel_source = 2'b10; // PC+1
								rn_ld = rs[3:0];          // RS = PC+1
                sel_pc = 2'b01;     // IMM (Jump Address)
                pc_ld = 1;          // PC = IMM
                estado_nome  = "S_JAL";
            end
            
            S_JR: begin
                sel_pc = 2'b00;  // Mux RS/R15
                sel_ret_r15 = 0; // Seleciona RS (nÃ£o R15)
                pc_ld = 1;       // PC = RS
                estado_nome  = "S_JR";
            end

            S_CALL: begin
                sel_source = 2'b10; // PC+1
                wr_reg_en = 1;
                rn_ld = 4'd15;      // R15 = PC+1
                sel_pc = 2'b01;     // IMM
                pc_ld = 1;          // PC = IMM
                estado_nome  = "S_CALL";
            end
            
            S_RET: begin
                sel_pc = 2'b00;  // Mux RS/R15
                sel_ret_r15 = 1; // Seleciona R15
                pc_ld = 1;       // PC = R15
                estado_nome  = "S_RET";
            end
        endcase
    end
endmodule