.data
buf: .space 16

.text
main:
        # ---- CHON GIA TRI: bo comment 1 trong 2 ----
        li   $a0, 0xFFFFFFFF        # 4294967295
        #li  $a0, 7

        la   $a1, buf

        # ---- CHON HAM: bo comment 1 trong 2 ----
        jal  utoa
        #jal utoa_hw

        li   $v0, 10
        syscall

# --- dan o duoi: utoa, rev_range, divu_sw, utoa_hw, print_pair ---

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 / 32 (33 buoc, so chia 64 bit)
#   vao: $a0 = so bi chia, $a1 = so chia ; ra: $v0 = thuong, $v1 = du
#----------------------------------------------------------------
divu_sw:
        move  $t0, $a0
        move  $t1, $zero
        move  $t2, $a1
        move  $t3, $zero
        move  $v0, $zero
        li    $t4, 33
dv_loop:
        sltu  $t5, $t1, $t2
        bne   $t5, $zero, dv_small
        sltu  $t5, $t2, $t1
        bne   $t5, $zero, dv_sub
        sltu  $t5, $t0, $t3
        bne   $t5, $zero, dv_small
dv_sub:
        sltu  $t5, $t0, $t3
        subu  $t0, $t0, $t3
        subu  $t1, $t1, $t2
        subu  $t1, $t1, $t5
        sll   $v0, $v0, 1
        ori   $v0, $v0, 1
        j     dv_shift
dv_small:
        sll   $v0, $v0, 1
dv_shift:
        srl   $t3, $t3, 1
        sll   $t5, $t2, 31
        or    $t3, $t3, $t5
        srl   $t2, $t2, 1
        addi  $t4, $t4, -1
        bne   $t4, $zero, dv_loop
        move  $v1, $t0
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
#   vao: $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra : $v0 = so chu so; chuoi ket thuc bang byte 0
#----------------------------------------------------------------
utoa:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
ut_loop:
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0
        addi  $t0, $v1, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)
        move  $a0, $s1
        move  $a1, $zero
        addi  $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# rev_range: dao cac byte buf[i..j] tai cho
#   vao: $a0 = dia chi buffer, $a1 = i, $a2 = j ; dung $t0-$t4
#----------------------------------------------------------------
rev_range:
        addu  $t0, $a0, $a1
        addu  $t1, $a0, $a2
rr_loop:
        sltu  $t2, $t0, $t1
        beq   $t2, $zero, rr_done
        lb    $t3, 0($t0)
        lb    $t4, 0($t1)
        sb    $t4, 0($t0)
        sb    $t3, 0($t1)
        addi  $t0, $t0, 1
        addi  $t1, $t1, -1
        j     rr_loop
rr_done:
        jr    $ra

#----------------------------------------------------------------
# utoa_hw: giong utoa nhung dung lenh divu (thu tuc la)
#----------------------------------------------------------------
utoa_hw:
        move  $t0, $a0
        move  $t1, $zero
        li    $t5, 10
h_loop:
        divu  $t0, $t5
        mflo  $t0
        mfhi  $t6
        addiu $t6, $t6, 48
        addu  $t7, $a1, $t1
        sb    $t6, 0($t7)
        addi  $t1, $t1, 1
        bne   $t0, $zero, h_loop
        addu  $t7, $a1, $t1
        sb    $zero, 0($t7)
        move  $t2, $a1
        addu  $t3, $a1, $t1
        addi  $t3, $t3, -1
h_rev:
        sltu  $t4, $t2, $t3
        beq   $t4, $zero, h_done
        lb    $t8, 0($t2)
        lb    $t9, 0($t3)
        sb    $t9, 0($t2)
        sb    $t8, 0($t3)
        addi  $t2, $t2, 1
        addi  $t3, $t3, -1
        j     h_rev
h_done:
        move  $v0, $t1
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san)
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34
        syscall
        li    $a0, 32
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra
