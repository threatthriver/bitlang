// hl.s - High-Level BitLang Compiler (let, fn, if, while, vec, relu, dot, print)
// Written 100% in ARM64 Assembly. Emits 32-bit binary instructions into code_buf.

.include "src/defs.inc"

.global try_compile_hl
.global emit_word_ext

.align 2

// try_compile_hl(x0 = cursor_after_tok1, x1 = tok1) -> x0 = 1 if handled, 0 if not
// Uses x20 as insn_count (callee-saved/shared with compiler.s!)
try_compile_hl:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    stp x22, x23, [sp, #32]

    mov x19, x0                     // cursor after tok1
    mov x21, x1                     // tok1

    // Check "}"
    mov x0, x21
    adrp x1, hl_rbrace@PAGE
    add x1, x1, hl_rbrace@PAGEOFF
    bl str_eq
    cbnz x0, .hl_close_brace

    // Check "let"
    mov x0, x21
    adrp x1, hl_let@PAGE
    add x1, x1, hl_let@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_let

    // Check "vec"
    mov x0, x21
    adrp x1, hl_vec@PAGE
    add x1, x1, hl_vec@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vec

    // Check "relu"
    mov x0, x21
    adrp x1, hl_relu@PAGE
    add x1, x1, hl_relu@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_relu

    // Check "vadd"
    mov x0, x21
    adrp x1, hl_vadd@PAGE
    add x1, x1, hl_vadd@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vadd

    // Check "vmul"
    mov x0, x21
    adrp x1, hl_vmul@PAGE
    add x1, x1, hl_vmul@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vmul

    // Check "vsub", "vabs", "vneg", "vfill", "vscale", "vclamp"
    mov x0, x21
    adrp x1, hl_vsub@PAGE
    add x1, x1, hl_vsub@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vsub

    mov x0, x21
    adrp x1, hl_vabs@PAGE
    add x1, x1, hl_vabs@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vabs

    mov x0, x21
    adrp x1, hl_vneg@PAGE
    add x1, x1, hl_vneg@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vneg

    mov x0, x21
    adrp x1, hl_vrelu6@PAGE
    add x1, x1, hl_vrelu6@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vrelu6

    mov x0, x21
    adrp x1, hl_vsign@PAGE
    add x1, x1, hl_vsign@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vsign

    mov x0, x21
    adrp x1, hl_vsq@PAGE
    add x1, x1, hl_vsq@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vsq

    mov x0, x21
    adrp x1, hl_vnot@PAGE
    add x1, x1, hl_vnot@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vnot

    mov x0, x21
    adrp x1, hl_vhardsig@PAGE
    add x1, x1, hl_vhardsig@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vhardsig

    mov x0, x21
    adrp x1, hl_vhardswish@PAGE
    add x1, x1, hl_vhardswish@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vhardswish

    mov x0, x21
    adrp x1, hl_vfill@PAGE
    add x1, x1, hl_vfill@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vfill

    mov x0, x21
    adrp x1, hl_vscale@PAGE
    add x1, x1, hl_vscale@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vscale

    mov x0, x21
    adrp x1, hl_vclamp@PAGE
    add x1, x1, hl_vclamp@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vclamp

    mov x0, x21
    adrp x1, hl_vlrelu@PAGE
    add x1, x1, hl_vlrelu@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vlrelu

    mov x0, x21
    adrp x1, hl_vemin@PAGE
    add x1, x1, hl_vemin@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vemin

    mov x0, x21
    adrp x1, hl_vemax@PAGE
    add x1, x1, hl_vemax@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vemax

    mov x0, x21
    adrp x1, hl_vshr@PAGE
    add x1, x1, hl_vshr@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vshr

    mov x0, x21
    adrp x1, hl_vshl@PAGE
    add x1, x1, hl_vshl@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vshl

    mov x0, x21
    adrp x1, hl_vabd@PAGE
    add x1, x1, hl_vabd@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vabd

    mov x0, x21
    adrp x1, hl_vand@PAGE
    add x1, x1, hl_vand@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vand

    mov x0, x21
    adrp x1, hl_vor@PAGE
    add x1, x1, hl_vor@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vor

    mov x0, x21
    adrp x1, hl_vxor@PAGE
    add x1, x1, hl_vxor@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vxor

    mov x0, x21
    adrp x1, hl_vavg@PAGE
    add x1, x1, hl_vavg@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vavg

    mov x0, x21
    adrp x1, hl_close_data@PAGE
    add x1, x1, hl_close_data@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_fclose

    mov x0, x21
    adrp x1, hl_vmov@PAGE
    add x1, x1, hl_vmov@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vmov

    mov x0, x21
    adrp x1, hl_vmla@PAGE
    add x1, x1, hl_vmla@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vmla

    mov x0, x21
    adrp x1, hl_vmls@PAGE
    add x1, x1, hl_vmls@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_vmls

    // Check "print_hex", "print_bin", "assert"
    mov x0, x21
    adrp x1, hl_print_hex@PAGE
    add x1, x1, hl_print_hex@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_print_hex

    mov x0, x21
    adrp x1, hl_print_bin@PAGE
    add x1, x1, hl_print_bin@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_print_bin

    mov x0, x21
    adrp x1, hl_assert@PAGE
    add x1, x1, hl_assert@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_assert

    // Check "print"
    mov x0, x21
    adrp x1, hl_print@PAGE
    add x1, x1, hl_print@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_print

    // Check "if"
    mov x0, x21
    adrp x1, hl_if@PAGE
    add x1, x1, hl_if@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_if

    // Check "while"
    mov x0, x21
    adrp x1, hl_while@PAGE
    add x1, x1, hl_while@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_while

    // Check "for"
    mov x0, x21
    adrp x1, hl_for@PAGE
    add x1, x1, hl_for@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_for

    // Check "arr"
    mov x0, x21
    adrp x1, hl_arr@PAGE
    add x1, x1, hl_arr@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_arr

    // Check "fn"
    mov x0, x21
    adrp x1, hl_fn@PAGE
    add x1, x1, hl_fn@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_fn

    // Check "return", "break", "continue"
    mov x0, x21
    adrp x1, hl_return@PAGE
    add x1, x1, hl_return@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_return

    mov x0, x21
    adrp x1, hl_break@PAGE
    add x1, x1, hl_break@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_break

    mov x0, x21
    adrp x1, hl_continue@PAGE
    add x1, x1, hl_continue@PAGEOFF
    bl str_eq
    cbnz x0, .hl_do_continue

    // Check "<var> = <expr>", "<var> += <expr>", or "<arr>[<idx>] = <expr>"
    mov x0, x19
    bl skip_spaces
    ldrb w2, [x0]
    cmp w2, #'['
    b.eq .hl_do_arr_set
    cmp w2, #'='
    b.eq .hl_do_assign
    ldrb w3, [x0, #1]
    cmp w3, #'='
    b.ne .hl_not_handled
    cmp w2, #'+'
    b.eq .hl_do_compound
    cmp w2, #'-'
    b.eq .hl_do_compound
    cmp w2, #'*'
    b.eq .hl_do_compound
    cmp w2, #'/'
    b.eq .hl_do_compound

    // Not a high-level statement
.hl_not_handled:
    mov x0, #0
    b .hl_ret

// -----------------------------------------------------------------------------
// let <name> = <expr>
// -----------------------------------------------------------------------------
.hl_do_let:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    bl skip_spaces
    ldrb w2, [x0]
    cmp w2, #'='
    b.ne .hl_handled
    add x0, x0, #1                  // skip '='
    bl compile_expr                 // result in r0
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl get_or_alloc_var
    mov x2, x0
    mov x0, #OP_STORE_VAR
    mov x1, #0                      // r0
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// <var> = <expr>
// -----------------------------------------------------------------------------
.hl_do_assign:
    add x22, x0, #1                 // rhs ptr after '='
    // Check if tok1 (x21) contains '[' -> array element assignment
    mov x3, x21
.da_chk_br:
    ldrb w4, [x3]
    cbz w4, .da_scalar
    cmp w4, #'['
    b.eq .da_arr
    add x3, x3, #1
    b .da_chk_br
.da_arr:
    strb wzr, [x3], #1              // null-terminate array name at '['
    mov x0, x3
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_atom                    // index into hl_name
    mov x0, x22
    bl compile_expr                 // value into r0
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    mov x1, #1
    bl emit_load_atom               // index into r1
    mov x0, x21
    bl find_arr
    cmp x0, #0
    b.lt .hl_handled
    mov x2, x0
    mov x0, #OP_ARR_SET
    mov x1, #0
    bl emit_word_hl
    b .hl_handled
.da_scalar:
    mov x0, x22
    bl compile_expr                 // result in r0
    mov x0, x21                     // tok1 is var name
    bl get_or_alloc_var
    mov x2, x0
    mov x0, #OP_STORE_VAR
    mov x1, #0
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// vec <name> = [a, b, c, d]
// -----------------------------------------------------------------------------
.hl_do_vec:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    mov x19, x0

    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl get_or_alloc_vvar
    mov x22, x0                     // x22 = vreg (0..3)

    // Advance to '['
.vec_find_br:
    ldrb w1, [x19]
    cbz w1, .hl_handled
    cmp w1, #'['
    b.eq .vec_parse_lanes
    add x19, x19, #1
    b .vec_find_br

.vec_parse_lanes:
    add x19, x19, #1                // skip '['
    mov x23, #0                     // lane 0..3
.vec_lane_loop:
    cmp x23, #4
    b.ge .hl_handled
    mov x0, x19
    bl skip_seps
    mov x19, x0
    bl parse_int_adv                // x0 = val, x1 = new cursor
    mov x19, x1
    mov x2, x0                      // imm16
    lsl x1, x22, #2
    orr x1, x1, x23                 // (vreg << 2) | lane
    mov x0, #OP_VSET
    bl emit_word_hl
    add x23, x23, #1
    b .vec_lane_loop

// -----------------------------------------------------------------------------
// relu <vname>
// -----------------------------------------------------------------------------
.hl_do_relu:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_handled
    mov x1, x0
    mov x0, #OP_VRELU
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.hl_do_vsub:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    bl skip_spaces
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_ident
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x22, x0
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x2, x0
    mov x1, x22
    mov x0, #OP_VSUB
    bl emit_word_hl
    b .hl_handled

.hl_do_vabs:
    mov x22, #OP_VABS
    b .hl_vunary
.hl_do_vneg:
    mov x22, #OP_VNEG
    b .hl_vunary
.hl_do_vrelu6:
    mov x22, #OP_VRELU6
    b .hl_vunary
.hl_do_vsign:
    mov x22, #OP_VSIGN
    b .hl_vunary
.hl_do_vsq:
    mov x22, #OP_VSQ
    b .hl_vunary
.hl_do_vnot:
    mov x22, #OP_VNOT
    b .hl_vunary
.hl_do_vhardsig:
    mov x22, #OP_VHARDSIG
    b .hl_vunary
.hl_do_vhardswish:
    mov x22, #OP_VHARDSWISH
.hl_vunary:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x1, x0
    mov x0, x22
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.hl_do_vfill:
    mov x22, #OP_VFILL
    b .hl_vimm
.hl_do_vscale:
    mov x22, #OP_VSCALE
    b .hl_vimm
.hl_do_vclamp:
    mov x22, #OP_VCLAMP
    b .hl_vimm
.hl_do_vlrelu:
    mov x22, #OP_VLRELU
    b .hl_vimm
.hl_do_vshr:
    mov x22, #OP_VSHR
    b .hl_vimm
.hl_do_vshl:
    mov x22, #OP_VSHL
.hl_vimm:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    bl skip_spaces
    bl parse_int
    mov x23, x0
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x1, x0
    mov x0, x22
    mov x2, x23
    bl emit_word_hl
    b .hl_handled

.hl_do_print_hex:
    mov x0, x19
    bl compile_expr
    mov x0, #OP_OUT_HEX
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.hl_do_print_bin:
    mov x0, x19
    bl compile_expr
    mov x0, #OP_OUT_BIN
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.hl_do_assert:
    mov x0, x19
    bl compile_cond
    mov x0, #OP_ASSERT
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// vadd <vdst>, <vsrc> | vmul <vdst>, <vsrc>
// Falls back to low-level assembler when operands are not named vec variables.
// -----------------------------------------------------------------------------
.hl_do_vadd:
    mov x22, #OP_VADD
    b .hl_do_vop
.hl_do_vmul:
    mov x22, #OP_VMUL
    b .hl_do_vop
.hl_do_vemin:
    mov x22, #OP_VEMIN
    b .hl_do_vop
.hl_do_vemax:
    mov x22, #OP_VEMAX
    b .hl_do_vop
.hl_do_vabd:
    mov x22, #OP_VABD
    b .hl_do_vop
.hl_do_vand:
    mov x22, #OP_VAND
    b .hl_do_vop
.hl_do_vor:
    mov x22, #OP_VOR
    b .hl_do_vop
.hl_do_vxor:
    mov x22, #OP_VXOR
    b .hl_do_vop
.hl_do_vavg:
    mov x22, #OP_VAVG
    b .hl_do_vop

.hl_do_fclose:
    mov x0, #OP_FCLOSE
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled
    b .hl_do_vop
.hl_do_vmov:
    mov x22, #OP_VMOV
.hl_do_vop:
    mov x0, x19
    bl skip_seps
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    bl skip_seps
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_ident

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x23, x0

    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled

    mov x2, x0
    mov x0, x22
    mov x1, x23
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// vmla <vdst>, <vsrc1>, <vsrc2> | vmls <vdst>, <vsrc1>, <vsrc2>
// Falls back to low-level assembler when operands are not named vec variables.
// -----------------------------------------------------------------------------
.hl_do_vmla:
    mov x22, #OP_VMLA
    b .hl_do_vtri
.hl_do_vmls:
    mov x22, #OP_VMLS
.hl_do_vtri:
    mov x0, x19
    bl skip_seps
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    bl skip_seps
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_ident
    bl skip_seps
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x23, x0

    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled
    mov x19, x0

    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .hl_not_handled

    lsl x19, x19, #4
    orr x2, x19, x0
    mov x0, x22
    mov x1, x23
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// print <vname | expr>
// -----------------------------------------------------------------------------
.hl_do_print:
    mov x0, x19
    bl skip_spaces
    mov x22, x0
    ldrb w2, [x0]
    cmp w2, #'"'
    b.eq .pr_string
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    // Check if it's a vector variable (and rest of line is empty)
    bl skip_spaces
    ldrb w2, [x0]
    cmp w2, #'\n'
    b.eq .pr_chk_vec
    cmp w2, #'/'
    b.eq .pr_chk_vec
    cmp w2, #'#'
    b.eq .pr_chk_vec
    cbnz w2, .pr_scalar
.pr_chk_vec:
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .pr_scalar
    mov x1, x0
    mov x0, #OP_VOUT
    mov x2, #0
    bl emit_word_hl
    b .hl_handled
.pr_scalar:
    mov x0, x22
    bl compile_expr
    mov x0, #OP_OUT_DEC
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.pr_string:
    add x0, x22, #1                 // skip opening '"'
    adrp x1, str_pool_len@PAGE
    add x1, x1, str_pool_len@PAGEOFF
    ldr x2, [x1]                    // current pool offset
    adrp x3, str_pool@PAGE
    add x3, x3, str_pool@PAGEOFF
    add x4, x3, x2                  // dst
    mov x5, x2                      // save offset
.prs_loop:
    ldrb w6, [x0], #1
    cbz w6, .prs_done
    cmp w6, #'"'
    b.eq .prs_done
    cmp w6, #'\n'
    b.eq .prs_done
    strb w6, [x4], #1
    add x2, x2, #1
    b .prs_loop
.prs_done:
    strb wzr, [x4]
    add x2, x2, #1
    str x2, [x1]
    mov x0, #OP_OUT_STR
    mov x1, #0
    mov x2, x5
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// if <cond> {
// -----------------------------------------------------------------------------
.hl_do_if:
    mov x0, x19
    bl compile_cond
    mov x22, x20                    // patch_pc
    mov x0, #OP_JFALSE
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    mov x0, #1                      // type = IF
    mov x1, x22
    mov x2, #0
    bl push_ctrl
    b .hl_handled

// -----------------------------------------------------------------------------
// while <cond> {
// -----------------------------------------------------------------------------
.hl_do_while:
    mov x22, x20                    // loop_start_pc
    mov x0, x19
    bl compile_cond
    mov x23, x20                    // patch_pc
    mov x0, #OP_JFALSE
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    mov x0, #2                      // type = WHILE
    mov x1, x22
    mov x2, x23
    bl push_ctrl
    b .hl_handled

// -----------------------------------------------------------------------------
// for <var> = <start> to <end> {
// -----------------------------------------------------------------------------
.hl_do_for:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    bl skip_spaces
    ldrb w2, [x0]
    cmp w2, #'='
    b.ne .hl_handled
    add x0, x0, #1
    bl skip_spaces
    // Read <start> atom
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_atom
    mov x19, x0
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    mov x1, #0
    bl emit_load_atom

    // Store start into loop var
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl get_or_alloc_var
    mov x22, x0                     // x22 = loop_var_idx
    mov x2, x22
    mov x0, #OP_STORE_VAR
    mov x1, #0
    bl emit_word_hl

    // Skip "to"
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    bl skip_spaces
    // Read <end> atom
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_atom
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    mov x1, #0
    bl emit_load_atom

    // Allocate hidden end var slot (63 - ctrl_sp)
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x3, [x3]
    mov x4, #63
    sub x23, x4, x3                 // x23 = end_var_idx
    mov x2, x23
    mov x0, #OP_STORE_VAR
    mov x1, #0
    bl emit_word_hl

    // Loop condition: var <= end
    mov x24, x20                    // loop_start_pc
    mov x0, #OP_LOAD_VAR
    mov x1, #0
    mov x2, x22
    bl emit_word_hl
    mov x0, #OP_LOAD_VAR
    mov x1, #1
    mov x2, x23
    bl emit_word_hl
    mov x0, #OP_CMP_LE
    mov x1, #0
    mov x2, #0
    bl emit_word_hl

    mov x25, x20                    // patch_pc
    mov x0, #OP_JFALSE
    mov x1, #0
    mov x2, #0
    bl emit_word_hl

    // Save loop_var_idx in for_var_stack[ctrl_sp]
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x3, [x3]
    adrp x4, for_var_stack@PAGE
    add x4, x4, for_var_stack@PAGEOFF
    str x22, [x4, x3, lsl #3]

    mov x0, #5                      // type = FOR
    mov x1, x24                     // loop_start_pc
    mov x2, x25                     // patch_pc
    bl push_ctrl
    b .hl_handled

// -----------------------------------------------------------------------------
// arr <name> = [v0, v1, ...]
// -----------------------------------------------------------------------------
.hl_do_arr:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    mov x19, x0

    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    bl get_or_alloc_arr
    mov x22, x0                     // x22 = arr_id

.arr_find_br:
    ldrb w1, [x19]
    cbz w1, .hl_handled
    cmp w1, #'['
    b.eq .arr_parse_elems
    add x19, x19, #1
    b .arr_find_br

.arr_parse_elems:
    add x19, x19, #1
    mov x23, #0                     // elem index
.arr_elem_loop:
    mov x0, x19
    bl skip_seps
    mov x19, x0
    ldrb w1, [x19]
    cbz w1, .hl_handled
    cmp w1, #']'
    b.eq .hl_handled
    bl parse_int_adv                // x0 = val, x1 = new cursor
    mov x19, x1
    // r0 = val, r1 = idx, OP_ARR_SET arr_id
    mov x2, x0
    mov x0, #OP_SET_IMM
    mov x1, #0
    bl emit_word_hl
    mov x0, #OP_SET_IMM
    mov x1, #1
    mov x2, x23
    bl emit_word_hl
    mov x0, #OP_ARR_SET
    mov x1, #0
    mov x2, x22
    bl emit_word_hl
    add x23, x23, #1
    cmp x23, #64
    b.lt .arr_elem_loop
    b .hl_handled

// -----------------------------------------------------------------------------
// <arr>[<idx>] = <expr>
// -----------------------------------------------------------------------------
.hl_do_arr_set:
    // x0 points to '['
    add x0, x0, #1
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_atom
    mov x19, x0
    // find '=' after ']'
.as_find_eq:
    ldrb w1, [x19]
    cbz w1, .hl_handled
    cmp w1, #'='
    b.eq .as_rhs
    add x19, x19, #1
    b .as_find_eq
.as_rhs:
    add x0, x19, #1
    bl compile_expr                 // value in r0
    // Load index into r1
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    mov x1, #1
    bl emit_load_atom
    // Find arr_id for tok1 (x21)
    mov x0, x21
    bl find_arr
    cmp x0, #0
    b.lt .hl_handled
    mov x2, x0
    mov x0, #OP_ARR_SET
    mov x1, #0
    bl emit_word_hl
    b .hl_handled
// -----------------------------------------------------------------------------
.hl_do_fn:
    mov x22, x20                    // skip_pc
    mov x0, #OP_JMP
    mov x1, #0
    mov x2, #0
    bl emit_word_hl

    // Read function name
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    mov x19, x0

    // Record function in labels_tbl at current x20
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    mov x1, x20
    bl register_label

    // Check for optional (param)
.fn_find_lp:
    ldrb w1, [x19]
    cbz w1, .fn_push
    cmp w1, #'('
    b.eq .fn_read_param
    cmp w1, #'{'
    b.eq .fn_push
    add x19, x19, #1
    b .fn_find_lp
.fn_read_param:
    add x19, x19, #1
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_name@PAGE
    add x1, x1, hl_name@PAGEOFF
    bl read_ident
    adrp x0, hl_name@PAGE
    add x0, x0, hl_name@PAGEOFF
    ldrb w1, [x0]
    cbz w1, .fn_push
    bl get_or_alloc_var
    mov x2, x0
    mov x0, #OP_STORE_VAR
    mov x1, #0                      // arg passed in r0
    bl emit_word_hl
.fn_push:
    mov x0, #3                      // type = FN
    mov x1, x22                     // skip_pc
    mov x2, #0
    bl push_ctrl
    b .hl_handled

// -----------------------------------------------------------------------------
// return <expr>
// -----------------------------------------------------------------------------
.hl_do_return:
    mov x0, x19
    bl compile_expr
    mov x0, #OP_RET
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.hl_do_compound:
    // w2 is '+', '-', '*', '/', x0 points to "<op>= <expr>"
    mov x22, x2
    add x0, x0, #2
    bl compile_expr                 // rhs in r0
    mov x0, #OP_MOV_REG
    mov x1, #1
    mov x2, #0                      // r1 = rhs
    bl emit_word_hl
    mov x0, x21                     // var name
    bl get_or_alloc_var
    mov x23, x0
    mov x0, #OP_LOAD_VAR
    mov x1, #0
    mov x2, x23                     // r0 = var
    bl emit_word_hl
    mov x0, #OP_ADD_REG
    cmp w22, #'+'
    b.eq .cmp_emit
    mov x0, #OP_SUB_REG
    cmp w22, #'-'
    b.eq .cmp_emit
    mov x0, #OP_MUL_REG
    cmp w22, #'*'
    b.eq .cmp_emit
    mov x0, #OP_DIV_REG
.cmp_emit:
    mov x1, #0
    mov x2, #1
    bl emit_word_hl
    mov x0, #OP_STORE_VAR
    mov x1, #0
    mov x2, x23
    bl emit_word_hl
    b .hl_handled

.hl_do_break:
    bl find_innermost_loop          // x0 = ctrl_idx or -1
    cmp x0, #0
    b.lt .hl_handled
    mov x1, x20                     // patch_pc
    bl add_break_patch
    mov x0, #OP_JMP
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled

.hl_do_continue:
    bl find_innermost_loop          // x0 = ctrl_idx, x1 = type, x2 = addr1
    cmp x0, #0
    b.lt .hl_handled
    cmp x1, #2                      // WHILE: jump directly to loop_start_pc (x2)
    b.eq .cont_while
    mov x1, x20                     // FOR: patch to increment step
    bl add_cont_patch
    mov x0, #OP_JMP
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .hl_handled
.cont_while:
    mov x0, #OP_JMP
    mov x1, #0
    bl emit_word_hl
    b .hl_handled

// -----------------------------------------------------------------------------
// } (close block)
// -----------------------------------------------------------------------------
.hl_close_brace:
    // Check if followed by "else {"
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_else@PAGE
    add x1, x1, hl_else@PAGEOFF
    bl starts_with_hl
    cbnz x0, .cb_else

    bl pop_ctrl                     // x0=type, x1=addr1, x2=addr2
    cmp x0, #1
    b.eq .cb_if
    cmp x0, #2
    b.eq .cb_while
    cmp x0, #3
    b.eq .cb_fn
    cmp x0, #4
    b.eq .cb_if
    cmp x0, #5
    b.eq .cb_for
    b .hl_handled
.cb_else:
    bl pop_ctrl                     // pop IF (x1 = if_false_pc)
    mov x22, x1
    mov x23, x20                    // else_skip_pc
    mov x0, #OP_JMP
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    mov x0, x22
    mov x1, x20
    bl patch_jump
    mov x0, #4                      // type = ELSE
    mov x1, x23
    mov x2, #0
    bl push_ctrl
    b .hl_handled
.cb_if:
    mov x0, x1
    mov x1, x20
    bl patch_jump
    b .hl_handled
.cb_while:
    mov x22, x2                     // save patch_pc
    mov x2, x1                      // loop_start_pc
    mov x0, #OP_JMP
    mov x1, #0
    bl emit_word_hl
    mov x0, x22
    mov x1, x20
    bl patch_jump
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x0, [x3]                    // ctrl_idx
    mov x1, x20
    bl patch_breaks_for_loop
    b .hl_handled
.cb_for:
    mov x22, x1                     // loop_start_pc
    mov x23, x2                     // patch_pc
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x3, [x3]                    // ctrl_sp was just decremented by pop_ctrl
    mov x0, x3
    mov x1, x20                     // increment PC for `continue`
    bl patch_conts_for_loop
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x3, [x3]
    adrp x4, for_var_stack@PAGE
    add x4, x4, for_var_stack@PAGEOFF
    ldr x24, [x4, x3, lsl #3]       // loop_var_idx
    // var = var + 1
    mov x0, #OP_LOAD_VAR
    mov x1, #0
    mov x2, x24
    bl emit_word_hl
    mov x0, #OP_ADD_IMM
    mov x1, #0
    mov x2, #1
    bl emit_word_hl
    mov x0, #OP_STORE_VAR
    mov x1, #0
    mov x2, x24
    bl emit_word_hl
    // jump back to condition
    mov x0, #OP_JMP
    mov x1, #0
    mov x2, x22
    bl emit_word_hl
    mov x0, x23
    mov x1, x20
    bl patch_jump
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x0, [x3]
    mov x1, x20
    bl patch_breaks_for_loop
    b .hl_handled
.cb_fn:
    mov x22, x1                     // skip_pc
    mov x0, #OP_RET
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    mov x0, x22
    mov x1, x20
    bl patch_jump
    b .hl_handled

.hl_handled:
    mov x0, #1
.hl_ret:
    ldp x22, x23, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

// =============================================================================
// Expression & Condition Compilers
// =============================================================================
// compile_expr(x0 = ptr) -> emits instructions leaving result in r0
compile_expr:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    stp x22, x23, [sp, #32]

    bl skip_spaces
    mov x19, x0

    // Check dot(a, b) and vdist2(a, b) and vget(v, lane)
    mov x0, x19
    adrp x1, hl_dot_prefix@PAGE
    add x1, x1, hl_dot_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_dot

    mov x0, x19
    adrp x1, hl_vdist2_prefix@PAGE
    add x1, x1, hl_vdist2_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vdist2

    mov x0, x19
    adrp x1, hl_vdist1_prefix@PAGE
    add x1, x1, hl_vdist1_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vdist1

    mov x0, x19
    adrp x1, hl_vget_prefix@PAGE
    add x1, x1, hl_vget_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vget

    // Check max(v) and sum(v)
    mov x0, x19
    adrp x1, hl_max_prefix@PAGE
    add x1, x1, hl_max_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vmax

    mov x0, x19
    adrp x1, hl_sum_prefix@PAGE
    add x1, x1, hl_sum_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vsum

    mov x0, x19
    adrp x1, hl_vnorm1_prefix@PAGE
    add x1, x1, hl_vnorm1_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vnorm1

    mov x0, x19
    adrp x1, hl_vnorm2_prefix@PAGE
    add x1, x1, hl_vnorm2_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vnorm2

    mov x0, x19
    adrp x1, hl_vpopcnt_prefix@PAGE
    add x1, x1, hl_vpopcnt_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vpopcnt

    mov x0, x19
    adrp x1, hl_vmean_prefix@PAGE
    add x1, x1, hl_vmean_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vmean

    mov x0, x19
    adrp x1, hl_open_data_prefix@PAGE
    add x1, x1, hl_open_data_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_fopen

    mov x0, x19
    adrp x1, hl_read_vec_prefix@PAGE
    add x1, x1, hl_read_vec_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_fread_vec

    mov x0, x19
    adrp x1, hl_vmin_prefix@PAGE
    add x1, x1, hl_vmin_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vmin

    mov x0, x19
    adrp x1, hl_argmax_prefix@PAGE
    add x1, x1, hl_argmax_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vargmax

    mov x0, x19
    adrp x1, hl_argmin_prefix@PAGE
    add x1, x1, hl_argmin_prefix@PAGEOFF
    bl starts_with_hl
    cbnz x0, .ce_vargmin

    // Parse first atom into hl_atom1
    mov x0, x19
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_atom
    mov x19, x0
    bl skip_spaces
    mov x19, x0

    // Check if followed by '(' -> function call: name(arg)
    // or '[' -> array index: name[idx]
    ldrb w1, [x19]
    cmp w1, #'('
    b.eq .ce_call
    cmp w1, #'['
    b.eq .ce_arr_get

    // Emit load of atom1 into r0
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    mov x1, #0
    bl emit_load_atom

    // Check if followed by binary operator (+, -, *, /, %, &, |, ^)
    ldrb w21, [x19]
    cmp w21, #'+'
    b.eq .ce_binop
    cmp w21, #'-'
    b.eq .ce_binop
    cmp w21, #'*'
    b.eq .ce_binop
    cmp w21, #'/'
    b.eq .ce_binop
    cmp w21, #'%'
    b.eq .ce_binop
    cmp w21, #'&'
    b.eq .ce_binop
    cmp w21, #'|'
    b.eq .ce_binop
    cmp w21, #'^'
    b.eq .ce_binop
    cmp w21, #'<'
    b.eq .ce_chk_shl
    cmp w21, #'>'
    b.eq .ce_chk_shr
    b .ce_done
.ce_chk_shl:
    ldrb w22, [x19, #1]
    cmp w22, #'<'
    b.ne .ce_done
    add x19, x19, #1
    b .ce_binop
.ce_chk_shr:
    ldrb w22, [x19, #1]
    cmp w22, #'>'
    b.ne .ce_done
    add x19, x19, #1
    b .ce_binop

.ce_binop:
    add x0, x19, #1
    bl skip_spaces
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_atom
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    mov x1, #1                      // r1
    bl emit_load_atom

    cmp w21, #'+'
    b.eq .ce_add
    cmp w21, #'-'
    b.eq .ce_sub
    cmp w21, #'*'
    b.eq .ce_mul
    cmp w21, #'%'
    b.eq .ce_mod
    cmp w21, #'&'
    b.eq .ce_and
    cmp w21, #'|'
    b.eq .ce_or
    cmp w21, #'^'
    b.eq .ce_xor
    cmp w21, #'<'
    b.eq .ce_shl
    cmp w21, #'>'
    b.eq .ce_shr
    mov x0, #OP_DIV_REG
    b .ce_emit_op
.ce_shl:
    mov x0, #OP_SHL_REG
    b .ce_emit_op
.ce_shr:
    mov x0, #OP_SHR_REG
    b .ce_emit_op
.ce_and:
    mov x0, #OP_AND_REG
    b .ce_emit_op
.ce_or:
    mov x0, #OP_OR_REG
    b .ce_emit_op
.ce_xor:
    mov x0, #OP_XOR_REG
    b .ce_emit_op
.ce_mod:
    mov x0, #OP_MOD_REG
    b .ce_emit_op
.ce_add:
    mov x0, #OP_ADD_REG
    b .ce_emit_op
.ce_sub:
    mov x0, #OP_SUB_REG
    b .ce_emit_op
.ce_mul:
    mov x0, #OP_MUL_REG
.ce_emit_op:
    mov x1, #0
    mov x2, #1
    bl emit_word_hl
    b .ce_done

.ce_call:
    add x0, x19, #1                 // skip '('
    bl skip_spaces
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_atom
    mov x22, x0                     // save cursor after arg1

    // Check 0-arg rand() and clock()
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_rand@PAGE
    add x1, x1, fn_rand@PAGEOFF
    bl str_eq
    cbnz x0, .ce_do_rand

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_clock@PAGE
    add x1, x1, fn_clock@PAGEOFF
    bl str_eq
    cbnz x0, .ce_do_clock

    // Load arg1 into r0 if non-empty
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    ldrb w1, [x0]
    cbz w1, .ce_call_emit
    mov x1, #0                      // arg1 into r0
    bl emit_load_atom

    // Check 1-arg built-ins (abs, sqrt, neg, not, clz, rbit, popcnt)
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_abs@PAGE
    add x1, x1, fn_abs@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_abs

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_sqrt@PAGE
    add x1, x1, fn_sqrt@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_sqrt

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_neg@PAGE
    add x1, x1, fn_neg@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_neg

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_not@PAGE
    add x1, x1, fn_not@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_not

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_clz@PAGE
    add x1, x1, fn_clz@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_clz

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_rbit@PAGE
    add x1, x1, fn_rbit@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_rbit

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_popcnt@PAGE
    add x1, x1, fn_popcnt@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_popcnt

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_fact@PAGE
    add x1, x1, fn_fact@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_fact

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_fib@PAGE
    add x1, x1, fn_fib@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_fib

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_sign@PAGE
    add x1, x1, fn_sign@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_sign

    // Check 2-arg built-ins (min2, max2, pow, gcd, lcm)
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_min2@PAGE
    add x1, x1, fn_min2@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_min2

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_max2@PAGE
    add x1, x1, fn_max2@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_max2

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_pow@PAGE
    add x1, x1, fn_pow@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_pow

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_gcd@PAGE
    add x1, x1, fn_gcd@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_gcd

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    adrp x1, fn_lcm@PAGE
    add x1, x1, fn_lcm@PAGEOFF
    bl str_eq
    cbnz x0, .ce_b_lcm

.ce_call_emit:
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_label
    mov x2, x0
    mov x0, #OP_CALL
    mov x1, #0
    bl emit_word_hl
    b .ce_done

.ce_do_rand:
    mov x0, #OP_RAND
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_do_clock:
    mov x0, #OP_CLOCK
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_abs:
    mov x0, #OP_ABS
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_sqrt:
    mov x0, #OP_SQRT
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_neg:
    mov x0, #OP_NEG
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_not:
    mov x0, #OP_NOT
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_clz:
    mov x0, #OP_CLZ
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_rbit:
    mov x0, #OP_RBIT
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_popcnt:
    mov x0, #OP_POPCNT
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_fact:
    mov x0, #OP_FACT
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_fib:
    mov x0, #OP_FIB
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done
.ce_b_sign:
    mov x0, #OP_SIGN
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done

.ce_b_min2:
    mov x21, #OP_MIN2
    b .ce_b2_load
.ce_b_max2:
    mov x21, #OP_MAX2
    b .ce_b2_load
.ce_b_pow:
    mov x21, #OP_POW
    b .ce_b2_load
.ce_b_gcd:
    mov x21, #OP_GCD
    b .ce_b2_load
.ce_b_lcm:
    mov x21, #OP_LCM
.ce_b2_load:
    mov x0, x22
    bl skip_seps
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_atom
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    mov x1, #1                      // arg2 into r1
    bl emit_load_atom
    mov x0, x21
    mov x1, #0
    mov x2, #0
    bl emit_word_hl
    b .ce_done

.ce_arr_get:
    add x0, x19, #1                 // skip '['
    bl skip_spaces
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_atom
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    mov x1, #1                      // index in r1
    bl emit_load_atom
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_arr
    cmp x0, #0
    b.lt .ce_done
    mov x2, x0
    mov x0, #OP_ARR_GET
    mov x1, #0
    bl emit_word_hl
    b .ce_done

.ce_dot:
    mov x22, #OP_VDOT
    b .ce_v2_common

.ce_vdist2:
    add x19, x19, #3                // "vdist2(" is 7 chars, .ce_v2_common skips 4
    mov x22, #OP_VDIST2
    b .ce_v2_common

.ce_vdist1:
    add x19, x19, #3                // "vdist1(" is 7 chars, .ce_v2_common skips 4
    mov x22, #OP_VDIST1

.ce_v2_common:
    add x0, x19, #4                 // skip "dot("
    bl skip_seps
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    bl skip_seps
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_ident

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_vvar
    mov x21, x0
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    bl find_vvar
    lsl x21, x21, #4
    orr x2, x21, x0
    mov x0, x22
    mov x1, #0                      // r0
    bl emit_word_hl
    b .ce_done

.ce_vget:
    add x0, x19, #5                 // skip "vget("
    bl skip_seps
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    bl skip_seps
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_atom

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .ce_done
    mov x21, x0
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    bl parse_int
    and x0, x0, #3
    lsl x21, x21, #4
    orr x2, x21, x0
    mov x0, #OP_VGET
    mov x1, #0                      // r0
    bl emit_word_hl
    b .ce_done

.ce_vmax:
    mov x21, #OP_VMAX
    b .ce_vred
.ce_vsum:
    mov x21, #OP_VSUM
    b .ce_vred
.ce_vmin:
    add x19, x19, #1                // "vmin(" is 5 chars, .ce_vred skips 4
    mov x21, #OP_VMIN
    b .ce_vred
.ce_vargmax:
    add x19, x19, #3                // "argmax(" is 7 chars, .ce_vred skips 4
    mov x21, #OP_VARGMAX
    b .ce_vred
.ce_vargmin:
    add x19, x19, #3                // "argmin(" is 7 chars, .ce_vred skips 4
    mov x21, #OP_VARGMIN
    b .ce_vred
.ce_vnorm1:
    add x19, x19, #3                // "vnorm1(" is 7 chars, .ce_vred skips 4
    mov x21, #OP_VNORM1
    b .ce_vred
.ce_vnorm2:
    add x19, x19, #3                // "vnorm2(" is 7 chars, .ce_vred skips 4
    mov x21, #OP_VNORM2
    b .ce_vred
.ce_vpopcnt:
    add x19, x19, #4                // "vpopcnt(" is 8 chars, .ce_vred skips 4
    mov x21, #OP_VPOPCNT
    b .ce_vred
.ce_vmean:
    add x19, x19, #2                // "vmean(" is 6 chars, .ce_vred skips 4
    mov x21, #OP_VMEAN
    b .ce_vred

.ce_fopen:
    mov x0, #OP_FOPEN
    mov x1, #0                      // r0
    mov x2, #0
    bl emit_word_hl
    b .ce_done

.ce_fread_vec:
    add x19, x19, #5                // "read_vec(" is 9 chars, .ce_vred skips 4
    mov x21, #OP_FREAD_VEC
.ce_vred:
    add x0, x19, #4                 // skip "max(" or "sum("
    bl skip_spaces
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_ident
    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    bl find_vvar
    cmp x0, #0
    b.lt .ce_done
    mov x2, x0
    mov x0, x21
    mov x1, #0                      // r0
    bl emit_word_hl

.ce_done:
    ldp x22, x23, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

// compile_cond(x0 = ptr) -> emits comparison leaving 0/1 in r0
compile_cond:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]

    bl skip_spaces
    adrp x1, hl_atom1@PAGE
    add x1, x1, hl_atom1@PAGEOFF
    bl read_atom
    bl skip_spaces
    mov x19, x0

    adrp x0, hl_atom1@PAGE
    add x0, x0, hl_atom1@PAGEOFF
    mov x1, #0
    bl emit_load_atom

    // Parse comparison operator
    ldrb w1, [x19]
    ldrb w2, [x19, #1]
    cmp w1, #'<'
    b.eq .cc_lt
    cmp w1, #'>'
    b.eq .cc_gt
    cmp w1, #'='
    b.eq .cc_eq
    cmp w1, #'!'
    b.eq .cc_ne
    mov x21, #OP_CMP_NE
    b .cc_rhs
.cc_lt:
    cmp w2, #'='
    b.eq .cc_le
    mov x21, #OP_CMP_LT
    add x19, x19, #1
    b .cc_rhs
.cc_le:
    mov x21, #OP_CMP_LE
    add x19, x19, #2
    b .cc_rhs
.cc_gt:
    cmp w2, #'='
    b.eq .cc_ge
    mov x21, #OP_CMP_GT
    add x19, x19, #1
    b .cc_rhs
.cc_ge:
    mov x21, #OP_CMP_GE
    add x19, x19, #2
    b .cc_rhs
.cc_eq:
    mov x21, #OP_CMP_EQ
    add x19, x19, #2
    b .cc_rhs
.cc_ne:
    mov x21, #OP_CMP_NE
    add x19, x19, #2

.cc_rhs:
    mov x0, x19
    bl skip_spaces
    adrp x1, hl_atom2@PAGE
    add x1, x1, hl_atom2@PAGEOFF
    bl read_atom
    adrp x0, hl_atom2@PAGE
    add x0, x0, hl_atom2@PAGEOFF
    mov x1, #1
    bl emit_load_atom

    mov x0, x21
    mov x1, #0
    mov x2, #0
    bl emit_word_hl

    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// emit_load_atom(x0 = atom_str, x1 = dst_reg)
emit_load_atom:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    mov x19, x0
    mov x21, x1

    ldrb w2, [x19]
    cmp w2, #'-'
    b.eq .ela_num
    cmp w2, #'0'
    b.lt .ela_var
    cmp w2, #'9'
    b.gt .ela_var
.ela_num:
    mov x0, x19
    bl parse_int
    mov x2, x0
    mov x0, #OP_SET_IMM
    mov x1, x21
    bl emit_word_hl
    b .ela_done
.ela_var:
    mov x0, x19
    bl get_or_alloc_var
    mov x2, x0
    mov x0, #OP_LOAD_VAR
    mov x1, x21
    bl emit_word_hl
.ela_done:
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// =============================================================================
// Symbol Tables & Control-Flow Helpers
// =============================================================================
get_or_alloc_var:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    str x22, [sp, #32]
    mov x19, x0

    adrp x21, var_count@PAGE
    add x21, x21, var_count@PAGEOFF
    ldr x21, [x21]
    mov x22, #0
.gav_loop:
    cmp x22, x21
    b.ge .gav_alloc
    mov x4, #32
    mul x4, x22, x4
    adrp x5, vars_tbl@PAGE
    add x5, x5, vars_tbl@PAGEOFF
    add x5, x5, x4
    mov x0, x19
    mov x1, x5
    bl str_eq
    cbnz x0, .gav_found
    add x22, x22, #1
    b .gav_loop
.gav_found:
    mov x0, x22
    b .gav_ret
.gav_alloc:
    cmp x21, #64
    b.ge .gav_full
    mov x4, #32
    mul x4, x21, x4
    adrp x5, vars_tbl@PAGE
    add x5, x5, vars_tbl@PAGEOFF
    add x0, x5, x4
    mov x1, x19
    bl str_copy
    add x2, x21, #1
    adrp x3, var_count@PAGE
    add x3, x3, var_count@PAGEOFF
    str x2, [x3]
    mov x0, x21
    b .gav_ret
.gav_full:
    mov x0, #0
.gav_ret:
    ldr x22, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

get_or_alloc_vvar:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0
    bl find_vvar
    cmp x0, #0
    b.ge .gavv_ret
    adrp x1, vvar_count@PAGE
    add x1, x1, vvar_count@PAGEOFF
    ldr x2, [x1]
    cmp x2, #4
    b.ge .gavv_zero
    mov x4, #32
    mul x4, x2, x4
    adrp x5, vvars_tbl@PAGE
    add x5, x5, vvars_tbl@PAGEOFF
    add x0, x5, x4
    str x2, [sp, #24]
    mov x1, x19
    bl str_copy
    ldr x2, [sp, #24]
    add x3, x2, #1
    adrp x1, vvar_count@PAGE
    add x1, x1, vvar_count@PAGEOFF
    str x3, [x1]
    mov x0, x2
    b .gavv_ret
.gavv_zero:
    mov x0, #0
.gavv_ret:
    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

find_vvar:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    str x22, [sp, #32]
    mov x19, x0
    adrp x21, vvar_count@PAGE
    add x21, x21, vvar_count@PAGEOFF
    ldr x21, [x21]
    mov x22, #0
.fv_loop:
    cmp x22, x21
    b.ge .fv_no
    mov x4, #32
    mul x4, x22, x4
    adrp x5, vvars_tbl@PAGE
    add x5, x5, vvars_tbl@PAGEOFF
    add x5, x5, x4
    mov x0, x19
    mov x1, x5
    bl str_eq
    cbnz x0, .fv_yes
    add x22, x22, #1
    b .fv_loop
.fv_yes:
    mov x0, x22
    b .fv_ret
.fv_no:
    mov x0, #-1
.fv_ret:
    ldr x22, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

get_or_alloc_arr:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0
    bl find_arr
    cmp x0, #0
    b.ge .gaa_ret
    adrp x1, arr_count@PAGE
    add x1, x1, arr_count@PAGEOFF
    ldr x2, [x1]
    cmp x2, #16
    b.ge .gaa_zero
    mov x4, #32
    mul x4, x2, x4
    adrp x5, arrs_tbl@PAGE
    add x5, x5, arrs_tbl@PAGEOFF
    add x0, x5, x4
    str x2, [sp, #24]
    mov x1, x19
    bl str_copy
    ldr x2, [sp, #24]
    add x3, x2, #1
    adrp x1, arr_count@PAGE
    add x1, x1, arr_count@PAGEOFF
    str x3, [x1]
    mov x0, x2
    b .gaa_ret
.gaa_zero:
    mov x0, #0
.gaa_ret:
    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

find_arr:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    str x22, [sp, #32]
    mov x19, x0
    adrp x21, arr_count@PAGE
    add x21, x21, arr_count@PAGEOFF
    ldr x21, [x21]
    mov x22, #0
.fa_loop:
    cmp x22, x21
    b.ge .fa_no
    mov x4, #32
    mul x4, x22, x4
    adrp x5, arrs_tbl@PAGE
    add x5, x5, arrs_tbl@PAGEOFF
    add x5, x5, x4
    mov x0, x19
    mov x1, x5
    bl str_eq
    cbnz x0, .fa_yes
    add x22, x22, #1
    b .fa_loop
.fa_yes:
    mov x0, x22
    b .fa_ret
.fa_no:
    mov x0, #-1
.fa_ret:
    ldr x22, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

register_label:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    mov x19, x0
    mov x21, x1
    adrp x2, label_count@PAGE
    add x2, x2, label_count@PAGEOFF
    ldr x3, [x2]
    cmp x3, #MAX_LABELS
    b.ge .rl_ret
    mov x4, #32
    mul x4, x3, x4
    adrp x5, labels_tbl@PAGE
    add x5, x5, labels_tbl@PAGEOFF
    add x5, x5, x4
    str x21, [x5, #24]
    add x3, x3, #1
    str x3, [x2]
    mov x0, x5
    mov x1, x19
    bl str_copy
.rl_ret:
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

push_ctrl:
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x4, [x3]
    cmp x4, #32
    b.ge .pc_ret
    mov x5, #24
    mul x5, x4, x5
    adrp x6, ctrl_stack@PAGE
    add x6, x6, ctrl_stack@PAGEOFF
    add x6, x6, x5
    str x0, [x6, #0]
    str x1, [x6, #8]
    str x2, [x6, #16]
    add x4, x4, #1
    str x4, [x3]
.pc_ret:
    ret

pop_ctrl:
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x4, [x3]
    cbz x4, .poc_empty
    sub x4, x4, #1
    str x4, [x3]
    mov x5, #24
    mul x5, x4, x5
    adrp x6, ctrl_stack@PAGE
    add x6, x6, ctrl_stack@PAGEOFF
    add x6, x6, x5
    ldr x0, [x6, #0]
    ldr x1, [x6, #8]
    ldr x2, [x6, #16]
    ret
.poc_empty:
    mov x0, #0
    mov x1, #0
    mov x2, #0
    ret

patch_jump:
    adrp x2, code_buf@PAGE
    add x2, x2, code_buf@PAGEOFF
    ldr w3, [x2, x0, lsl #2]
    mov w4, #0xffff
    bic w3, w3, w4
    and w1, w1, w4
    orr w3, w3, w1
    str w3, [x2, x0, lsl #2]
    ret

emit_word_hl:
    cmp x20, #MAX_INSNS
    b.ge .ewh_ret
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
.ewh_ret:
    ret

// =============================================================================
// Token / Atom Readers
// =============================================================================
read_ident:
    ldrb w2, [x0]
    cmp w2, #'_'
    b.eq .ri_take
    cmp w2, #'a'
    b.lt .ri_chk_upper
    cmp w2, #'z'
    b.le .ri_take
.ri_chk_upper:
    cmp w2, #'A'
    b.lt .ri_chk_dig
    cmp w2, #'Z'
    b.le .ri_take
.ri_chk_dig:
    cmp w2, #'0'
    b.lt .ri_done
    cmp w2, #'9'
    b.gt .ri_done
.ri_take:
    strb w2, [x1], #1
    add x0, x0, #1
    b read_ident
.ri_done:
    strb wzr, [x1]
    ret

read_atom:
    ldrb w2, [x0]
    cmp w2, #'-'
    b.eq .ra_take
.ra_loop:
    ldrb w2, [x0]
    cmp w2, #'_'
    b.eq .ra_take
    cmp w2, #'a'
    b.lt .ra_up
    cmp w2, #'z'
    b.le .ra_take
.ra_up:
    cmp w2, #'A'
    b.lt .ra_dig
    cmp w2, #'Z'
    b.le .ra_take
.ra_dig:
    cmp w2, #'0'
    b.lt .ra_done
    cmp w2, #'9'
    b.gt .ra_done
.ra_take:
    strb w2, [x1], #1
    add x0, x0, #1
    b .ra_loop
.ra_done:
    strb wzr, [x1]
    ret

skip_seps:
    ldrb w1, [x0]
    cmp w1, #' '
    b.eq .ssep_inc
    cmp w1, #','
    b.eq .ssep_inc
    cmp w1, #'\t'
    b.eq .ssep_inc
    ret
.ssep_inc:
    add x0, x0, #1
    b skip_seps

parse_int_adv:
    mov x2, #0
    mov x3, #10
    mov x4, #0
    ldrb w5, [x0]
    cmp w5, #'-'
    b.ne .pia_loop
    mov x4, #1
    add x0, x0, #1
.pia_loop:
    ldrb w5, [x0]
    cmp w5, #'0'
    b.lt .pia_done
    cmp w5, #'9'
    b.gt .pia_done
    add x0, x0, #1
    sub w5, w5, #'0'
    mul x2, x2, x3
    uxtw x5, w5
    add x2, x2, x5
    b .pia_loop
.pia_done:
    cbz x4, .pia_ret
    neg x2, x2
.pia_ret:
    mov x1, x0
    mov x0, x2
    ret

starts_with_hl:
    ldrb w2, [x1], #1
    cbz w2, .swh_yes
    ldrb w3, [x0], #1
    cmp w2, w3
    b.eq starts_with_hl
    mov x0, #0
    ret
.swh_yes:
    mov x0, #1
    ret

// Loop break/continue helpers
find_innermost_loop:
    adrp x3, ctrl_sp@PAGE
    add x3, x3, ctrl_sp@PAGEOFF
    ldr x4, [x3]
.fil_loop:
    cbz x4, .fil_none
    sub x4, x4, #1
    mov x5, #24
    mul x5, x4, x5
    adrp x6, ctrl_stack@PAGE
    add x6, x6, ctrl_stack@PAGEOFF
    add x6, x6, x5
    ldr x1, [x6, #0]                // type
    cmp x1, #2
    b.eq .fil_found
    cmp x1, #5
    b.eq .fil_found
    b .fil_loop
.fil_found:
    mov x0, x4                      // ctrl_idx
    ldr x2, [x6, #8]                // addr1
    ret
.fil_none:
    mov x0, #-1
    ret

add_break_patch:
    adrp x2, break_cnt@PAGE
    add x2, x2, break_cnt@PAGEOFF
    ldr x3, [x2]
    cmp x3, #32
    b.ge .abp_done
    adrp x4, break_tbl@PAGE
    add x4, x4, break_tbl@PAGEOFF
    lsl x5, x3, #4
    add x4, x4, x5
    str x0, [x4, #0]
    str x1, [x4, #8]
    add x3, x3, #1
    str x3, [x2]
.abp_done:
    ret

add_cont_patch:
    adrp x2, cont_cnt@PAGE
    add x2, x2, cont_cnt@PAGEOFF
    ldr x3, [x2]
    cmp x3, #32
    b.ge .acp_done
    adrp x4, cont_tbl@PAGE
    add x4, x4, cont_tbl@PAGEOFF
    lsl x5, x3, #4
    add x4, x4, x5
    str x0, [x4, #0]
    str x1, [x4, #8]
    add x3, x3, #1
    str x3, [x2]
.acp_done:
    ret

patch_breaks_for_loop:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    stp x22, x23, [sp, #32]
    mov x19, x0                     // ctrl_idx
    mov x21, x1                     // target_pc
    adrp x2, break_cnt@PAGE
    add x2, x2, break_cnt@PAGEOFF
    ldr x22, [x2]
    mov x23, #0
.pb_loop:
    cmp x23, x22
    b.ge .pb_done
    adrp x5, break_tbl@PAGE
    add x5, x5, break_tbl@PAGEOFF
    lsl x6, x23, #4
    add x5, x5, x6
    ldr x7, [x5, #0]
    cmp x7, x19
    b.ne .pb_next
    ldr x0, [x5, #8]
    mov x1, x21
    bl patch_jump
    mov x7, #-1
    adrp x5, break_tbl@PAGE
    add x5, x5, break_tbl@PAGEOFF
    lsl x6, x23, #4
    str x7, [x5, x6]
.pb_next:
    add x23, x23, #1
    b .pb_loop
.pb_done:
    ldp x22, x23, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

patch_conts_for_loop:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x21, [sp, #16]
    stp x22, x23, [sp, #32]
    mov x19, x0
    mov x21, x1
    adrp x2, cont_cnt@PAGE
    add x2, x2, cont_cnt@PAGEOFF
    ldr x22, [x2]
    mov x23, #0
.pc_loop:
    cmp x23, x22
    b.ge .pc_done
    adrp x5, cont_tbl@PAGE
    add x5, x5, cont_tbl@PAGEOFF
    lsl x6, x23, #4
    add x5, x5, x6
    ldr x7, [x5, #0]
    cmp x7, x19
    b.ne .pc_next
    ldr x0, [x5, #8]
    mov x1, x21
    bl patch_jump
    mov x7, #-1
    adrp x5, cont_tbl@PAGE
    add x5, x5, cont_tbl@PAGEOFF
    lsl x6, x23, #4
    str x7, [x5, x6]
.pc_next:
    add x23, x23, #1
    b .pc_loop
.pc_done:
    ldp x22, x23, [sp, #32]
    ldp x19, x21, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

.section __DATA,__data
hl_break:      .asciz "break"
hl_continue:   .asciz "continue"
fn_gcd:        .asciz "gcd"
fn_lcm:        .asciz "lcm"
fn_fact:       .asciz "fact"
fn_fib:        .asciz "fib"
fn_sign:       .asciz "sign"
fn_clock:      .asciz "clock"
hl_let:        .asciz "let"
hl_vec:        .asciz "vec"
hl_relu:       .asciz "relu"
hl_vadd:       .asciz "vadd"
hl_vmul:       .asciz "vmul"
hl_vsub:       .asciz "vsub"
hl_vabs:       .asciz "vabs"
hl_vneg:       .asciz "vneg"
hl_vrelu6:     .asciz "vrelu6"
hl_vsign:      .asciz "vsign"
hl_vsq:        .asciz "vsq"
hl_vnot:       .asciz "vnot"
hl_vhardsig:   .asciz "vhardsig"
hl_vhardswish: .asciz "vhardswish"
hl_vavg:       .asciz "vavg"
hl_close_data: .asciz "close_data"
hl_vmov:       .asciz "vmov"
hl_vmla:       .asciz "vmla"
hl_vmls:       .asciz "vmls"
hl_vfill:      .asciz "vfill"
hl_vscale:     .asciz "vscale"
hl_vclamp:     .asciz "vclamp"
hl_vlrelu:     .asciz "vlrelu"
hl_vemin:      .asciz "vemin"
hl_vemax:      .asciz "vemax"
hl_vshr:       .asciz "vshr"
hl_vshl:       .asciz "vshl"
hl_vabd:       .asciz "vabd"
hl_vand:       .asciz "vand"
hl_vor:        .asciz "vor"
hl_vxor:       .asciz "vxor"
hl_print:      .asciz "print"
hl_print_hex:  .asciz "print_hex"
hl_print_bin:  .asciz "print_bin"
hl_assert:     .asciz "assert"
hl_if:         .asciz "if"
hl_else:       .asciz "else"
hl_while:      .asciz "while"
hl_for:        .asciz "for"
hl_arr:        .asciz "arr"
hl_fn:         .asciz "fn"
hl_return:     .asciz "return"
hl_rbrace:     .asciz "}"
hl_dot_prefix: .asciz "dot("
hl_vdist2_prefix: .asciz "vdist2("
hl_vdist1_prefix: .asciz "vdist1("
hl_vget_prefix: .asciz "vget("
hl_max_prefix: .asciz "max("
hl_sum_prefix: .asciz "sum("
hl_vnorm1_prefix: .asciz "vnorm1("
hl_vnorm2_prefix: .asciz "vnorm2("
hl_vpopcnt_prefix: .asciz "vpopcnt("
hl_vmean_prefix: .asciz "vmean("
hl_open_data_prefix: .asciz "open_data("
hl_read_vec_prefix: .asciz "read_vec("
hl_vmin_prefix:.asciz "vmin("
hl_argmax_prefix:.asciz "argmax("
hl_argmin_prefix:.asciz "argmin("
fn_abs:        .asciz "abs"
fn_sqrt:       .asciz "sqrt"
fn_neg:        .asciz "neg"
fn_not:        .asciz "not"
fn_clz:        .asciz "clz"
fn_rbit:       .asciz "rbit"
fn_popcnt:     .asciz "popcnt"
fn_rand:       .asciz "rand"
fn_min2:       .asciz "min2"
fn_max2:       .asciz "max2"
fn_pow:        .asciz "pow"

.section __DATA,__bss
.align 3
break_cnt:     .space 8
cont_cnt:      .space 8
break_tbl:     .space (32 * 16)
cont_tbl:      .space (32 * 16)
ctrl_sp:       .space 8
ctrl_stack:    .space (32 * 24)
for_var_stack: .space (32 * 8)
vars_tbl:      .space (64 * 32)
vvars_tbl:     .space (4 * 32)
arrs_tbl:      .space (16 * 32)
hl_name:       .space 64
hl_atom1:   .space 64
hl_atom2:   .space 64
