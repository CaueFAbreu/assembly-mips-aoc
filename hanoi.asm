.data
    prompt: .asciiz "Numero de discos? "
    msg1:   .asciiz "Move disco do pino "
    msg2:   .asciiz " para o pino "
    pula:   .asciiz "\n"

.text
main:
    li $v0, 4
    la $a0, prompt
    syscall
    li $v0, 5
    syscall
    move $a0, $v0
    li $a1, 'A'
    li $a2, 'B'
    li $a3, 'C'
    jal hanoi
    li $v0, 10
    syscall

hanoi:
    addi $sp, $sp, -20
    sw $ra, 16($sp)
    sw $a0, 12($sp)
    sw $a1, 8($sp)
    sw $a2, 4($sp)
    sw $a3, 0($sp)
    li $t0, 1
    bgt $a0, $t0, recursao
    li $v0, 4
    la $a0, msg1
    syscall
    li $v0, 11
    lw $a0, 8($sp)
    syscall
    li $v0, 4
    la $a0, msg2
    syscall
    li $v0, 11
    lw $a0, 0($sp)
    syscall
    li $v0, 4
    la $a0, pula
    syscall
    j fim_hanoi

recursao:
    lw $a0, 12($sp)
    addi $a0, $a0, -1
    lw $a1, 8($sp)
    lw $a2, 0($sp)
    lw $a3, 4($sp)
    jal hanoi
    li $v0, 4
    la $a0, msg1
    syscall
    li $v0, 11
    lw $a0, 8($sp)
    syscall
    li $v0, 4
    la $a0, msg2
    syscall
    li $v0, 11
    lw $a0, 0($sp)
    syscall
    li $v0, 4
    la $a0, pula
    syscall
    lw $a0, 12($sp)
    addi $a0, $a0, -1
    lw $a1, 4($sp)
    lw $a2, 8($sp)
    lw $a3, 0($sp)
    jal hanoi

fim_hanoi:
    lw $a3, 0($sp)
    lw $a2, 4($sp)
    lw $a1, 8($sp)
    lw $a0, 12($sp)
    lw $ra, 16($sp)
    addi $sp, $sp, 20
    jr $ra
