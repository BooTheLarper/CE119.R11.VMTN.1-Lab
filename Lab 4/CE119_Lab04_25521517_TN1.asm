#---------------------------------------------------------------- 

# add_flags: cong hai so 32 bit va tinh co C, V (khong dung lenh nhanh) 

#   vao: $a0 = a, $a1 = b 

#   ra : $v0 = a + b (32 bit thap), $v1 = C + 2*V 

#   dung: $t0-$t2 

#---------------------------------------------------------------- 
.data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0xFFFF0000, 0x0000FFFF     # P(7) c?a b?n

.text
main:
        la   $s0, pairs          # con tr? t?i c?p ??u
        li   $s1, 5              # s? c?p
loop:
        lw   $a0, 0($s0)         # A
        lw   $a1, 4($s0)         # B
        jal  add_flags
        move $a0, $v0            # t?ng
        move $a1, $v1            # c? C + 2V
        jal  print_pair
        addi $s0, $s0, 8
        addi $s1, $s1, -1
        bgtz $s1, loop
        li   $v0, 10
        syscall

add_flags: 

        addu  $v0, $a0, $a1         # tong 32 bit, khong bao loi 

        sltu  $t0, $v0, $a0         # C = 1 khi tong (khong dau) nho hon a 

        xor   $t1, $a0, $v0         # bit 31 = 1 khi dau cua a khac dau tong 

        xor   $t2, $a1, $v0         # bit 31 = 1 khi dau cua b khac dau tong 

        and   $t1, $t1, $t2         # ca hai khac dau tong -> tran co dau 

        srl   $t1, $t1, 31          # V 

        sll   $t1, $t1, 1 

        or    $v1, $t0, $t1 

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