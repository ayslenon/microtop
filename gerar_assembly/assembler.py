import sys

# ==============================================================================
# 1. TABELA DE OPCODES (Baseada no seu microprocessador.v)
# ==============================================================================
OPCODES = {
    'ADD':  0x00, 'SUB':  0x01, 'AND':  0x02, 'OR':   0x03,
    'XOR':  0x04, 'SLL':  0x05, 'SRL':  0x06, 'SLT':  0x07,
    'MUL':  0x08, 
    'ADDI': 0x09, 'ANDI': 0x0A, 'ORI':  0x0B, 'LUI':  0x0C,
    'LW':   0x0D, 'SW':   0x0E, 
    'BEQ':  0x0F, 'BNE':  0x10, 
    'J':    0x11, 'JAL':  0x12, 'JR':   0x13, 
    'CALL': 0x14, 'RET':  0x15, 
    'NOP':  0x16, 'HALT': 0x17
}

# ==============================================================================
# 2. FUNÇÕES AUXILIARES
# ==============================================================================
def parse_reg(reg_str):
    """Converte 'R1' ou 'r1' para inteiro 1."""
    if not reg_str.upper().startswith('R'):
        raise ValueError(f"Registrador invalido: {reg_str}")
    return int(reg_str[1:])

def to_hex32(val):
    """Converte int para string hex de 32 bits (8 chars)."""
    return f"{val & 0xFFFFFFFF:08X}"

def parse_imm(imm_str, labels, pc):
    """
    Analisa imediato, aceitando números (10, 0xA) ou Labels.
    Para Branches, calcula offset relativo. Para Jumps, usa absoluto.
    """
    if imm_str in labels:
        target_addr = labels[imm_str]
        # Se for instrução relativa (BEQ/BNE), calcula offset: Target = PC + 1 + Offset
        # Offset = Target - PC - 1
        return target_addr # O chamador decide se converte pra offset
    try:
        return int(imm_str, 0) # Aceita 10, 0x10, 0b10...
    except ValueError:
        raise ValueError(f"Imediato invalido: {imm_str}")

# ==============================================================================
# 3. ASSEMBLER CORE
# ==============================================================================
def assemble(input_file, output_file):
    lines = []
    labels = {}
    instructions = []
    
    # --- PASS 1: Ler arquivo e mapear Labels ---
    with open(input_file, 'r') as f:
        raw_lines = f.readlines()

    pc = 0
    clean_code = []
    
    for line in raw_lines:
        # Remover comentários (// ou ;) e espaços
        line = line.split('//')[0].split(';')[0].strip()
        if not line: continue
        
        # Verificar Labels (ex: "LOOP:")
        if line.endswith(':'):
            label_name = line[:-1]
            labels[label_name] = pc
            continue
        
        # Se tem label na mesma linha (ex: "LOOP: ADD...")
        if ':' in line:
            parts = line.split(':')
            label_name = parts[0].strip()
            labels[label_name] = pc
            line = parts[1].strip()
            if not line: continue

        clean_code.append((pc, line))
        pc += 1

    # --- PASS 2: Gerar Código de Máquina ---
    with open(output_file, 'w') as out:
        for pc, line in clean_code:
            parts = line.replace(',', ' ').split()
            mnemonic = parts[0].upper()
            
            if mnemonic not in OPCODES:
                print(f"Erro: Instrucao desconhecida '{mnemonic}' na linha: {line}")
                sys.exit(1)
            
            op = OPCODES[mnemonic]
            rs, rt, rd, imm, shamt = 0, 0, 0, 0, 0
            
            try:
                # Lógica por Tipo de Instrução
                
                # R-TYPE (Rd, Rs, Rt) -> ADD, SUB, AND, OR, XOR, SLT, MUL
                if mnemonic in ['ADD', 'SUB', 'AND', 'OR', 'XOR', 'SLT', 'MUL']:
                    rd = parse_reg(parts[1])
                    rs = parse_reg(parts[2])
                    rt = parse_reg(parts[3])
                
                # SHIFT (Rd, Rs, Shamt) -> SLL, SRL
                elif mnemonic in ['SLL', 'SRL']:
                    rd = parse_reg(parts[1])
                    rs = parse_reg(parts[2])
                    shamt = int(parts[3], 0)

                # I-TYPE (Rt, Rs, Imm) -> ADDI, ANDI, ORI
                elif mnemonic in ['ADDI', 'ANDI', 'ORI']:
                    rt = parse_reg(parts[1])
                    rs = parse_reg(parts[2])
                    val = parse_imm(parts[3], labels, pc)
                    imm = val & 0xFFFF

                # MEMORY (Rt, Imm(Rs)) -> LW, SW
                elif mnemonic in ['LW', 'SW']:
                    rt = parse_reg(parts[1]) # Destino/Fonte
                    # Parse "100(R0)"
                    offset_part = parts[2].split('(')[0]
                    base_part = parts[2].split('(')[1].replace(')', '')
                    imm = int(offset_part, 0) & 0xFFFF
                    rs = parse_reg(base_part)

                # LUI (Rt, Imm)
                elif mnemonic == 'LUI':
                    rt = parse_reg(parts[1])
                    imm = int(parts[2], 0) & 0xFFFF

                # BRANCH (Rs, Rt, Label) -> BEQ, BNE
                elif mnemonic in ['BEQ', 'BNE']:
                    rs = parse_reg(parts[1])
                    rt = parse_reg(parts[2])
                    target = parse_imm(parts[3], labels, pc)
                    # Calculo do Offset: Offset = Target - (PC + 1)
                    offset = target - (pc + 1)
                    imm = offset & 0xFFFF

                # JUMP (Target) -> J, CALL
                elif mnemonic in ['J', 'CALL']:
                    target = parse_imm(parts[1], labels, pc)
                    imm = target & 0xFFFF # Absolute Jump

                # JAL (Rs, Target)
                elif mnemonic == 'JAL':
                    rs = parse_reg(parts[1]) # Link Register
                    target = parse_imm(parts[2], labels, pc)
                    imm = target & 0xFFFF

                # JR (Rs)
                elif mnemonic == 'JR':
                    rs = parse_reg(parts[1])

                # RET, NOP, HALT (Sem operandos)
                else:
                    pass

                # Montagem dos 32 bits
                # Formato: [OP 6] [RS 5] [RT 5] [RD 5] [SHAMT 5] [FUNC 6]
                # Nota: Seu processador usa IMM nos bits 15:0, sobrepondo RD/SHAMT/FUNC
                
                machine_code = (op << 26) | (rs << 21) | (rt << 16)
                
                # Decide se usa RD/SHAMT ou IMM baseado no tipo
                if mnemonic in ['ADD', 'SUB', 'AND', 'OR', 'XOR', 'SLT', 'MUL', 'SLL', 'SRL']:
                    machine_code |= (rd << 11) | (shamt << 6)
                else:
                    machine_code |= (imm & 0xFFFF)
                
                out.write(to_hex32(machine_code) + "\n")
                
            except Exception as e:
                print(f"Erro ao montar '{line}': {e}")
                sys.exit(1)

    print(f"Sucesso! Arquivo '{output_file}' gerado.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Uso: python assembler.py arquivo.asm")
    else:
        input_asm = sys.argv[1]
        output_hex = "programa.hex" # Saida padrao
        assemble(input_asm, output_hex)