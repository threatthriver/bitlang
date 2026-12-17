// vm.s - BitLang 32-bit Binary VM with ARM64 NEON SIMD Acceleration

.include "src/defs.inc"

.global execute_binary

.align 2

execute_binary:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    adrp x19, code_buf@PAGE
    add x19, x19, code_buf@PAGEOFF
    adrp x20, vm_regs@PAGE
    add x20, x20, vm_regs@PAGEOFF
    adrp x27, vm_vregs@PAGE
    add x27, x27, vm_vregs@PAGEOFF
    adrp x21, insn_count@PAGE
    add x21, x21, insn_count@PAGEOFF
    ldr x21, [x21]
    mov x22, #0

.vm_loop:
    cmp x22, x21
    b.ge .vm_done

    ldr w23, [x19, x22, lsl #2]
    add x22, x22, #1

    lsr w24, w23, #24
    ubfx w25, w23, #16, #8
    and w26, w23, #0xffff

    cmp w24, #OP_HLT
    b.eq .vm_done
    cmp w24, #OP_SET_IMM
    b.eq .vm_set_imm
    cmp w24, #OP_MOV_REG
    b.eq .vm_mov_reg
    cmp w24, #OP_ADD_REG
    b.eq .vm_add_reg
    cmp w24, #OP_ADD_IMM
    b.eq .vm_add_imm
    cmp w24, #OP_SUB_REG
    b.eq .vm_sub_reg
    cmp w24, #OP_SUB_IMM
    b.eq .vm_sub_imm
    cmp w24, #OP_MUL_REG
    b.eq .vm_mul_reg
    cmp w24, #OP_JMP
    b.eq .vm_jmp
    cmp w24, #OP_JNZ
    b.eq .vm_jnz
    cmp w24, #OP_OUT_DEC
    b.eq .vm_out_dec
    cmp w24, #OP_OUT_BIN
    b.eq .vm_out_bin
    cmp w24, #OP_PUSH
    b.eq .vm_push
    cmp w24, #OP_POP
    b.eq .vm_pop
    cmp w24, #OP_CALL
    b.eq .vm_call
    cmp w24, #OP_RET
    b.eq .vm_ret
    cmp w24, #OP_VFILL
    b.eq .vm_vfill
    cmp w24, #OP_VSET
    b.eq .vm_vset
    cmp w24, #OP_VADD
    b.eq .vm_vadd
    cmp w24, #OP_VMUL
    b.eq .vm_vmul
    cmp w24, #OP_VRELU
    b.eq .vm_vrelu
    cmp w24, #OP_VDOT
    b.eq .vm_vdot
    cmp w24, #OP_VOUT
    b.eq .vm_vout
    cmp w24, #OP_XOR_REG
    b.eq .vm_xor_reg
    cmp w24, #OP_POPCNT
    b.eq .vm_popcnt
    cmp w24, #OP_VMAX
    b.eq .vm_vmax
    cmp w24, #OP_LOAD_VAR
    b.eq .vm_load_var
    cmp w24, #OP_STORE_VAR
    b.eq .vm_store_var
    cmp w24, #OP_JFALSE
    b.eq .vm_jfalse
    cmp w24, #OP_CMP_LT
    b.eq .vm_cmp_lt
    cmp w24, #OP_CMP_LE
    b.eq .vm_cmp_le
    cmp w24, #OP_CMP_GT
    b.eq .vm_cmp_gt
    cmp w24, #OP_CMP_GE
    b.eq .vm_cmp_ge
    cmp w24, #OP_CMP_EQ
    b.eq .vm_cmp_eq
    cmp w24, #OP_CMP_NE
    b.eq .vm_cmp_ne
    cmp w24, #OP_DIV_REG
    b.eq .vm_div_reg
    cmp w24, #OP_MOD_REG
    b.eq .vm_mod_reg
    cmp w24, #OP_OUT_STR
    b.eq .vm_out_str
    cmp w24, #OP_AND_REG
    b.eq .vm_and_reg
    cmp w24, #OP_OR_REG
    b.eq .vm_or_reg
    cmp w24, #OP_ARR_GET
    b.eq .vm_arr_get
    cmp w24, #OP_ARR_SET
    b.eq .vm_arr_set
    cmp w24, #OP_VSUM
    b.eq .vm_vsum
    cmp w24, #OP_SHL_REG
    b.eq .vm_shl_reg
    cmp w24, #OP_SHR_REG
    b.eq .vm_shr_reg
    cmp w24, #OP_ABS
    b.eq .vm_abs
    cmp w24, #OP_SQRT
    b.eq .vm_sqrt
    cmp w24, #OP_RAND
    b.eq .vm_rand
    cmp w24, #OP_NEG
    b.eq .vm_neg
    cmp w24, #OP_NOT
    b.eq .vm_not
    cmp w24, #OP_CLZ
    b.eq .vm_clz
    cmp w24, #OP_RBIT
    b.eq .vm_rbit
    cmp w24, #OP_MIN2
    b.eq .vm_min2
    cmp w24, #OP_MAX2
    b.eq .vm_max2
    cmp w24, #OP_POW
    b.eq .vm_pow
    cmp w24, #OP_VSUB
    b.eq .vm_vsub
    cmp w24, #OP_VMIN
    b.eq .vm_vmin
    cmp w24, #OP_VABS
    b.eq .vm_vabs
    cmp w24, #OP_VNEG
    b.eq .vm_vneg
    cmp w24, #OP_VSCALE
    b.eq .vm_vscale
    cmp w24, #OP_VCLAMP
    b.eq .vm_vclamp
    cmp w24, #OP_OUT_HEX
    b.eq .vm_out_hex
    cmp w24, #OP_ASSERT
    b.eq .vm_assert
    cmp w24, #OP_GCD
    b.eq .vm_gcd
    cmp w24, #OP_LCM
    b.eq .vm_lcm
    cmp w24, #OP_FACT
    b.eq .vm_fact
    cmp w24, #OP_FIB
    b.eq .vm_fib
    cmp w24, #OP_SIGN
    b.eq .vm_sign
    cmp w24, #OP_CLOCK
    b.eq .vm_clock
    cmp w24, #OP_VARGMAX
    b.eq .vm_vargmax
    cmp w24, #OP_VARGMIN
    b.eq .vm_vargmin
    cmp w24, #OP_VGET
    b.eq .vm_vget
    cmp w24, #OP_VDIST2
    b.eq .vm_vdist2
    cmp w24, #OP_VDIST1
    b.eq .vm_vdist1
    cmp w24, #OP_VLRELU
    b.eq .vm_vlrelu
    cmp w24, #OP_VEMIN
    b.eq .vm_vemin
    cmp w24, #OP_VEMAX
    b.eq .vm_vemax
    cmp w24, #OP_VSHR
    b.eq .vm_vshr
    cmp w24, #OP_VSHL
    b.eq .vm_vshl
    cmp w24, #OP_VABD
    b.eq .vm_vabd
    cmp w24, #OP_VNORM1
    b.eq .vm_vnorm1
    cmp w24, #OP_VRELU6
    b.eq .vm_vrelu6
    cmp w24, #OP_VNORM2
    b.eq .vm_vnorm2
    cmp w24, #OP_VSIGN
    b.eq .vm_vsign
    cmp w24, #OP_VSQ
    b.eq .vm_vsq
    cmp w24, #OP_VAND
    b.eq .vm_vand
    cmp w24, #OP_VOR
    b.eq .vm_vor
    cmp w24, #OP_VXOR
    b.eq .vm_vxor
    cmp w24, #OP_VPOPCNT
    b.eq .vm_vpopcnt
    cmp w24, #OP_VNOT
    b.eq .vm_vnot
    cmp w24, #OP_VHARDSIG
    b.eq .vm_vhardsig
    cmp w24, #OP_VMEAN
    b.eq .vm_vmean
    cmp w24, #OP_VAVG
    b.eq .vm_vavg
    cmp w24, #OP_FOPEN
    b.eq .vm_fopen
    cmp w24, #OP_FREAD_VEC
    b.eq .vm_fread_vec
    cmp w24, #OP_FCLOSE
    b.eq .vm_fclose
    cmp w24, #OP_VMOV
    b.eq .vm_vmov
    cmp w24, #OP_VMLA
    b.eq .vm_vmla
    cmp w24, #OP_VMLS
    b.eq .vm_vmls
    cmp w24, #OP_VHARDSWISH
    b.eq .vm_vhardswish
    b .vm_loop

.vm_set_imm:
    sxth x0, w26
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_mov_reg:
    and w26, w26, #7
    ldr x0, [x20, x26, lsl #3]
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_add_reg:
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    add x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_add_imm:
    ldr x0, [x20, x25, lsl #3]
    sxth x1, w26
    add x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_sub_reg:
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    sub x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_sub_imm:
    ldr x0, [x20, x25, lsl #3]
    sxth x1, w26
    sub x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_mul_reg:
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    mul x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_jmp:
    uxtw x22, w26
    b .vm_loop

.vm_jnz:
    ldr x0, [x20, x25, lsl #3]
    cbz x0, .vm_loop
    uxtw x22, w26
    b .vm_loop

.vm_out_dec:
    ldr x0, [x20, x25, lsl #3]
    bl print_s64_dec
    b .vm_loop

.vm_out_bin:
    ldr x0, [x20, x25, lsl #3]
    bl print_u32_bin
    b .vm_loop

.vm_push:
    and w25, w25, #7
    adrp x0, vm_sp@PAGE
    add x0, x0, vm_sp@PAGEOFF
    ldr x1, [x0]
    cmp x1, #256
    b.ge .vm_loop
    adrp x2, vm_stack@PAGE
    add x2, x2, vm_stack@PAGEOFF
    ldr x3, [x20, x25, lsl #3]
    str x3, [x2, x1, lsl #3]
    add x1, x1, #1
    str x1, [x0]
    b .vm_loop

.vm_pop:
    and w25, w25, #7
    adrp x0, vm_sp@PAGE
    add x0, x0, vm_sp@PAGEOFF
    ldr x1, [x0]
    cbz x1, .vm_loop
    sub x1, x1, #1
    str x1, [x0]
    adrp x2, vm_stack@PAGE
    add x2, x2, vm_stack@PAGEOFF
    ldr x3, [x2, x1, lsl #3]
    str x3, [x20, x25, lsl #3]
    b .vm_loop

.vm_call:
    adrp x0, vm_sp@PAGE
    add x0, x0, vm_sp@PAGEOFF
    ldr x1, [x0]
    cmp x1, #256
    b.ge .vm_loop
    adrp x2, vm_stack@PAGE
    add x2, x2, vm_stack@PAGEOFF
    str x22, [x2, x1, lsl #3]       // push return pc
    add x1, x1, #1
    str x1, [x0]
    uxtw x22, w26                   // jump to target pc
    b .vm_loop

.vm_ret:
    adrp x0, vm_sp@PAGE
    add x0, x0, vm_sp@PAGEOFF
    ldr x1, [x0]
    cbz x1, .vm_done
    sub x1, x1, #1
    str x1, [x0]
    adrp x2, vm_stack@PAGE
    add x2, x2, vm_stack@PAGEOFF
    ldr x22, [x2, x1, lsl #3]       // pop return pc
    b .vm_loop

.vm_vfill:
    and w25, w25, #3
    sxth w0, w26
    dup v0.4s, w0
    add x1, x27, x25, lsl #4
    str q0, [x1]
    b .vm_loop

.vm_vset:
    lsr w0, w25, #2
    and w0, w0, #3
    and w1, w25, #3
    sxth w2, w26
    add x3, x27, x0, lsl #4
    str w2, [x3, x1, lsl #2]
    b .vm_loop

.vm_vadd:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    add v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vmul:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    mul v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vrelu:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    movi v1.4s, #0
    smax v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vdot:
    and w25, w25, #7
    lsr w0, w26, #4
    and w0, w0, #3
    and w1, w26, #3
    add x2, x27, x0, lsl #4
    add x3, x27, x1, lsl #4
    ldr q0, [x2]
    ldr q1, [x3]
    mul v0.4s, v0.4s, v1.4s
    addv s0, v0.4s
    smov x4, v0.s[0]
    str x4, [x20, x25, lsl #3]
    b .vm_loop

.vm_vout:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    bl print_vec4
    b .vm_loop

.vm_xor_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    eor x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_popcnt:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x26, lsl #3]
    fmov d0, x0
    cnt v0.8b, v0.8b
    addv b0, v0.8b
    umov w1, v0.b[0]
    uxtw x1, w1
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_load_var:
    and w25, w25, #7
    and w26, w26, #63
    adrp x0, vm_vars@PAGE
    add x0, x0, vm_vars@PAGEOFF
    ldr x1, [x0, x26, lsl #3]
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_store_var:
    and w25, w25, #7
    and w26, w26, #63
    ldr x1, [x20, x25, lsl #3]
    adrp x0, vm_vars@PAGE
    add x0, x0, vm_vars@PAGEOFF
    str x1, [x0, x26, lsl #3]
    b .vm_loop

.vm_jfalse:
    ldr x0, [x20, #0]
    cbnz x0, .vm_loop
    uxtw x22, w26
    b .vm_loop

.vm_cmp_lt:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    cset x0, lt
    str x0, [x20, #0]
    b .vm_loop

.vm_cmp_le:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    cset x0, le
    str x0, [x20, #0]
    b .vm_loop

.vm_cmp_gt:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    cset x0, gt
    str x0, [x20, #0]
    b .vm_loop

.vm_cmp_ge:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    cset x0, ge
    str x0, [x20, #0]
    b .vm_loop

.vm_cmp_eq:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    cset x0, eq
    str x0, [x20, #0]
    b .vm_loop

.vm_cmp_ne:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    cset x0, ne
    str x0, [x20, #0]
    b .vm_loop

.vm_div_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    cbz x1, .vm_loop
    sdiv x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_mod_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    cbz x1, .vm_loop
    sdiv x2, x0, x1
    msub x0, x2, x1, x0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_out_str:
    adrp x0, str_pool@PAGE
    add x0, x0, str_pool@PAGEOFF
    uxtw x1, w26
    add x1, x0, x1                  // string start
    mov x2, #0
.vos_len:
    ldrb w3, [x1, x2]
    cbz w3, .vos_write
    add x2, x2, #1
    b .vos_len
.vos_write:
    mov x0, #1
    mov x16, #SYS_WRITE
    svc #0x80
    mov w0, #'\n'
    bl write_char_vm
    b .vm_loop

.vm_and_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    and x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_or_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    orr x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_arr_get:
    and w26, w26, #15               // arr_id
    ldr x1, [x20, #8]               // r1 = index
    and x1, x1, #63
    lsl x2, x26, #9                 // arr_id * 512
    lsl x1, x1, #3                  // idx * 8
    add x2, x2, x1
    adrp x3, vm_arrays@PAGE
    add x3, x3, vm_arrays@PAGEOFF
    ldr x0, [x3, x2]
    str x0, [x20, #0]               // r0 = value
    b .vm_loop

.vm_arr_set:
    and w26, w26, #15               // arr_id
    ldr x0, [x20, #0]               // r0 = value
    ldr x1, [x20, #8]               // r1 = index
    and x1, x1, #63
    lsl x2, x26, #9
    lsl x1, x1, #3
    add x2, x2, x1
    adrp x3, vm_arrays@PAGE
    add x3, x3, vm_arrays@PAGEOFF
    str x0, [x3, x2]
    b .vm_loop

.vm_vmax:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    smaxv s0, v0.4s
    smov x1, v0.s[0]
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_vsum:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    addv s0, v0.4s
    smov x1, v0.s[0]
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_shl_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    lsl x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_shr_reg:
    and w25, w25, #7
    and w26, w26, #7
    ldr x0, [x20, x25, lsl #3]
    ldr x1, [x20, x26, lsl #3]
    asr x0, x0, x1
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_abs:
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    cmp x0, #0
    b.ge .vabs_ok
    neg x0, x0
.vabs_ok:
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_sqrt:
    // Integer sqrt(r0) -> r0
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    cmp x0, #0
    b.le .vsq_zero
    mov x1, #0                      // res = 0
    mov x2, #1                      // bit = 1 << 30
    lsl x2, x2, #30
.vsq_shift:
    cmp x2, x0
    b.le .vsq_loop
    lsr x2, x2, #2
    b .vsq_shift
.vsq_loop:
    cbz x2, .vsq_done
    add x3, x1, x2
    cmp x0, x3
    b.lt .vsq_else
    sub x0, x0, x3
    lsr x1, x1, #1
    add x1, x1, x2
    b .vsq_next
.vsq_else:
    lsr x1, x1, #1
.vsq_next:
    lsr x2, x2, #2
    b .vsq_loop
.vsq_done:
    str x1, [x20, x25, lsl #3]
    b .vm_loop
.vsq_zero:
    str xzr, [x20, x25, lsl #3]
    b .vm_loop

.vm_rand:
    // xorshift64 PRNG -> r[dst] (masked to positive 31-bit)
    and w25, w25, #7
    adrp x1, prng_state@PAGE
    add x1, x1, prng_state@PAGEOFF
    ldr x0, [x1]
    eor x0, x0, x0, lsl #13
    eor x0, x0, x0, lsr #7
    eor x0, x0, x0, lsl #17
    str x0, [x1]
    mov x2, #0x7fffffff
    and x0, x0, x2
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_neg:
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    neg x0, x0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_not:
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    mvn x0, x0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_clz:
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    clz x0, x0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_rbit:
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    rbit x0, x0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_min2:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    csel x0, x0, x1, le
    str x0, [x20, #0]
    b .vm_loop

.vm_max2:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, x1
    csel x0, x0, x1, ge
    str x0, [x20, #0]
    b .vm_loop

.vm_pow:
    // r0 = r0 ** r1 (r1 >= 0)
    ldr x0, [x20, #0]               // base
    ldr x1, [x20, #8]               // exp
    mov x2, #1                      // acc
.vpow_loop:
    cmp x1, #0
    b.le .vpow_done
    tst x1, #1
    b.eq .vpow_even
    mul x2, x2, x0
.vpow_even:
    mul x0, x0, x0
    lsr x1, x1, #1
    b .vpow_loop
.vpow_done:
    str x2, [x20, #0]
    b .vm_loop

.vm_vsub:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    sub v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vmin:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    sminv s0, v0.4s
    smov x1, v0.s[0]
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_vabs:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    abs v0.4s, v0.4s
    str q0, [x0]
    b .vm_loop

.vm_vneg:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    neg v0.4s, v0.4s
    str q0, [x0]
    b .vm_loop

.vm_vscale:
    and w25, w25, #3
    sxth w0, w26
    dup v1.4s, w0
    add x1, x27, x25, lsl #4
    ldr q0, [x1]
    mul v0.4s, v0.4s, v1.4s
    str q0, [x1]
    b .vm_loop

.vm_vclamp:
    // Clamp all 4 lanes to [-imm, +imm]
    and w25, w25, #3
    sxth w0, w26
    dup v1.4s, w0                   // +max
    neg w1, w0
    dup v2.4s, w1                   // -min
    add x2, x27, x25, lsl #4
    ldr q0, [x2]
    smin v0.4s, v0.4s, v1.4s
    smax v0.4s, v0.4s, v2.4s
    str q0, [x2]
    b .vm_loop

.vm_out_hex:
    and w25, w25, #7
    ldr x0, [x20, x25, lsl #3]
    bl print_u64_hex
    b .vm_loop

.vm_assert:
    ldr x0, [x20, #0]
    cbnz x0, .vm_loop
    mov x0, #2
    adrp x1, assert_err_msg@PAGE
    add x1, x1, assert_err_msg@PAGEOFF
    mov x2, #18
    mov x16, #SYS_WRITE
    svc #0x80
    mov x0, #1
    mov x16, #SYS_EXIT
    svc #0x80

.vm_gcd:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cmp x0, #0
    b.ge .vg_a_pos
    neg x0, x0
.vg_a_pos:
    cmp x1, #0
    b.ge .vg_loop
    neg x1, x1
.vg_loop:
    cbz x1, .vg_done
    sdiv x2, x0, x1
    msub x2, x2, x1, x0             // a % b
    mov x0, x1
    mov x1, x2
    b .vg_loop
.vg_done:
    str x0, [x20, #0]
    b .vm_loop

.vm_lcm:
    ldr x0, [x20, #0]
    ldr x1, [x20, #8]
    cbz x0, .vl_zero
    cbz x1, .vl_zero
    mov x3, x0
    mov x4, x1
    cmp x0, #0
    b.ge .vl_b
    neg x0, x0
.vl_b:
    cmp x1, #0
    b.ge .vl_gcd
    neg x1, x1
.vl_gcd:
    cbz x1, .vl_calc
    sdiv x2, x0, x1
    msub x2, x2, x1, x0
    mov x0, x1
    mov x1, x2
    b .vl_gcd
.vl_calc:
    sdiv x3, x3, x0
    mul x0, x3, x4
    str x0, [x20, #0]
    b .vm_loop
.vl_zero:
    str xzr, [x20, #0]
    b .vm_loop

.vm_fact:
    ldr x0, [x20, #0]
    mov x1, #1
.vf_loop:
    cmp x0, #1
    b.le .vf_done
    mul x1, x1, x0
    sub x0, x0, #1
    b .vf_loop
.vf_done:
    str x1, [x20, #0]
    b .vm_loop

.vm_fib:
    ldr x0, [x20, #0]
    mov x1, #0
    mov x2, #1
.vfib_loop:
    cmp x0, #0
    b.le .vfib_done
    add x3, x1, x2
    mov x1, x2
    mov x2, x3
    sub x0, x0, #1
    b .vfib_loop
.vfib_done:
    str x1, [x20, #0]
    b .vm_loop

.vm_sign:
    ldr x0, [x20, #0]
    mov x1, #0
    cmp x0, #0
    b.eq .vs_store
    mov x1, #1
    b.gt .vs_store
    mov x1, #-1
.vs_store:
    str x1, [x20, #0]
    b .vm_loop

.vm_clock:
    and w25, w25, #7
    mrs x0, cntvct_el0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vargmax:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    smaxv s1, v0.4s
    b .varg_find

.vm_vargmin:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    sminv s1, v0.4s

.varg_find:
    dup v1.4s, v1.s[0]
    cmeq v0.4s, v0.4s, v1.4s
    umov w2, v0.s[0]
    cbnz w2, .varg_0
    umov w2, v0.s[1]
    cbnz w2, .varg_1
    umov w2, v0.s[2]
    cbnz w2, .varg_2
    mov x1, #3
    b .varg_store
.varg_0:
    mov x1, #0
    b .varg_store
.varg_1:
    mov x1, #1
    b .varg_store
.varg_2:
    mov x1, #2
.varg_store:
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_vget:
    and w25, w25, #7
    ubfx w1, w26, #4, #2
    and w2, w26, #3
    add x0, x27, x1, lsl #4
    ldr w0, [x0, x2, lsl #2]
    sxtw x0, w0
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vdist2:
    and w25, w25, #7
    ubfx w1, w26, #4, #2
    and w2, w26, #3
    add x0, x27, x1, lsl #4
    add x3, x27, x2, lsl #4
    ldr q0, [x0]
    ldr q1, [x3]
    sub v2.4s, v0.4s, v1.4s
    mul v2.4s, v2.4s, v2.4s
    addv s2, v2.4s
    smov x0, v2.s[0]
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vdist1:
    and w25, w25, #7
    ubfx w1, w26, #4, #2
    and w2, w26, #3
    add x0, x27, x1, lsl #4
    add x3, x27, x2, lsl #4
    ldr q0, [x0]
    ldr q1, [x3]
    sub v2.4s, v0.4s, v1.4s
    abs v2.4s, v2.4s
    addv s2, v2.4s
    smov x0, v2.s[0]
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vlrelu:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    and w2, w26, #31
    neg w3, w2
    dup v1.4s, w3
    sshl v1.4s, v0.4s, v1.4s
    cmge v2.4s, v0.4s, #0
    bsl v2.16b, v0.16b, v1.16b
    str q2, [x0]
    b .vm_loop

.vm_vemin:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    smin v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vemax:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    smax v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vshr:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    and w2, w26, #31
    neg w3, w2
    dup v1.4s, w3
    sshl v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vshl:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    and w2, w26, #31
    dup v1.4s, w2
    sshl v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vabd:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    sabd v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_vnorm1:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    abs v0.4s, v0.4s
    addv s0, v0.4s
    smov x0, v0.s[0]
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vrelu6:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    movi v1.4s, #0
    movi v2.4s, #6
    smax v0.4s, v0.4s, v1.4s
    smin v0.4s, v0.4s, v2.4s
    str q0, [x0]
    b .vm_loop

.vm_vnorm2:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    mul v0.4s, v0.4s, v0.4s
    addv s0, v0.4s
    smov x0, v0.s[0]
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vsign:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    cmgt v1.4s, v0.4s, #0
    neg v1.4s, v1.4s
    cmlt v2.4s, v0.4s, #0
    add v0.4s, v1.4s, v2.4s
    str q0, [x0]
    b .vm_loop

.vm_vsq:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    mul v0.4s, v0.4s, v0.4s
    str q0, [x0]
    b .vm_loop

.vm_vand:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    and v0.16b, v0.16b, v1.16b
    str q0, [x0]
    b .vm_loop

.vm_vor:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    orr v0.16b, v0.16b, v1.16b
    str q0, [x0]
    b .vm_loop

.vm_vxor:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    eor v0.16b, v0.16b, v1.16b
    str q0, [x0]
    b .vm_loop

.vm_vpopcnt:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    cnt v0.16b, v0.16b
    uaddlv h0, v0.16b
    umov w0, v0.h[0]
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vnot:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    mvn v0.16b, v0.16b
    str q0, [x0]
    b .vm_loop

.vm_vhardsig:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    movi v1.4s, #3
    add v0.4s, v0.4s, v1.4s
    movi v1.4s, #0
    movi v2.4s, #6
    smax v0.4s, v0.4s, v1.4s
    smin v0.4s, v0.4s, v2.4s
    str q0, [x0]
    b .vm_loop

.vm_vmean:
    and w25, w25, #7
    and w26, w26, #3
    add x0, x27, x26, lsl #4
    ldr q0, [x0]
    addv s0, v0.4s
    smov x0, v0.s[0]
    asr x0, x0, #2
    str x0, [x20, x25, lsl #3]
    b .vm_loop

.vm_vavg:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    shadd v0.4s, v0.4s, v1.4s
    str q0, [x0]
    b .vm_loop

.vm_fopen:
    and w25, w25, #7
    adrp x0, cli_data_path@PAGE
    add x0, x0, cli_data_path@PAGEOFF
    ldr x0, [x0]
    cbz x0, .vm_fopen_fail
    mov x1, #O_RDONLY
    mov x2, #0
    mov x16, #SYS_OPEN
    svc #0x80
    b.cs .vm_fopen_fail
    adrp x1, data_fd@PAGE
    add x1, x1, data_fd@PAGEOFF
    str x0, [x1]
    adrp x1, data_pos@PAGE
    add x1, x1, data_pos@PAGEOFF
    str xzr, [x1]
    adrp x1, data_len@PAGE
    add x1, x1, data_len@PAGEOFF
    str xzr, [x1]
    mov x0, #1
    str x0, [x20, x25, lsl #3]
    b .vm_loop
.vm_fopen_fail:
    str xzr, [x20, x25, lsl #3]
    b .vm_loop

.vm_fclose:
    adrp x1, data_fd@PAGE
    add x1, x1, data_fd@PAGEOFF
    ldr x0, [x1]
    cmp x0, #0
    b.le .vm_loop
    str xzr, [x1]
    mov x16, #SYS_CLOSE
    svc #0x80
    b .vm_loop

.vm_fread_vec:
    and w25, w25, #7                // dst rX
    and w26, w26, #3                // vreg vY
.fread_next_line:
    bl stream_read_line
    cbz x0, .fread_eof

    // Skip leading spaces/tabs; skip empty, comment (#), or non-numeric header lines
    adrp x9, line_buf@PAGE
    add x9, x9, line_buf@PAGEOFF
.fread_skip_ws:
    ldrb w10, [x9]
    cmp w10, #' '
    b.eq .fread_ws_adv
    cmp w10, #'\t'
    b.eq .fread_ws_adv
    cmp w10, #'\r'
    b.eq .fread_ws_adv
    b .fread_chk_num
.fread_ws_adv:
    add x9, x9, #1
    b .fread_skip_ws
.fread_chk_num:
    cbz w10, .fread_next_line
    cmp w10, #'-'
    b.eq .fread_parse_lanes
    cmp w10, #'0'
    b.lt .fread_next_line
    cmp w10, #'9'
    b.gt .fread_next_line

.fread_parse_lanes:
    add x11, x27, x26, lsl #4       // &vm_vregs[vY]
    str xzr, [x11]
    str xzr, [x11, #8]
    mov x12, #0                     // lane index 0..3
.fread_lane_loop:
    cmp x12, #4
    b.ge .fread_row_ok
.fread_skip_sep:
    ldrb w10, [x9]
    cbz w10, .fread_row_ok
    cmp w10, #' '
    b.eq .fread_sep_adv
    cmp w10, #','
    b.eq .fread_sep_adv
    cmp w10, #';'
    b.eq .fread_sep_adv
    cmp w10, #'\t'
    b.eq .fread_sep_adv
    cmp w10, #'\r'
    b.eq .fread_sep_adv
    b .fread_parse_one
.fread_sep_adv:
    add x9, x9, #1
    b .fread_skip_sep

.fread_parse_one:
    mov x13, #1                     // sign
    cmp w10, #'-'
    b.ne .fread_digits
    mov x13, #-1
    add x9, x9, #1
.fread_digits:
    mov x14, #0                     // acc
.fread_dloop:
    ldrb w10, [x9]
    cmp w10, #'0'
    b.lt .fread_ddone
    cmp w10, #'9'
    b.gt .fread_ddone
    sub w10, w10, #'0'
    mov x15, #10
    mul x14, x14, x15
    add x14, x14, x10
    add x9, x9, #1
    b .fread_dloop
.fread_ddone:
    mul x14, x14, x13
    str w14, [x11, x12, lsl #2]
    add x12, x12, #1
    b .fread_lane_loop

.fread_row_ok:
    mov x0, #1
    str x0, [x20, x25, lsl #3]
    b .vm_loop
.fread_eof:
    str xzr, [x20, x25, lsl #3]
    b .vm_loop

// stream_read_line() -> x0 = 1 if line read (into line_buf), 0 if EOF
stream_read_line:
    adrp x9, line_buf@PAGE
    add x9, x9, line_buf@PAGEOFF
    mov x10, #0                     // line len
    adrp x11, data_buf@PAGE
    add x11, x11, data_buf@PAGEOFF
    adrp x12, data_pos@PAGE
    add x12, x12, data_pos@PAGEOFF
    adrp x13, data_len@PAGE
    add x13, x13, data_len@PAGEOFF
    ldr x14, [x12]                  // pos
    ldr x15, [x13]                  // len
.srl_loop:
    cmp x14, x15
    b.lt .srl_have_byte
    // Refill 64KB buffer
    adrp x0, data_fd@PAGE
    add x0, x0, data_fd@PAGEOFF
    ldr x0, [x0]
    cmp x0, #0
    b.le .srl_eof
    mov x1, x11
    mov x2, #65536
    mov x16, #SYS_READ
    svc #0x80
    b.cs .srl_eof
    cbz x0, .srl_eof
    mov x14, #0
    mov x15, x0
    str x15, [x13]
.srl_have_byte:
    ldrb w0, [x11, x14]
    add x14, x14, #1
    cmp w0, #'\n'
    b.eq .srl_eol
    cmp x10, #1022
    b.ge .srl_loop
    strb w0, [x9, x10]
    add x10, x10, #1
    b .srl_loop
.srl_eol:
    str x14, [x12]
    strb wzr, [x9, x10]
    mov x0, #1
    ret
.srl_eof:
    str x14, [x12]
    strb wzr, [x9, x10]
    cmp x10, #0
    cset x0, gt
    ret

.vm_vmov:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x1]
    str q0, [x0]
    b .vm_loop

.vm_vmla:
    and w25, w25, #3
    ubfx w1, w26, #4, #2
    and w2, w26, #3
    add x0, x27, x25, lsl #4
    add x3, x27, x1, lsl #4
    add x4, x27, x2, lsl #4
    ldr q0, [x0]
    ldr q1, [x3]
    ldr q2, [x4]
    mla v0.4s, v1.4s, v2.4s
    str q0, [x0]
    b .vm_loop

.vm_vmls:
    and w25, w25, #3
    ubfx w1, w26, #4, #2
    and w2, w26, #3
    add x0, x27, x25, lsl #4
    add x3, x27, x1, lsl #4
    add x4, x27, x2, lsl #4
    ldr q0, [x0]
    ldr q1, [x3]
    ldr q2, [x4]
    mls v0.4s, v1.4s, v2.4s
    str q0, [x0]
    b .vm_loop

.vm_vhardswish:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    movi v1.4s, #3
    add v3.4s, v0.4s, v1.4s
    movi v1.4s, #0
    movi v2.4s, #6
    smax v3.4s, v3.4s, v1.4s
    smin v3.4s, v3.4s, v2.4s
    mul v0.4s, v0.4s, v3.4s
    str q0, [x0]
    b .vm_loop

.vm_done:
    ldp x29, x30, [sp], #16
    ret

write_char_vm:
    sub sp, sp, #16
    strb w0, [sp]
    mov x0, #1
    mov x1, sp
    mov x2, #1
    mov x16, #SYS_WRITE
    svc #0x80
    add sp, sp, #16
    ret

.section __DATA,__data
assert_err_msg: .ascii "Assertion failed!\n"
