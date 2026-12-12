// main.s - Entry point, file I/O, and shared state for BitLang

.include "src/defs.inc"

.global _main
.global src_buf
.global code_buf
.global labels_tbl
.global label_count
.global insn_count
.global tok1
.global tok2
.global tok3
.global tok4
.global vm_regs
.global vm_vregs

.align 2
_main:
    cmp x0, #2
    b.lt usage_error

    ldr x19, [x1, #8]               // argv[1]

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

.section __DATA,__data
.align 3
usage_msg_len: .quad (usage_msg_end - usage_msg)
usage_msg: .ascii "Usage: ./bitc <program.bit>\n"
usage_msg_end:

.align 3
err_msg_len: .quad (err_msg_end - err_msg)
err_msg: .ascii "Error reading file\n"
err_msg_end:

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
