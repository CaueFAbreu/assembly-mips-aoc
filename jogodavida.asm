.data
    # Matriz 8x8 contendo um "Glider" (Nave Espacial)
    tab: .word 0,0,0,0,0,0,0,0
         .word 0,0,1,0,0,0,0,0
         .word 0,0,0,1,0,0,0,0
         .word 0,1,1,1,0,0,0,0
         .word 0,0,0,0,0,0,0,0
         .word 0,0,0,0,0,0,0,0
         .word 0,0,0,0,0,0,0,0
         .word 0,0,0,0,0,0,0,0
         
    buf: .space 256         # Buffer para a próxima geração (8 * 8 * 4 bytes)
    N:   .word 8            # Dimensão da matriz
    GER: .word 20           # Quantidade de gerações a simular
    pul: .asciiz "\n"
    v:   .asciiz "O "       # Representa Célula Viva
    m:   .asciiz ". "       # Representa Célula Morta
    sep: .asciiz "----------\n"

.text
.globl main
main:
    lw $s0, N               # $s0 = N (Tamanho da Matriz = 8)
    lw $s7, GER             # $s7 = Limite de gerações
    li $s6, 0               # $s6 = Contador de gerações atual

LOOP_GERACOES:
    bge $s6, $s7, EX        # Se atingiu o limite de gerações, encerra o jogo

    # --- Etapa 1: Calcular a próxima geração e salvar no buffer ---
    li $t0, 0               # i = 0 (Linha)
L1:
    bge $t0, $s0, ATUALIZA_MATRIZ
    li $t1, 0               # j = 0 (Coluna)
L2:
    bge $t1, $s0, PROX_LINHA_L1
    li $t2, 0               # count = 0 (Vizinhos vivos)
    
    # Laços para percorrer os vizinhos (dy de -1 a 1, dx de -1 a 1)
    li $t3, -1              # dy = -1
V1:
    li $t4, 1
    bgt $t3, $t4, APLICA_REGRAS
    li $t4, -1              # dx = -1
V2:
    li $t5, 1
    bgt $t4, $t5, PROX_DY
    
    # Ignora a própria célula (dx == 0 && dy == 0)
    or $t6, $t3, $t4
    beq $t6, $zero, PROX_DX
    
    # Calcula coordenadas do vizinho
    add $t6, $t0, $t3       # ny = i + dy
    add $t7, $t1, $t4       # nx = j + dx
    
    # Verifica limites da matriz (bordas estão mortas)
    blt $t6, $zero, PROX_DX
    bge $t6, $s0, PROX_DX
    blt $t7, $zero, PROX_DX
    bge $t7, $s0, PROX_DX
    
    # Carrega estado do vizinho
    mul $t8, $t6, $s0
    add $t8, $t8, $t7
    sll $t8, $t8, 2
    la $t9, tab
    add $t8, $t8, $t9
    lw $s1, 0($t8)
    add $t2, $t2, $s1       # count += tab[ny][nx]

PROX_DX:
    addi $t4, $t4, 1
    j V2
PROX_DY:
    addi $t3, $t3, 1
    j V1

APLICA_REGRAS:
    # Carrega o estado atual da célula
    mul $t8, $t0, $s0
    add $t8, $t8, $t1
    sll $t8, $t8, 2
    la $t9, tab
    add $t9, $t8, $t9
    lw $s1, 0($t9)          # $s1 = tab[i][j]
    
    # Endereço no buffer para salvar o futuro estado
    la $s2, buf
    add $s2, $t8, $s2
    
    # Regras do Jogo
    beq $s1, $zero, C_MORTA

C_VIVA:
    li $t6, 2
    beq $t2, $t6, FICA_VIVA # Permanece viva se 2 vizinhos
    li $t6, 3
    beq $t2, $t6, FICA_VIVA # Permanece viva se 3 vizinhos
    sw $zero, 0($s2)        # Caso contrário, morre (solidão ou superlotação)
    j PROX_COLUNA_L2

C_MORTA:
    li $t6, 3
    beq $t2, $t6, FICA_VIVA # Revive se exatamente 3 vizinhos
    sw $zero, 0($s2)        # Permanece morta
    j PROX_COLUNA_L2

FICA_VIVA:
    li $t6, 1
    sw $t6, 0($s2)          # buf[i][j] = 1

PROX_COLUNA_L2:
    addi $t1, $t1, 1
    j L2

PROX_LINHA_L1:
    addi $t0, $t0, 1
    j L1

    # --- Etapa 2: Copiar Buffer para Matriz e Imprimir no Terminal ---
ATUALIZA_MATRIZ:
    li $t0, 0               # i = 0
I1:
    bge $t0, $s0, FIM_GERACAO
    li $t1, 0               # j = 0
I2:
    bge $t1, $s0, PULA_LINHA
    
    mul $t2, $t0, $s0
    add $t2, $t2, $t1
    sll $t2, $t2, 2
    
    la $t3, buf
    add $t3, $t2, $t3
    lw $t4, 0($t3)          # $t4 = buf[i][j]
    
    la $t5, tab
    add $t5, $t2, $t5
    sw $t4, 0($t5)          # tab[i][j] = buf[i][j]
    
    # Imprime caractere visual na tela
    move $a0, $t4
    beq $a0, $zero, PRINT_MORTA
    
    li $v0, 4
    la $a0, v               # Imprime "O " (Viva)
    syscall
    j PROX_COLUNA_I2

PRINT_MORTA:
    li $v0, 4
    la $a0, m               # Imprime ". " (Morta)
    syscall

PROX_COLUNA_I2:
    addi $t1, $t1, 1
    j I2

PULA_LINHA:
    li $v0, 4
    la $a0, pul
    syscall
    addi $t0, $t0, 1
    j I1

FIM_GERACAO:
    li $v0, 4
    la $a0, sep             # Imprime separador entre gerações
    syscall

    # Syscall 32: Sleep (Pausa de 500ms para criar a animação no console)
    li $v0, 32
    li $a0, 500
    syscall

    addi $s6, $s6, 1        # Incrementa contador de gerações
    j LOOP_GERACOES

EX:
    li $v0, 10              # Fim do programa
    syscall

