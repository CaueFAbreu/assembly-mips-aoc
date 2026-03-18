.data
    N: .word 512
    # Alocação de memória para matrizes 512x512 de precisão simples (4 bytes)
    # 512 * 512 * 4 = 1048576 bytes
    matrizA: .space 1048576
    matrizB: .space 1048576
    matrizC: .space 1048576

.text
.globl main
main:
    lw $s0, N           # $s0 = Tamanho N (512)
    li $t0, 0           # $t0 = i = 0

# --- Loop 1: for (int i = 0; i < N; i++) ---
L_I:
    bge $t0, $s0, FIM   # Se i >= N, encerra
    li $t1, 0           # $t1 = j = 0

# --- Loop 2: for (int j = 0; j < N; j++) ---
L_J:
    bge $t1, $s0, PROX_I # Se j >= N, vai para o próximo i
    mtc1 $zero, $f0     # soma ($f0) = 0.0
    li $t2, 0           # $t2 = k = 0

# --- Loop 3: for (int k = 0; k < N; k++) ---
L_K:
    bge $t2, $s0, SALVA_C # Se k >= N, salva o resultado em C[i][j]
    
    # Endereçamento A[i][k]: (i * N + k) * 4
    mul $t3, $t0, $s0   # i * N
    add $t3, $t3, $t2   # + k
    sll $t3, $t3, 2     # * 4 (tamanho do float)
    la $t4, matrizA
    add $t3, $t3, $t4   # Endereço base + offset
    lwc1 $f1, 0($t3)    # Carrega A[i][k] em $f1
    
    # Endereçamento B[k][j]: (k * N + j) * 4
    mul $t3, $t2, $s0   # k * N
    add $t3, $t3, $t1   # + j
    sll $t3, $t3, 2     # * 4
    la $t4, matrizB
    add $t3, $t3, $t4   # Endereço base + offset
    lwc1 $f2, 0($t3)    # Carrega B[k][j] em $f2
    
    # soma += A[i][k] * B[k][j]
    mul.s $f3, $f1, $f2 
    add.s $f0, $f0, $f3 
    
    addi $t2, $t2, 1    # k++
    j L_K

SALVA_C:
    # Endereçamento C[i][j]: (i * N + j) * 4
    mul $t3, $t0, $s0   # i * N
    add $t3, $t3, $t1   # + j
    sll $t3, $t3, 2     # * 4
    la $t4, matrizC
    add $t3, $t3, $t4   
    swc1 $f0, 0($t3)    # C[i][j] = soma
    
    addi $t1, $t1, 1    # j++
    j L_J

PROX_I:
    addi $t0, $t0, 1    # i++
    j L_I

FIM:
    li $v0, 10
    syscall
