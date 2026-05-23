module memprog #(
    parameter ADDR_WIDTH = 16, // 16 bits = 65536 posições
    parameter DATA_WIDTH = 32,
    parameter HEX_FILE = "components/programa.hex" // Nome do arquivo a carregar
)(
    input wire clock,
    input wire [ADDR_WIDTH-1:0] address,
    output reg [DATA_WIDTH-1:0] q
);

    // Declaração da matriz de memória (Array)
    // [0 : 2^ADDR_WIDTH - 1]
    reg [DATA_WIDTH-1:0] rom_memory [0:(1<<ADDR_WIDTH)-1];

    // Carregamento do arquivo .hex
    initial begin
        // $readmemh lê hexadecimal. Use $readmemb para binário.
        $readmemh(HEX_FILE, rom_memory);
        
        // Debug: Mostra as primeiras instruções carregadas
        $display("ROM carregada com '%s'. Pos 0: %h", HEX_FILE, rom_memory[0]);
    end

    // Comportamento de Leitura Síncrona (Igual ao BlockRAM da FPGA)
    always @(posedge clock) begin
        q <= rom_memory[address];
    end

endmodule