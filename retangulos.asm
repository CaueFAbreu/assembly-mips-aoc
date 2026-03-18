.data
    frase1: .asciiz "Retângulo interseção:\n"
    frase2: .asciiz "nao ha interseção\n"
    esp:    .asciiz " "
    pula:   .asciiz "\n"

.text
main:
    li $v0, 5
    syscall
    move $t0, $v0 
    li $v0, 5
    syscall
    move $t1, $v0 
    li $v0, 5
    syscall
    move $t2, $v0 
    li $v0, 5
    syscall
    move $t3, $v0   
    li $v0, 5
    syscall
    move $t4, $v0 
    li $v0, 5
    syscall
    move $t5, $v0 
    li $v0, 5
    syscall
    move $t6, $v0
    li $v0, 5
    syscall
    move $t7, $v0 
    move $t8, $t0
    bge $t0, $t4, prox1
    move $t8, $t4
prox1:
    move $t9, $t1
    ble $t1, $t5, prox2
    move $t9, $t5
prox2:
    move $s0, $t2
    ble $t2, $t6, prox3
    move $s0, $t6
prox3:
    move $s1, $t3
    bge $t3, $t7, prox4
    move $s1, $t7
prox4:
    bge $t8, $s0, erro
    ble $t9, $s1, erro
    li $v0, 4
    la $a0, frase1
    syscall
    li $v0, 1
    move $a0, $t8
    syscall
    li $v0, 4
    la $a0, esp
    syscall
    li $v0, 1
    move $a0, $t9
    syscall
    li $v0, 4
    la $a0, esp
    syscall
    li $v0, 1
    move $a0, $s0
    syscall
    li $v0, 4
    la $a0, esp
    syscall
    li $v0, 1
    move $a0, $s1
    syscall
    li $v0, 4
    la $a0, pula
    syscall
    j fim
erro:
    li $v0, 4
    la $a0, frase2
    syscall
fim:
    li $v0, 10
    syscall
