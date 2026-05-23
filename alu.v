module alu (
    input wire [31:0] A,
    input wire [31:0] B,
    input wire [3:0] sel_op_alu,
    
    output reg [31:0] s,
    output wire a_eq_b
);
    localparam OP_ADD = 4'b0000;
    localparam OP_SUB = 4'b0001;
    localparam OP_AND = 4'b0010;
    localparam OP_OR  = 4'b0011;
    localparam OP_XOR = 4'b0100;
    localparam OP_SLL = 4'b0101;
    localparam OP_SRL = 4'b0110;
    localparam OP_SLT = 4'b0111;
    localparam OP_MUL = 4'b1000;

    assign a_eq_b = (A == B) ? 1'b1 : 1'b0;

    reg [23:0] op_name; 

    always @(*) begin
        case (sel_op_alu)
            OP_ADD: op_name = "ADD";
            OP_SUB: op_name = "SUB";
            OP_MUL: op_name = "MUL";
            OP_AND: op_name = "AND";
            OP_OR:  op_name = "OR "; // Espaço extra para alinhar (3 chars)
            OP_XOR: op_name = "XOR";
            OP_SLL: op_name = "SLL";
            OP_SRL: op_name = "SRL";
            OP_SLT: op_name = "SLT";
            default: op_name = "???";
        endcase
    end

    always @(*) begin
        case (sel_op_alu)
            OP_ADD: s = A + B;
            OP_SUB: s = A - B;
            OP_MUL: s = A * B;

            OP_AND: s = A & B;
            OP_OR:  s = A | B;
            OP_XOR: s = A ^ B;
            
            OP_SLL: s = A << B; 
            OP_SRL: s = A >> B;
            
            OP_SLT: s = (A < B) ? {32{1'b0}} + 1'b1 : {32{1'b0}};
            
            default: s = {32{1'b0}};
        endcase
    end

endmodule