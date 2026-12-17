// compiler.s - Two-pass BitLang assembler & binary emitter

.include "src/defs.inc"

.global pass1_labels
.global pass2_compile
.global write_binary_file
.global print_disassembly

.align 2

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

    // Try high-level BitLang syntax first (let, fn, if, while, vec, relu, print, etc.)
    mov x0, x19
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    bl try_compile_hl
    cbnz x0, .p2_skip_nl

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
    adrp x1, kw_push@PAGE
    add x1, x1, kw_push@PAGEOFF
    bl str_eq
    cbnz x0, .emit_push

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_pop@PAGE
    add x1, x1, kw_pop@PAGEOFF
    bl str_eq
    cbnz x0, .emit_pop

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_call@PAGE
    add x1, x1, kw_call@PAGEOFF
    bl str_eq
    cbnz x0, .emit_call

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_ret@PAGE
    add x1, x1, kw_ret@PAGEOFF
    bl str_eq
    cbnz x0, .emit_ret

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
    adrp x1, kw_vmax@PAGE
    add x1, x1, kw_vmax@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vmax

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vsum@PAGE
    add x1, x1, kw_vsum@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vsum

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vargmax@PAGE
    add x1, x1, kw_vargmax@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vargmax

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vargmin@PAGE
    add x1, x1, kw_vargmin@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vargmin

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vget@PAGE
    add x1, x1, kw_vget@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vget

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vdist2@PAGE
    add x1, x1, kw_vdist2@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vdist2

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vdist1@PAGE
    add x1, x1, kw_vdist1@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vdist1

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vlrelu@PAGE
    add x1, x1, kw_vlrelu@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vlrelu

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vemin@PAGE
    add x1, x1, kw_vemin@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vemin

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vemax@PAGE
    add x1, x1, kw_vemax@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vemax

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vshr@PAGE
    add x1, x1, kw_vshr@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vshr

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vshl@PAGE
    add x1, x1, kw_vshl@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vshl

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vabd@PAGE
    add x1, x1, kw_vabd@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vabd

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vnorm1@PAGE
    add x1, x1, kw_vnorm1@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vnorm1

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vrelu6@PAGE
    add x1, x1, kw_vrelu6@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vrelu6

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vnorm2@PAGE
    add x1, x1, kw_vnorm2@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vnorm2

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vsign@PAGE
    add x1, x1, kw_vsign@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vsign

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vsq@PAGE
    add x1, x1, kw_vsq@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vsq

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vand@PAGE
    add x1, x1, kw_vand@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vand

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vor@PAGE
    add x1, x1, kw_vor@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vor

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vxor@PAGE
    add x1, x1, kw_vxor@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vxor

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vpopcnt@PAGE
    add x1, x1, kw_vpopcnt@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vpopcnt

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vnot@PAGE
    add x1, x1, kw_vnot@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vnot

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vhardsig@PAGE
    add x1, x1, kw_vhardsig@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vhardsig

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vmean@PAGE
    add x1, x1, kw_vmean@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vmean

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vavg@PAGE
    add x1, x1, kw_vavg@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vavg

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_fopen@PAGE
    add x1, x1, kw_fopen@PAGEOFF
    bl str_eq
    cbnz x0, .emit_fopen

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_fread_vec@PAGE
    add x1, x1, kw_fread_vec@PAGEOFF
    bl str_eq
    cbnz x0, .emit_fread_vec

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_fclose@PAGE
    add x1, x1, kw_fclose@PAGEOFF
    bl str_eq
    cbnz x0, .emit_fclose

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vmov@PAGE
    add x1, x1, kw_vmov@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vmov

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vmla@PAGE
    add x1, x1, kw_vmla@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vmla

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vmls@PAGE
    add x1, x1, kw_vmls@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vmls

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_vhardswish@PAGE
    add x1, x1, kw_vhardswish@PAGEOFF
    bl str_eq
    cbnz x0, .emit_vhardswish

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

.emit_push:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x1, x0
    mov x0, #OP_PUSH
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_pop:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x1, x0
    mov x0, #OP_POP
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_call:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl find_label
    mov x2, x0
    mov x0, #OP_CALL
    mov x1, #0
    bl emit_word
    b .p2_skip_nl

.emit_ret:
    mov x0, #OP_RET
    mov x1, #0
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_vfill:
    mov x23, #OP_VFILL
    b .emit_vimm_common

.emit_vlrelu:
    mov x23, #OP_VLRELU
    b .emit_vimm_common

.emit_vshr:
    mov x23, #OP_VSHR
    b .emit_vimm_common

.emit_vshl:
    mov x23, #OP_VSHL

.emit_vimm_common:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_int
    mov x2, x0
    mov x0, x23
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vset:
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
    mov x23, #OP_VADD
    b .emit_vbin_common

.emit_vmul:
    mov x23, #OP_VMUL
    b .emit_vbin_common

.emit_vemin:
    mov x23, #OP_VEMIN
    b .emit_vbin_common

.emit_vemax:
    mov x23, #OP_VEMAX
    b .emit_vbin_common

.emit_vabd:
    mov x23, #OP_VABD
    b .emit_vbin_common

.emit_vand:
    mov x23, #OP_VAND
    b .emit_vbin_common

.emit_vor:
    mov x23, #OP_VOR
    b .emit_vbin_common

.emit_vxor:
    mov x23, #OP_VXOR
    b .emit_vbin_common

.emit_vavg:
    mov x23, #OP_VAVG
    b .emit_vbin_common

.emit_vmov:
    mov x23, #OP_VMOV

.emit_vbin_common:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_vreg
    mov x2, x0
    mov x0, x23
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vrelu:
    mov x23, #OP_VRELU
    b .emit_vunary_common

.emit_vrelu6:
    mov x23, #OP_VRELU6
    b .emit_vunary_common

.emit_vsign:
    mov x23, #OP_VSIGN
    b .emit_vunary_common

.emit_vsq:
    mov x23, #OP_VSQ
    b .emit_vunary_common

.emit_vnot:
    mov x23, #OP_VNOT
    b .emit_vunary_common

.emit_vhardsig:
    mov x23, #OP_VHARDSIG
    b .emit_vunary_common

.emit_vhardswish:
    mov x23, #OP_VHARDSWISH

.emit_vunary_common:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
    mov x1, x0
    mov x0, x23
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_vdot:
    mov x23, #OP_VDOT
    b .emit_vdot_common

.emit_vdist2:
    mov x23, #OP_VDIST2
    b .emit_vdot_common

.emit_vdist1:
    mov x23, #OP_VDIST1

.emit_vdot_common:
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
    mov x0, x23
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vget:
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
    bl parse_int
    and x0, x0, #3
    lsl x22, x22, #4
    orr x2, x22, x0
    mov x0, #OP_VGET
    mov x1, x21
    bl emit_word
    b .p2_skip_nl

.emit_vmla:
    mov x23, #OP_VMLA
    b .emit_vtri_common

.emit_vmls:
    mov x23, #OP_VMLS

.emit_vtri_common:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_vreg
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
    mov x0, x23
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

.emit_vmax:
    mov x22, #OP_VMAX
    b .emit_vred

.emit_vargmax:
    mov x22, #OP_VARGMAX
    b .emit_vred

.emit_vargmin:
    mov x22, #OP_VARGMIN
    b .emit_vred

.emit_vsum:
    mov x22, #OP_VSUM
    b .emit_vred

.emit_vnorm1:
    mov x22, #OP_VNORM1
    b .emit_vred

.emit_vnorm2:
    mov x22, #OP_VNORM2
    b .emit_vred

.emit_vpopcnt:
    mov x22, #OP_VPOPCNT
    b .emit_vred

.emit_vmean:
    mov x22, #OP_VMEAN
    b .emit_vred

.emit_fread_vec:
    mov x22, #OP_FREAD_VEC

.emit_vred:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x21, x0
    adrp x0, tok3@PAGE
    add x0, x0, tok3@PAGEOFF
    bl parse_vreg
    mov x2, x0
    mov x0, x22
    mov x1, x21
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
    b .p2_skip_nl

.emit_fopen:
    adrp x0, tok2@PAGE
    add x0, x0, tok2@PAGEOFF
    bl parse_reg
    mov x1, x0
    mov x0, #OP_FOPEN
    mov x2, #0
    bl emit_word
    b .p2_skip_nl

.emit_fclose:
    mov x0, #OP_FCLOSE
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
kw_push:   .asciz "push"
kw_pop:    .asciz "pop"
kw_call:   .asciz "call"
kw_ret:    .asciz "ret"
kw_vfill:  .asciz "vfill"
kw_vset:   .asciz "vset"
kw_vadd:   .asciz "vadd"
kw_vmul:   .asciz "vmul"
kw_vrelu:  .asciz "vrelu"
kw_vdot:   .asciz "vdot"
kw_vout:   .asciz "vout"
kw_vmax:   .asciz "vmax"
kw_vsum:   .asciz "vsum"
kw_vargmax: .asciz "vargmax"
kw_vargmin: .asciz "vargmin"
kw_vget:    .asciz "vget"
kw_vdist2:  .asciz "vdist2"
kw_vdist1:  .asciz "vdist1"
kw_vlrelu:  .asciz "vlrelu"
kw_vemin:   .asciz "vemin"
kw_vemax:   .asciz "vemax"
kw_vshr:    .asciz "vshr"
kw_vshl:    .asciz "vshl"
kw_vabd:    .asciz "vabd"
kw_vnorm1:  .asciz "vnorm1"
kw_vrelu6:  .asciz "vrelu6"
kw_vnorm2:  .asciz "vnorm2"
kw_vsign:   .asciz "vsign"
kw_vsq:     .asciz "vsq"
kw_vand:    .asciz "vand"
kw_vor:     .asciz "vor"
kw_vxor:    .asciz "vxor"
kw_vpopcnt: .asciz "vpopcnt"
kw_vnot:    .asciz "vnot"
kw_vhardsig: .asciz "vhardsig"
kw_vmean:   .asciz "vmean"
kw_vavg:    .asciz "vavg"
kw_fopen:   .asciz "fopen"
kw_fread_vec: .asciz "fread_vec"
kw_fclose:  .asciz "fclose"
kw_vmov:    .asciz "vmov"
kw_vmla:    .asciz "vmla"
kw_vmls:    .asciz "vmls"
kw_vhardswish: .asciz "vhardswish"
kw_xor:    .asciz "xor"
kw_popcnt: .asciz "popcnt"
kw_hlt:    .asciz "hlt"

.align 3
bin_hdr_len: .quad (bin_hdr_end - bin_hdr)
bin_hdr: .ascii "=== Compiled 32-bit Binary (saved to out.bin) ===\n"
bin_hdr_end:

.align 3
run_hdr_len: .quad (run_hdr_end - run_hdr)
run_hdr: .ascii "=== Executing Binary (NEON SIMD Enabled) ===\n"
run_hdr_end:
