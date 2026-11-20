        .data
n_val:  .word 20                 
msg1:   .asciiz "F("
msg2:   .asciiz ") = "

        .text
        .globl main
main:
        la   $t0, n_val
        lw   $s0, 0($t0)           # s0 = n
        move $a0, $s0
        jal  fib_rec               # doi thanh fib_iter de do ban lap
        move $s1, $v0              # s1 = F(n)
        li   $v0, 4
        la   $a0, msg1
        syscall                    # in "F("
        li   $v0, 1
        move $a0, $s0
        syscall                    # in n
        li   $v0, 4
        la   $a0, msg2
        syscall                    # in ") = "
        li   $v0, 1
        move $a0, $s1
        syscall                    # in F(n)
        li   $v0, 10
        syscall

# ---------------------------------------------------------------
# fib_rec: $a0 = n -> $v0 = F(n). De quy dung dinh nghia.
# Khung 12 byte: 8=$ra, 4=$s0 (n), 0=$s1 (F(n-1))
# ---------------------------------------------------------------
fib_rec:
        addi $sp, $sp, -12
        sw   $ra, 8($sp)
        sw   $s0, 4($sp)
        sw   $s1, 0($sp)
        move $s0, $a0              # s0 = n
        slti $t0, $a0, 2
        beq  $t0, $zero, fr_rec    # n >= 2 -> nhanh de quy
        move $v0, $a0              # truong hop co so: F(0)=0, F(1)=1 
        j    fr_ret
fr_rec:
        addi $a0, $s0, -1
        jal  fib_rec               # F(n-1)
        move $s1, $v0
        addi $a0, $s0, -2
        jal  fib_rec               # F(n-2)
        add  $v0, $s1, $v0         # F(n-1) + F(n-2)
fr_ret:
        lw   $s1, 0($sp)
        lw   $s0, 4($sp)
        lw   $ra, 8($sp)
        addi $sp, $sp, 12
        jr   $ra

# ---------------------------------------------------------------
# fib_iter (de cho san)
# ---------------------------------------------------------------
fib_iter:
        move $v0, $zero            # a = F(0)
        li   $t0, 1                # b = F(1)
        move $t1, $zero            # i = 0
fi_loop:
        slt  $t2, $t1, $a0
        beq  $t2, $zero, fi_done
        addu $t3, $v0, $t0         # a + b
        move $v0, $t0
        move $t0, $t3
        addiu $t1, $t1, 1
        j    fi_loop
fi_done:
        jr   $ra
