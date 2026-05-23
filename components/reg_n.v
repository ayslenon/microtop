module reg_n #(
    parameter N = 32  // Valor padrão de 8 bits
)(
    input wire clk,
    input wire reset,
    input wire load,
    input wire [N-1:0] d,
    output reg [N-1:0] q
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            q <= {N{1'b0}};
        end
        else if (load) begin
            q <= d;
        end
    end

endmodule