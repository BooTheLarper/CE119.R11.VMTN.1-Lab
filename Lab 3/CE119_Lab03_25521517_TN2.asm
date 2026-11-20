.data
str1:   .asciiz "kien truc may tinh"
str2:   .asciiz "mips"
str3:   .asciiz ""
str4:   .asciiz "a bc def"
str5:   .asciiz "vi dieu khien co bo nho rat it"   # TODO: thay bang S(d) cua ban
table:  .word str1, str2, str3, str4, str5, 0

        .text
        .globl main
# ---------------------------------------------------------------
# main: duyet bang chuoi, goi reverse_words, in |chuoi|
# ---------------------------------------------------------------
main:
        la   $s0, table            # con tro toi phan tu bang
main_loop:
        lw   $a0, 0($s0)
        beqz $a0, main_exit        # gap 0 -> het bang
        move $s1, $a0              # giu dia chi chuoi de in
        jal  reverse_words
        li   $v0, 11
        li   $a0, '|'
        syscall
        move $a0, $s1
        li   $v0, 4
        syscall
        li   $v0, 11
        li   $a0, '|'
        syscall
        li   $a0, 10
        syscall
        addi $s0, $s0, 4
        j    main_loop
main_exit:
        li   $v0, 10
        syscall

# ---------------------------------------------------------------
# strlen: $a0 = dia chi chuoi -> $v0 = so ky tu (thu tuc la)
# ---------------------------------------------------------------
strlen:
        move $v0, $zero
sl_loop:
        add  $t0, $a0, $v0
        lb   $t1, 0($t0)
        beqz $t1, sl_done
        addi $v0, $v0, 1
        j    sl_loop
sl_done:
        jr   $ra

# ---------------------------------------------------------------
# rev_range: dao tai cho [$a0, $a1] (thu tuc la, khong tra gia tri)
# ---------------------------------------------------------------
rev_range:
        bgeu $a0, $a1, rr_done     # lenh dau: chay 1 lan/lan goi; xu ly doan rong
rr_loop:
        lb   $t0, 0($a0)
        lb   $t1, 0($a1)
        sb   $t1, 0($a0)
        sb   $t0, 0($a1)
        addi $a0, $a0, 1
        addi $a1, $a1, -1
        bltu $a0, $a1, rr_loop     # so sanh khong dau
rr_done:
        jr   $ra

# ---------------------------------------------------------------
# reverse_words: $a0 = dia chi chuoi (thu tuc khong la)
# Khung 16 byte: 12=$ra, 8=$s0, 4=$s1, 0=$s2
# ---------------------------------------------------------------
reverse_words:
        addi $sp, $sp, -16
        sw   $ra, 12($sp)
        sw   $s0, 8($sp)
        sw   $s1, 4($sp)
        sw   $s2, 0($sp)

        move $s0, $a0              # s0 = dia chi dau chuoi
        jal  strlen                # $a0 van la dia chi chuoi
        add  $a1, $s0, $v0
        addi $a1, $a1, -1          # a1 = dia chi ky tu cuoi
        move $a0, $s0
        jal  rev_range             # lan 1: dao toan bo chuoi

        move $s1, $s0              # start_ptr
        move $s2, $s0              # curr_ptr
rw_loop:
        lb   $t0, 0($s2)
        beqz $t0, rw_last          # gap byte 0 -> tu cuoi
        li   $t1, 32               # nap lai ' ' vi $t khong giu qua jal
        bne  $t0, $t1, rw_next
        move $a0, $s1              # gap dau cach -> dao tu [s1, s2-1]
        addi $a1, $s2, -1
        jal  rev_range
        addi $s1, $s2, 1           # tu moi bat dau sau dau cach
rw_next:
        addi $s2, $s2, 1
        j    rw_loop
rw_last:
        move $a0, $s1              # dao tu cuoi cung
        addi $a1, $s2, -1
        jal  rev_range

        lw   $s2, 0($sp)
        lw   $s1, 4($sp)
        lw   $s0, 8($sp)
        lw   $ra, 12($sp)
        addi $sp, $sp, 16
        jr   $ra