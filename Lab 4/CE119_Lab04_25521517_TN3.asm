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
        

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
#   vao: $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra : $v0 = so chu so; chuoi ket thuc bang byte 0
#   khung 16 byte: $ra, $s0 (gia tri con lai), $s1 (vung dem), $s2 (so chu so)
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
ut_loop:                            # lay chu so thap nhat truoc (do-while: 0 -> "0")
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0
        addi  $t0, $v1, 48          # '0' + so du
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)         # ket thuc chuoi
        move  $a0, $s1              # dao chuoi chu so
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
# divu_sw: chia khong dau 32 bit theo giai thuat trong slide (33 buoc)
#   vao: $a0 = so bi chia, $a1 = so chia
#   ra : $v0 = thuong, $v1 = so du ; chia cho 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   so du 64 bit = ($t1:$t0), so chia 64 bit = ($t3:$t2), dem = $t4
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, du_start
        li    $v0, -1
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0              # so du = so bi chia (nua cao = 0)
        move  $t1, $zero
        move  $t2, $zero            # so chia dat o nua cao
        move  $t3, $a1
        move  $v0, $zero            # thuong
        li    $t4, 33
du_loop:
        sll   $v0, $v0, 1           # dich trai thuong
        sltu  $t5, $t1, $t3         # so sanh 64 bit: so du < so chia ?
        bne   $t5, $zero, du_next
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_next
du_sub:
        sltu  $t5, $t0, $t2         # muon tu nua thap
        subu  $t0, $t0, $t2         # so du = so du - so chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1           # bit thuong = 1
du_next:
        sll   $t5, $t3, 31          # dich phai so chia 64 bit
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addi  $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0
        jr    $ra

#---------------------------------------------------------------- 

# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong 

#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac 

#---------------------------------------------------------------- 

print_pair: 

        move  $t9, $a1 

        li    $v0, 34               # in so nguyen dang hex 

        syscall 

        li    $a0, 32               # dau cach 

        li    $v0, 11 

        syscall 

        move  $a0, $t9 

        li    $v0, 34 

        syscall 

        li    $a0, 10               # xuong dong 

        li    $v0, 11 

        syscall 

        jr    $ra 
