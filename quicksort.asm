.data
    # O enunciado pede um vetor de 8K elementos (8192 palavras).
    # 8192 * 4 bytes = 32768 bytes de espaço na memória.
    array:  .space 32768   
    size:   .word 8192     

.text
.globl main
main:
    # --- 1. Inicialização do Array com Valores Aleatórios ---
    la $t0, array       # Ponteiro para o início do array
    lw $t1, size        # Tamanho máximo (8192)
    li $t2, 0           # Contador de loop (i = 0)

L_INIT_ARRAY:
    bge $t2, $t1, L_START_SORT # Se contador >= 8192, inicia a ordenação

    # Syscall 42: Gera inteiro aleatório com limite superior
    li $v0, 42          
    li $a0, 0           # ID do gerador (0 = default)
    li $a1, 10000       # Limite superior exclusivo (valores de 0 a 9999)
    syscall             # O valor gerado vai para $a0

    sw $a0, 0($t0)      # Salva o número aleatório no array
    addi $t0, $t0, 4    # Avança o ponteiro do array (4 bytes)
    addi $t2, $t2, 1    # Incrementa contador
    j L_INIT_ARRAY

    # --- 2. Preparação para o Quicksort ---
L_START_SORT:
    la $a0, array       # Argumento 1: Endereço base do array
    li $a1, 0           # Argumento 2: low = 0
    lw $t0, size
    addi $a2, $t0, -1   # Argumento 3: high = size - 1
    jal quick_sort      # Chama quick_sort(array, 0, 8191)

    # --- 3. Fim do Programa ---
    li $v0, 10
    syscall

# =========================================================
# Função Recursiva: quick_sort
# $a0 = endereço base do array
# $a1 = low
# $a2 = high
# =========================================================
quick_sort:
    # --- Prólogo ---
    addi $sp, $sp, -20  # Aloca 20 bytes na pilha
    sw $ra, 16($sp)     # Salva endereço de retorno
    sw $a1, 12($sp)     # Salva 'low'
    sw $a2, 8($sp)      # Salva 'high'
    
    move $t0, $a1       # i = low
    move $t1, $a2       # j = high
    
    # --- Cálculo do Pivot: pivot = array[(low+high)/2] ---
    add $t2, $a1, $a2   # low + high
    srl $t2, $t2, 1     # Divide por 2 (deslocamento lógico)
    sll $t2, $t2, 2     # Multiplica por 4 para obter o offset em bytes
    add $t2, $t2, $a0   # Soma endereço base
    lw $t3, 0($t2)      # $t3 = pivot

    # --- Loop Externo: while (i <= j) ---
L_WHILE_P:
    bgt $t0, $t1, L_FIM_WHILE_P

    # --- Loop Interno 1: while (array[i] < pivot) i++; ---
L_WHILE_I:
    sll $t4, $t0, 2     # Calcula offset de i (i * 4)
    add $t4, $t4, $a0   # Endereço de array[i]
    lw $t5, 0($t4)      # $t5 = array[i]
    blt $t5, $t3, L_INC_I # Se array[i] < pivot, incrementa i
    j L_WHILE_J
L_INC_I:
    addi $t0, $t0, 1    # i++
    j L_WHILE_I

    # --- Loop Interno 2: while (array[j] > pivot) j--; ---
L_WHILE_J:
    sll $t4, $t1, 2     # Calcula offset de j (j * 4)
    add $t4, $t4, $a0   # Endereço de array[j]
    lw $t5, 0($t4)      # $t5 = array[j]
    bgt $t5, $t3, L_DEC_J # Se array[j] > pivot, decrementa j
    j L_IF
L_DEC_J:
    addi $t1, $t1, -1   # j--
    j L_WHILE_J

    # --- Condicional: if (i <= j) ---
L_IF:
    bgt $t0, $t1, L_PROX # Se i > j, pula o if
    
    # Swap (troca array[i] com array[j])
    sll $t4, $t0, 2
    add $t4, $t4, $a0   # Endereço de array[i]
    lw $t6, 0($t4)      # Salva array[i] em temp ($t6)
    
    sll $t5, $t1, 2
    add $t5, $t5, $a0   # Endereço de array[j]
    lw $t7, 0($t5)      # Carrega array[j]
    
    sw $t7, 0($t4)      # array[i] = array[j]
    sw $t6, 0($t5)      # array[j] = temp
    
    addi $t0, $t0, 1    # i++
    addi $t1, $t1, -1   # j--

L_PROX:
    ble $t0, $t1, L_WHILE_P

L_FIM_WHILE_P:
    # --- Prepara para Chamadas Recursivas ---
    # Salva o estado atual de i e j na pilha do frame corrente
    sw $t0, 4($sp)      # Salva i
    sw $t1, 0($sp)      # Salva j

    # --- if (low < j) quick_sort(array, low, j); ---
    lw $a1, 12($sp)     # Recupera 'low' original
    lw $a2, 0($sp)      # Recupera 'j' atual
    blt $a1, $a2, L_CALL1
    j L_CHECK2
L_CALL1:
    jal quick_sort      # Chamada recursiva 1

    # --- if (i < high) quick_sort(array, i, high); ---
L_CHECK2:
    lw $a1, 4($sp)      # Recupera 'i' salvo na pilha do frame atual
    lw $a2, 8($sp)      # Recupera 'high' original da pilha
    blt $a1, $a2, L_CALL2
    j L_SAIR
L_CALL2:
    jal quick_sort      # Chamada recursiva 2

L_SAIR:
    # --- Epílogo ---
    lw $ra, 16($sp)     # Restaura endereço de retorno
    addi $sp, $sp, 20   # Desaloca espaço na pilha
    jr $ra              # Retorna
