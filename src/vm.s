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
