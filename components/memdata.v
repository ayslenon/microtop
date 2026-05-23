module memdata #(
    parameter ADDR_WIDTH = 16, // 65536 posições
    parameter DATA_WIDTH = 32
)(
    input wire clock,
    input wire wren,                   // Write Enable
    input wire [ADDR_WIDTH-1:0] address,
    input wire [DATA_WIDTH-1:0] data,
    output reg [DATA_WIDTH-1:0] q
);

    // Matriz de Memória
    reg [DATA_WIDTH-1:0] ram_memory [0:(1<<ADDR_WIDTH)-1];
    // Opcional: Inicializar com zeros para simulação limpa
    integer i;
    initial begin
        for (i=0; i < (1<<ADDR_WIDTH); i=i+1)
            ram_memory[i] = {DATA_WIDTH{1'b0}};
    end
    // Operação de Escrita e Leitura Síncrona
    always @(posedge clock) begin
        if (wren) begin
            ram_memory[address] <= data;
            // Opção 1: Read-during-Write (lê o dado novo)
            q <= data; 
        end else begin
            // Opção 2: Leitura normal
            q <= ram_memory[address];
        end
    end
endmodule