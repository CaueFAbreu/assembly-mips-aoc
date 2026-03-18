.data
    N: .word 512
    B: .word 32         # Tamanho do Bloco (Tile)
    # Alocação de memória para matrizes 512x512
    matrizA: .space 1048576
    matrizB: .space 1048576
    matrizC: .space 1048576

.text
.globl main
main:
    lw $s0, N           # $s0 = N (512)
    lw $s1, B           # $s1 = B (32)
    li $t0, 0           # $t0 = i = 0

# --- Loop 1: for(i = 0; i < n; i += B) ---
L1:
    bge $t0, $s0, FIM
    li $t1, 0           # $t1 = j = 0
# --- Loop 2: for(j = 0; j < n; j += B) ---
L2:
    bge $t1, $s0, INC_I
    li $t2, 0           # $t2 = k = 0
# --- Loop 3: for(k = 0; k < n; k += B) ---
L3:
    bge $t2, $s0, INC_J
    move $t3, $t0       # $t3 = i1 = i
# --- Loop 4: for(i1 = i; i1 < i+B; i1++) ---
L4:
    add $t7, $t0, $s1   # Limite i+B
    bge $t3, $t7, INC_K
    move $t4, $t1       # $t4 = j1 = j
# --- Loop 5: for(j1 = j; j1 < j+B; j1++) ---
L5:
    add $t8, $t1, $s1   # Limite j+B
    bge $t4, $t8, INC_I1
    move $t5, $t2       # $t5 = k1 = k
# --- Loop 6: for(k1 = k; k1 < k+B; k1++) ---
L6:
    add $t9, $t2, $s1   # Limite k+B
    bge $t5, $t9, INC_J1

    # Endereçamento C[i1][j1]
    mul $a0, $t3, $s0
    add $a0, $a0, $t4
    sll $a0, $a0, 2
    la $s2, matrizC
    add $a0, $a0, $s2
    lwc1 $f0, 0($a0)    # Carrega valor atual de C

    # Endereçamento A[i1][k1]
    mul $a1, $t3, $s0
    add $a1, $a1, $t5
    sll $a1, $a1, 2
    la $s3, matrizA
    add $a1, $a1, $s3
    lwc1 $f1, 0($a1)

    # Endereçamento B[k1][j1]
    mul $a2, $t5, $s0
    add $a2, $a2, $t4
    sll $a2, $a2, 2
    la $s4, matrizB
    add $a2, $a2, $s4
    lwc1 $f2, 0($a2)

    # C[i1][j1] += A[i1][k1] * B[k1][j1]
    mul.s $f3, $f1, $f2
    add.s $f0, $f0, $f3
    swc1 $f0, 0($a0)    # Salva novo valor em C

    addi $t5, $t5, 1    # k1++
    j L6

INC_J1:
    addi $t4, $t4, 1    # j1++
    j L5
INC_I1:
    addi $t3, $t3, 1    # i1++
    j L4
INC_K:
    add $t2, $t2, $s1   # k += B
    j L3
INC_J:
    add $t1, $t1, $s1   # j += B
    j L2
INC_I:
    add $t0, $t0, $s1   # i += B
    j L1

FIM:
    li $v0, 10
    syscall