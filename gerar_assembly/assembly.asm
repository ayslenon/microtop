// Meu programa de teste final
// Soma e Criptografia

ADDI R1, R0, 10    // A = 10
ADDI R2, R0, 15    // B = 15

// Chamada 1: XOR
CALL FUNC_XOR

// Chamada 2: Shift
JAL R7, FUNC_SHIFT

// Salvar e Verificar
SW R3, 100(R0)
ADDI R4, R0, 0
LW R4, 100(R0)
BNE R3, R4, ERROR
HALT

// --- Tratamento de Erro ---
ERROR:
J ERROR

// --- Funcoes ---
FUNC_XOR:
    XOR R3, R1, R2
    RET

FUNC_SHIFT:
    SLL R3, R3, 2
    JR R7