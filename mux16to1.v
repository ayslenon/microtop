module mux16to1 #(
    parameter WIDTH = 32 // Valor padrão de 32 bits
)(
    input wire [WIDTH-1:0] a,
    input wire [WIDTH-1:0] b,
    input wire [WIDTH-1:0] c,
    input wire [WIDTH-1:0] d,
    input wire [WIDTH-1:0] e,
    input wire [WIDTH-1:0] f,
    input wire [WIDTH-1:0] g,
    input wire [WIDTH-1:0] h,
    input wire [WIDTH-1:0] i,
    input wire [WIDTH-1:0] j,
    input wire [WIDTH-1:0] k,
    input wire [WIDTH-1:0] l,
    input wire [WIDTH-1:0] m,
    input wire [WIDTH-1:0] n,
    input wire [WIDTH-1:0] o,
    input wire [WIDTH-1:0] p,
    input wire [3:0] sel,
    output reg [WIDTH-1:0] y
);

    always @(*) begin
        case (sel)
            4'b0000: y = a;
            4'b0001: y = b;
            4'b0010: y = c;
            4'b0011: y = d;
            4'b0100: y = e;
            4'b0101: y = f;
            4'b0110: y = g;
            4'b0111: y = h;
            4'b1000: y = i;
            4'b1001: y = j;
            4'b1010: y = k;
            4'b1011: y = l;
            4'b1100: y = m;
            4'b1101: y = n;
            4'b1110: y = o;
            4'b1111: y = p;
            default: y = {WIDTH{1'b0}};
        endcase
    end

endmodule