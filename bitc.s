// bitc.s - BitLang v2 (AI/SIMD Edition) Compiler & Binary VM in ARM64 Assembly
// Compiles .bit source files into 32-bit binary instructions (.bin), prints the binary opcodes,
// and executes them using ARM64 NEON SIMD hardware acceleration.
//
// Usage: ./bitc <program.bit>
//
// Scalar Registers: r0..r7 (64-bit signed)
// Vector Registers: v0..v3 (4x 32-bit signed lanes = 128-bit NEON)
//
// Scalar & Control Opcodes:
//   0x01 SET_IMM  r, imm       r = imm (signed 16-bit)
//   0x02 MOV_REG  r1, r2       r1 = r2
//   0x03 ADD_REG  r1, r2       r1 += r2
//   0x04 ADD_IMM  r, imm       r += imm
//   0x05 SUB_REG  r1, r2       r1 -= r2
//   0x06 SUB_IMM  r, imm       r -= imm
//   0x07 MUL_REG  r1, r2       r1 *= r2
//   0x08 JMP      addr         pc = addr
//   0x09 JNZ      r, addr      if r != 0: pc = addr
//   0x0A OUT_DEC  r            print r in signed decimal
//   0x0B OUT_BIN  r            print r in 32-bit binary
//   0xFF HLT                   halt
//
// AI / NEON SIMD / Binary NN Opcodes:
//   0x10 VFILL    v, imm       broadcast imm to all 4 lanes of v
//   0x11 VSET     v, lane, imm set v[lane] = imm (encoded: dst=(v<<2)|lane)
//   0x12 VADD     v1, v2       v1 = v1 + v2 (NEON add.4s)
//   0x13 VMUL     v1, v2       v1 = v1 * v2 (NEON mul.4s)
//   0x14 VRELU    v            v = max(v, 0) (NEON smax.4s)
//   0x15 VDOT     r, v1, v2    r = dot(v1, v2) (NEON mul.4s + addv)
//   0x16 VOUT     v            print [v[0], v[1], v[2], v[3]]
//   0x17 XOR_REG  r1, r2       r1 ^= r2 (Binary NN XNOR/XOR)
//   0x18 POPCNT   r1, r2       r1 = popcount(r2) (NEON cnt.8b + addv)

.global _main
.align 2

.equ SYS_EXIT,  1
.equ SYS_READ,  3
.equ SYS_WRITE, 4
.equ SYS_OPEN,  5
.equ SYS_CLOSE, 6

.equ O_RDONLY,  0x0000
.equ O_WRONLY_CREAT_TRUNC, 0x0601

.equ OP_SET_IMM, 0x01
.equ OP_MOV_REG, 0x02
.equ OP_ADD_REG, 0x03
.equ OP_ADD_IMM, 0x04
.equ OP_SUB_REG, 0x05
.equ OP_SUB_IMM, 0x06
.equ OP_MUL_REG, 0x07
.equ OP_JMP,     0x08
.equ OP_JNZ,     0x09
.equ OP_OUT_DEC, 0x0A
.equ OP_OUT_BIN, 0x0B

.equ OP_VFILL,   0x10
.equ OP_VSET,    0x11
.equ OP_VADD,    0x12
.equ OP_VMUL,    0x13
.equ OP_VRELU,   0x14
.equ OP_VDOT,    0x15
.equ OP_VOUT,    0x16
.equ OP_XOR_REG, 0x17
.equ OP_POPCNT,  0x18

.equ OP_HLT,     0xFF

.equ MAX_INSNS,  256
.equ MAX_LABELS, 64

_main:
    cmp x0, #2
    b.lt usage_error

    ldr x19, [x1, #8]

    mov x0, x19
    mov x1, #O_RDONLY
    mov x2, #0
    mov x16, #SYS_OPEN
    svc #0x80
    b.cs file_error
    mov x20, x0

    mov x0, x20
    adrp x1, src_buf@PAGE
    add x1, x1, src_buf@PAGEOFF
    mov x2, #8191
    mov x16, #SYS_READ
    svc #0x80
    b.cs file_error
    adrp x1, src_buf@PAGE
    add x1, x1, src_buf@PAGEOFF
    strb wzr, [x1, x0]

    mov x0, x20
    mov x16, #SYS_CLOSE
    svc #0x80

    bl pass1_labels
    bl pass2_compile
    bl write_binary_file
    bl print_disassembly
    bl execute_binary

    mov x0, #0
    mov x16, #SYS_EXIT
    svc #0x80

usage_error:
    mov x0, #1
    adrp x1, usage_msg@PAGE
    add x1, x1, usage_msg@PAGEOFF
    adrp x2, usage_msg_len@PAGE
    add x2, x2, usage_msg_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80
    mov x0, #1
    mov x16, #SYS_EXIT
    svc #0x80

file_error:
    mov x0, #1
    adrp x1, err_msg@PAGE
    add x1, x1, err_msg@PAGEOFF
    adrp x2, err_msg_len@PAGE
    add x2, x2, err_msg_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80
    mov x0, #1
    mov x16, #SYS_EXIT
    svc #0x80

// =============================================================================
// Pass 1: Collect Labels
// =============================================================================
pass1_labels:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    adrp x19, src_buf@PAGE
    add x19, x19, src_buf@PAGEOFF
    mov x20, #0
    mov x21, #0

.p1_line:
    mov x0, x19
    bl skip_spaces
    mov x19, x0
    ldrb w0, [x19]
    cbz w0, .p1_done
    cmp w0, #'\n'
    b.eq .p1_next_line
    cmp w0, #'#'
    b.eq .p1_skip_to_nl
    cmp w0, #'/'
    b.eq .p1_skip_to_nl

    mov x0, x19
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    bl read_token
    mov x19, x0

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    bl str_len
    cbz x0, .p1_skip_to_nl
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    sub x2, x0, #1
    ldrb w3, [x1, x2]
    cmp w3, #':'
    b.ne .p1_is_insn

    strb wzr, [x1, x2]
    cmp x21, #MAX_LABELS
    b.ge .p1_skip_to_nl

    mov x4, #32
    mul x4, x21, x4
    adrp x5, labels_tbl@PAGE
    add x5, x5, labels_tbl@PAGEOFF
    add x5, x5, x4

    mov x0, x5
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    bl str_copy
    str x20, [x5, #24]
    add x21, x21, #1
    b .p1_skip_to_nl

.p1_is_insn:
    add x20, x20, #1

.p1_skip_to_nl:
    ldrb w0, [x19]
    cbz w0, .p1_done
    add x19, x19, #1
    cmp w0, #'\n'
    b.ne .p1_skip_to_nl
    b .p1_line

.p1_next_line:
    add x19, x19, #1
    b .p1_line

.p1_done:
    adrp x0, label_count@PAGE
    add x0, x0, label_count@PAGEOFF
    str x21, [x0]
    ldp x29, x30, [sp], #16
    ret

// =============================================================================
// Pass 2: Compile to 32-bit Binary Instructions
// =============================================================================
pass2_compile:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    adrp x19, src_buf@PAGE
    add x19, x19, src_buf@PAGEOFF
    mov x20, #0

.p2_line:
    mov x0, x19
    bl skip_spaces
    mov x19, x0
    ldrb w0, [x19]
    cbz w0, .p2_done
    cmp w0, #'\n'
    b.eq .p2_next_nl
    cmp w0, #'#'
    b.eq .p2_skip_nl
    cmp w0, #'/'
    b.eq .p2_skip_nl

    mov x0, x19
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    bl read_token
    mov x19, x0

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    bl str_len
    cbz x0, .p2_skip_nl
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    sub x2, x0, #1
    ldrb w3, [x1, x2]
    cmp w3, #':'
    b.eq .p2_skip_nl

    // Read tok2, tok3, tok4
    mov x0, x19
    bl skip_spaces
    adrp x1, tok2@PAGE
    add x1, x1, tok2@PAGEOFF
    bl read_token
    bl skip_spaces
    adrp x1, tok3@PAGE
    add x1, x1, tok3@PAGEOFF
    bl read_token
    bl skip_spaces
    adrp x1, tok4@PAGE
    add x1, x1, tok4@PAGEOFF
    bl read_token
    mov x19, x0

    // Match keywords
    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF

    adrp x1, kw_set@PAGE
    add x1, x1, kw_set@PAGEOFF
    bl str_eq
    cbnz x0, .emit_set

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_mov@PAGE
    add x1, x1, kw_mov@PAGEOFF
    bl str_eq
    cbnz x0, .emit_mov

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_add@PAGE
    add x1, x1, kw_add@PAGEOFF
    bl str_eq
    cbnz x0, .emit_add

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_sub@PAGE
    add x1, x1, kw_sub@PAGEOFF
    bl str_eq
    cbnz x0, .emit_sub

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_mul@PAGE
    add x1, x1, kw_mul@PAGEOFF
    bl str_eq
    cbnz x0, .emit_mul

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_jmp@PAGE
    add x1, x1, kw_jmp@PAGEOFF
    bl str_eq
    cbnz x0, .emit_jmp

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_jnz@PAGE
    add x1, x1, kw_jnz@PAGEOFF
    bl str_eq
    cbnz x0, .emit_jnz

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_out@PAGE
    add x1, x1, kw_out@PAGEOFF
    bl str_eq
    cbnz x0, .emit_out

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_bin@PAGE
    add x1, x1, kw_bin@PAGEOFF
    bl str_eq
    cbnz x0, .emit_bin

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vfill@PAGE
    add x1, x1, kw_vfill@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vfill

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vset@PAGE
    add x1, x1, kw_vset@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vset

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vadd@PAGE
    add x1, x1, kw_vadd@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vadd

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vmul@PAGE
    add x1, x1, kw_vmul@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vmul

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vrelu@PAGE
    add x1, x1, kw_vrelu@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vrelu

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vdot@PAGE
    add x1, x1, kw_vdot@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vdot

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vout@PAGE
    add x1, x1, kw_vout@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vout

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_xor@PAGE
    add x1, x1, kw_xor@PAGEOFF
    bl str_eq
    cbnz x0, .emit_xor

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_popcnt@PAGE
    add x1, x1, kw_popcnt@PAGEOFF
    bl str_eq
    cbnz x0, .emit_popcnt

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_hlt@PAGE
    add x1, x1, kw_hlt@PAGEOFF
    bl str_eq
    cbnz x0, .emit_hlt

    b .p2_skip_nl

.emit_set:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_int
    mov x2, x0
    mov x0, #OP_SET_IMM
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_mov:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_reg
    mov x2, x0
    mov x0, #OP_MOV_REG
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_add:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    ldrb w1, [x0]
    cmp w1, #'r'
    b.eq .emit_add_reg
    bl parse_int
    mov x2, x0
    mov x0, #OP_ADD_IMM
    mov x1, x21
    bl emit_word
    b .p2_skip_nl
.emit_add_reg:
    bl parse_reg
    mov x2, x0
    mov x0, #OP_ADD_REG
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_sub:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    ldrb w1, [x0]
    cmp w1, #'r'
    b.eq .emit_sub_reg
    bl parse_int
    mov x2, x0
    mov x0, #OP_SUB_IMM
    mov x1, x21
    bl emit_word
    b .p2_skip_nl
.emit_sub_reg:
    bl parse_reg
    mov x2, x0
    mov x0, #OP_SUB_REG
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_mul:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_reg
    mov x2, x0
    mov x0, #OP_MUL_REG
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_jmp:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl find_label
    mov x2, x0
    mov x0, #OP_JMP
    mov x1, #0
    bl emit_word
    b .p2_skip_nl

.emit_jnz:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl find_label
    mov x2, x0
    mov x0, #OP_JNZ
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_out:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x1, x0
    mov x0, #OP_OUT_DEC
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_bin:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x1, x0
    mov x0, #OP_OUT_BIN
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_vfill:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_int
    mov x2, x0
    mov x0, #OP_VFILL
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vset:
    // vset vX lane imm -> dst = (vX << 2) | lane, imm16 = imm
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_int
    and x0, x0, #3
    lsl x21, x21, #2
    orr x21, x21, x0
    adrp x0, tok4@PAGE
    add x0, x0, tok4@PAGEOFF
    bl parse_int
    mov x2, x0
    mov x0, #OP_VSET
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vadd:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_vreg
    mov x2, x0
    mov x0, #OP_VADD
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vmul:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_vreg
    mov x2, x0
    mov x0, #OP_VMUL
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vrelu:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x1, x0
    mov x0, #OP_VRELU
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_vdot:
    // vdot rDst v1 v2 -> dst = rDst, imm16 = (v1 << 4) | v2
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_vreg
    mov x22, x0
    adrp x0, tok4@PAGE
    add x0, x0, tok4@PAGEOFF
    bl parse_vreg
    lsl x22, x22, #4
    orr x2, x22, x0
    mov x0, #OP_VDOT
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vout:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x1, x0
    mov x0, #OP_VOUT
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_xor:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_reg
    mov x2, x0
    mov x0, #OP_XOR_REG
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_popcnt:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_reg
    mov x2, x0
    mov x0, #OP_POPCNT
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_hlt:
    mov x0, #OP_HLT
    mov x1, #0
    mov x2, #0
    bl emit_word

.p2_skip_nl:
    ldrb w0, [x19]
    cbz w0, .p2_done
    add x19, x19, #1
    cmp w0, #'\n'
    b.ne .p2_skip_nl
    b .p2_line

.p2_next_nl:
    add x19, x19, #1
    b .p2_line

.p2_done:
    adrp x0, insn_count@PAGE
    add x0, x0, insn_count@PAGEOFF
    str x20, [x0]
    ldp x29, x30, [sp], #16
    ret

emit_word:
    cmp x20, #MAX_INSNS
    b.ge .ew_ret
    and x0, x0, #0xff
    and x1, x1, #0xff
    mov x3, #0xffff
    and x2, x2, x3
    lsl x0, x0, #24
    lsl x1, x1, #16
    orr x0, x0, x1
    orr w0, w0, w2
    adrp x3, code_buf@PAGE
    add x3, x3, code_buf@PAGEOFF
    str w0, [x3, x20, lsl #2]
    add x20, x20, #1
.ew_ret:
    ret

write_binary_file:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    adrp x0, out_filename@PAGE
    add x0, x0, out_filename@PAGEOFF
    mov x1, #O_WRONLY_CREAT_TRUNC
    mov x2, #0644
    mov x16, #SYS_OPEN
    svc #0x80
    b.cs .wbf_done
    mov x21, x0
    adrp x2, insn_count@PAGE
    add x2, x2, insn_count@PAGEOFF
    ldr x2, [x2]
    lsl x2, x2, #2
    adrp x1, code_buf@PAGE
    add x1, x1, code_buf@PAGEOFF
    mov x0, x21
    mov x16, #SYS_WRITE
    svc #0x80
    mov x0, x21
    mov x16, #SYS_CLOSE
    svc #0x80
.wbf_done:
    ldp x29, x30, [sp], #16
    ret

print_disassembly:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #1
    adrp x1, bin_hdr@PAGE
    add x1, x1, bin_hdr@PAGEOFF
    adrp x2, bin_hdr_len@PAGE
    add x2, x2, bin_hdr_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80

    adrp x21, insn_count@PAGE
    add x21, x21, insn_count@PAGEOFF
    ldr x21, [x21]
    mov x22, #0
.pd_loop:
    cmp x22, x21
    b.ge .pd_done
    adrp x23, code_buf@PAGE
    add x23, x23, code_buf@PAGEOFF
    ldr w0, [x23, x22, lsl #2]
    bl print_u32_bin
    add x22, x22, #1
    b .pd_loop
.pd_done:
    mov x0, #1
    adrp x1, run_hdr@PAGE
    add x1, x1, run_hdr@PAGEOFF
    adrp x2, run_hdr_len@PAGE
    add x2, x2, run_hdr_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80
    ldp x29, x30, [sp], #16
    ret

// =============================================================================
// Execute Compiled Binary with ARM64 NEON SIMD Acceleration
// =============================================================================
execute_binary:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    adrp x19, code_buf@PAGE
    add x19, x19, code_buf@PAGEOFF
    adrp x20, vm_regs@PAGE
    add x20, x20, vm_regs@PAGEOFF
    adrp x27, vm_vregs@PAGE
    add x27, x27, vm_vregs@PAGEOFF  // x27 = v0..v3 (4 * 16 bytes)
    adrp x21, insn_count@PAGE
    add x21, x21, insn_count@PAGEOFF
    ldr x21, [x21]
    mov x22, #0

.vm_loop:
    cmp x22, x21
    b.ge .vm_done

    ldr w23, [x19, x22, lsl #2]
    add x22, x22, #1

    lsr w24, w23, #24               // opcode
    ubfx w25, w23, #16, #8          // dst
    and w26, w23, #0xffff           // imm16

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

// --- AI / NEON SIMD Implementations ---
.vm_vfill:
    and w25, w25, #3
    sxth w0, w26
    dup v0.4s, w0
    add x1, x27, x25, lsl #4
    str q0, [x1]
    b .vm_loop

.vm_vset:
    lsr w0, w25, #2
    and w0, w0, #3                  // vreg
    and w1, w25, #3                 // lane
    sxth w2, w26                    // signed value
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
    add v0.4s, v0.4s, v1.4s         // Hardware NEON 4-lane add
    str q0, [x0]
    b .vm_loop

.vm_vmul:
    and w25, w25, #3
    and w26, w26, #3
    add x0, x27, x25, lsl #4
    add x1, x27, x26, lsl #4
    ldr q0, [x0]
    ldr q1, [x1]
    mul v0.4s, v0.4s, v1.4s         // Hardware NEON 4-lane mul
    str q0, [x0]
    b .vm_loop

.vm_vrelu:
    and w25, w25, #3
    add x0, x27, x25, lsl #4
    ldr q0, [x0]
    movi v1.4s, #0
    smax v0.4s, v0.4s, v1.4s        // Hardware NEON ReLU: max(x, 0)
    str q0, [x0]
    b .vm_loop

.vm_vdot:
    // dst = rDst, w26 = (v1 << 4) | v2
    and w25, w25, #7
    lsr w0, w26, #4
    and w0, w0, #3
    and w1, w26, #3
    add x2, x27, x0, lsl #4
    add x3, x27, x1, lsl #4
    ldr q0, [x2]
    ldr q1, [x3]
    mul v0.4s, v0.4s, v1.4s         // 4-lane parallel multiply
    addv s0, v0.4s                  // Horizontal sum across all 4 lanes
    smov x4, v0.s[0]                // Sign-extend 32-bit sum to 64-bit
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
    cnt v0.8b, v0.8b                // Hardware NEON bit population count
    addv b0, v0.8b
    umov w1, v0.b[0]
    uxtw x1, w1
    str x1, [x20, x25, lsl #3]
    b .vm_loop

.vm_done:
    ldp x29, x30, [sp], #16
    ret

// =============================================================================
// String, Parsing & Print Helpers
// =============================================================================
skip_spaces:
    ldrb w1, [x0]
    cmp w1, #' '
    b.eq .ss_inc
    cmp w1, #'\t'
    b.eq .ss_inc
    cmp w1, #'\r'
    b.eq .ss_inc
    ret
.ss_inc:
    add x0, x0, #1
    b skip_spaces

read_token:
    ldrb w2, [x0]
    cbz w2, .rt_done
    cmp w2, #' '
    b.eq .rt_done
    cmp w2, #'\t'
    b.eq .rt_done
    cmp w2, #'\r'
    b.eq .rt_done
    cmp w2, #'\n'
    b.eq .rt_done
    strb w2, [x1], #1
    add x0, x0, #1
    b read_token
.rt_done:
    strb wzr, [x1]
    ret

str_len:
    mov x1, x0
.sl_loop:
    ldrb w2, [x1]
    cbz w2, .sl_done
    add x1, x1, #1
    b .sl_loop
.sl_done:
    sub x0, x1, x0
    ret

str_copy:
    ldrb w2, [x1], #1
    strb w2, [x0], #1
    cbnz w2, str_copy
    ret

str_eq:
    ldrb w2, [x0], #1
    ldrb w3, [x1], #1
    cmp w2, w3
    b.ne .se_no
    cbnz w2, str_eq
    mov x0, #1
    ret
.se_no:
    mov x0, #0
    ret

parse_reg:
    ldrb w1, [x0, #1]
    sub w1, w1, #'0'
    and x0, x1, #7
    ret

parse_vreg:
    ldrb w1, [x0, #1]
    sub w1, w1, #'0'
    and x0, x1, #3
    ret

// parse_int(x0 = str) -> x0 = signed integer
parse_int:
    mov x1, #0
    mov x2, #10
    mov x4, #0                      // neg flag
    ldrb w3, [x0]
    cmp w3, #'-'
    b.ne .pi_loop
    mov x4, #1
    add x0, x0, #1
.pi_loop:
    ldrb w3, [x0], #1
    cmp w3, #'0'
    b.lt .pi_done
    cmp w3, #'9'
    b.gt .pi_done
    sub w3, w3, #'0'
    mul x1, x1, x2
    uxtw x3, w3
    add x1, x1, x3
    b .pi_loop
.pi_done:
    cbz x4, .pi_ret
    neg x1, x1
.pi_ret:
    mov x0, x1
    ret

find_label:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x23, x0
    adrp x24, label_count@PAGE
    add x24, x24, label_count@PAGEOFF
    ldr x24, [x24]
    mov x25, #0
.fl_loop:
    cmp x25, x24
    b.ge .fl_not_found
    mov x4, #32
    mul x4, x25, x4
    adrp x5, labels_tbl@PAGE
    add x5, x5, labels_tbl@PAGEOFF
    add x26, x5, x4
    mov x0, x23
    mov x1, x26
    bl str_eq
    cbnz x0, .fl_found
    add x25, x25, #1
    b .fl_loop
.fl_found:
    ldr x0, [x26, #24]
    ldp x29, x30, [sp], #16
    ret
.fl_not_found:
    mov x0, #0
    ldp x29, x30, [sp], #16
    ret

print_u32_bin:
    sub sp, sp, #48
    mov x1, sp
    mov w2, #31
.pub_loop:
    lsr w3, w0, w2
    and w3, w3, #1
    add w3, w3, #'0'
    strb w3, [x1], #1
    subs w2, w2, #1
    b.ge .pub_loop
    mov w3, #'\n'
    strb w3, [x1]
    mov x0, #1
    mov x1, sp
    mov x2, #33
    mov x16, #SYS_WRITE
    svc #0x80
    add sp, sp, #48
    ret

print_s64_dec:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    bl write_s64_no_nl
    mov w0, #'\n'
    bl write_char
    ldp x29, x30, [sp], #16
    ret

write_s64_no_nl:
    sub sp, sp, #48
    mov x2, #10
    mov x5, #0
    cmp x0, #0
    b.ge .ws_pos
    // print '-'
    str x0, [sp, #40]
    mov w0, #'-'
    stp x29, x30, [sp, #-16]!
    bl write_char
    ldp x29, x30, [sp], #16
    ldr x0, [sp, #40]
    neg x0, x0
.ws_pos:
    mov x2, #10
    cbnz x0, .ws_div
    mov w4, #'0'
    strb w4, [sp]
    mov x0, #1
    mov x1, sp
    mov x2, #1
    mov x16, #SYS_WRITE
    svc #0x80
    add sp, sp, #48
    ret
.ws_div:
    udiv x3, x0, x2
    msub x4, x3, x2, x0
    add w4, w4, #'0'
    strb w4, [sp, x5]
    add x5, x5, #1
    mov x0, x3
    cbnz x0, .ws_div
    add x8, sp, #20
    mov x6, #0
    mov x7, x5
.ws_rev:
    sub x7, x7, #1
    ldrb w4, [sp, x7]
    strb w4, [x8, x6]
    add x6, x6, #1
    cmp x6, x5
    b.lt .ws_rev
    mov x0, #1
    mov x1, x8
    mov x2, x5
    mov x16, #SYS_WRITE
    svc #0x80
    add sp, sp, #48
    ret

write_char:
    sub sp, sp, #16
    strb w0, [sp]
    mov x0, #1
    mov x1, sp
    mov x2, #1
    mov x16, #SYS_WRITE
    svc #0x80
    add sp, sp, #16
    ret

// print_vec4(x0 = ptr to 4x int32)
print_vec4:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x0, [sp, #16]

    mov w0, #'['
    bl write_char

    ldr x1, [sp, #16]
    ldrsw x0, [x1, #0]
    bl write_s64_no_nl
    mov w0, #','
    bl write_char
    mov w0, #' '
    bl write_char

    ldr x1, [sp, #16]
    ldrsw x0, [x1, #4]
    bl write_s64_no_nl
    mov w0, #','
    bl write_char
    mov w0, #' '
    bl write_char

    ldr x1, [sp, #16]
    ldrsw x0, [x1, #8]
    bl write_s64_no_nl
    mov w0, #','
    bl write_char
    mov w0, #' '
    bl write_char

    ldr x1, [sp, #16]
    ldrsw x0, [x1, #12]
    bl write_s64_no_nl
    mov w0, #']'
    bl write_char
    mov w0, #'\n'
    bl write_char

    ldp x29, x30, [sp], #32
    ret

// =============================================================================
// Data Section
// =============================================================================
.section __DATA,__data
out_filename: .asciz "out.bin"

kw_set:    .asciz "set"
kw_mov:    .asciz "mov"
kw_add:    .asciz "add"
kw_sub:    .asciz "sub"
kw_mul:    .asciz "mul"
kw_jmp:    .asciz "jmp"
kw_jnz:    .asciz "jnz"
kw_out:    .asciz "out"
kw_bin:    .asciz "bin"
kw_vfill:  .asciz "vfill"
kw_vset:   .asciz "vset"
kw_vadd:   .asciz "vadd"
kw_vmul:   .asciz "vmul"
kw_vrelu:  .asciz "vrelu"
kw_vdot:   .asciz "vdot"
kw_vout:   .asciz "vout"
kw_xor:    .asciz "xor"
kw_popcnt: .asciz "popcnt"
kw_hlt:    .asciz "hlt"

.align 3
usage_msg_len: .quad (usage_msg_end - usage_msg)
usage_msg: .ascii "Usage: ./bitc <program.bit>\n"
usage_msg_end:

.align 3
err_msg_len: .quad (err_msg_end - err_msg)
err_msg: .ascii "Error reading file\n"
err_msg_end:

.align 3
bin_hdr_len: .quad (bin_hdr_end - bin_hdr)
bin_hdr: .ascii "=== Compiled 32-bit Binary (saved to out.bin) ===\n"
bin_hdr_end:

.align 3
run_hdr_len: .quad (run_hdr_end - run_hdr)
run_hdr: .ascii "=== Executing Binary (NEON SIMD Enabled) ===\n"
run_hdr_end:

.section __DATA,__bss
.align 4
vm_vregs:    .space 64              // v0..v3 (4 * 16 bytes)
.align 3
label_count: .space 8
insn_count:  .space 8
vm_regs:     .space 64              // r0..r7
labels_tbl:  .space (MAX_LABELS * 32)
code_buf:    .space (MAX_INSNS * 4)
src_buf:     .space 8192
tok1:        .space 64
tok2:        .space 64
tok3:        .space 64
tok4:        .space 64
