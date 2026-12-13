// utils.s - String, parsing, label lookup, and I/O helpers for BitLang

.include "src/defs.inc"

.global skip_spaces
.global read_token
.global str_len
.global str_copy
.global str_eq
.global parse_reg
.global parse_vreg
.global parse_int
.global find_label
.global print_u32_bin
.global print_u64_hex
.global print_s64_dec
.global print_vec4

.align 2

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

parse_int:
    mov x1, #0
    mov x2, #10
    mov x4, #0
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
    mov x5, #0
    cmp x0, #0
    b.ge .ws_pos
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

print_u64_hex:
    sub sp, sp, #32
    mov x1, sp
    mov w2, #'0'
    strb w2, [x1], #1
    mov w2, #'x'
    strb w2, [x1], #1
    mov w2, #60
.puh_loop:
    lsr x3, x0, x2
    and x3, x3, #0xf
    cmp x3, #10
    b.lt .puh_dig
    add x3, x3, #('a' - 10)
    b .puh_store
.puh_dig:
    add x3, x3, #'0'
.puh_store:
    strb w3, [x1], #1
    subs w2, w2, #4
    b.ge .puh_loop
    mov w3, #'\n'
    strb w3, [x1]
    mov x0, #1
    mov x1, sp
    mov x2, #19
    mov x16, #SYS_WRITE
    svc #0x80
    add sp, sp, #32
    ret
