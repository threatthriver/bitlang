// main.s - Entry point, CLI modes (REPL, binary runner, compiler), and shared state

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
.global vm_stack
.global vm_sp
.global vm_vars
.global var_count
.global vvar_count
.global str_pool
.global str_pool_len
.global vm_arrays
.global arr_count
.global prng_state
.global cli_data_path
.global data_fd
.global data_pos
.global data_len
.global data_buf
.global line_buf

.align 2
_main:
    mov x19, x0                     // argc
    mov x20, x1                     // argv

    // argc == 1 -> launch interactive REPL
    cmp x19, #1
    b.eq launch_repl

    // Check -h / --help / -v / --version
    ldr x0, [x20, #8]               // argv[1]
    adrp x1, flag_help@PAGE
    add x1, x1, flag_help@PAGEOFF
    bl str_eq
    cbnz x0, show_help

    ldr x0, [x20, #8]
    adrp x1, flag_help_long@PAGE
    add x1, x1, flag_help_long@PAGEOFF
    bl str_eq
    cbnz x0, show_help

    ldr x0, [x20, #8]
    adrp x1, flag_ver@PAGE
    add x1, x1, flag_ver@PAGEOFF
    bl str_eq
    cbnz x0, show_version

    ldr x0, [x20, #8]
    adrp x1, flag_ver_long@PAGE
    add x1, x1, flag_ver_long@PAGEOFF
    bl str_eq
    cbnz x0, show_version

    // argc >= 3 -> check if argv[1] == "-r" (run precompiled .bin)
    cmp x19, #3
    b.lt compile_and_run
    ldr x0, [x20, #8]               // argv[1]
    adrp x1, flag_run@PAGE
    add x1, x1, flag_run@PAGEOFF
    bl str_eq
    cbnz x0, run_binary_mode

compile_and_run:
    // If argc >= 3, save argv[2] as optional cli_data_path
    cmp x19, #3
    b.lt .no_cli_data_c
    ldr x0, [x20, #16]
    adrp x1, cli_data_path@PAGE
    add x1, x1, cli_data_path@PAGEOFF
    str x0, [x1]
.no_cli_data_c:
    ldr x19, [x20, #8]              // argv[1] = .bit file

    mov x0, x19
    mov x1, #O_RDONLY
    mov x2, #0
    mov x16, #SYS_OPEN
    svc #0x80
    b.cs file_error
    mov x21, x0

    mov x0, x21
    adrp x1, src_buf@PAGE
    add x1, x1, src_buf@PAGEOFF
    mov x2, #32767
    mov x16, #SYS_READ
    svc #0x80
    b.cs file_error
    adrp x1, src_buf@PAGE
    add x1, x1, src_buf@PAGEOFF
    strb wzr, [x1, x0]

    mov x0, x21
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

run_binary_mode:
    // If argc >= 4, save argv[3] as optional cli_data_path
    cmp x19, #4
    b.lt .no_cli_data_r
    ldr x0, [x20, #24]
    adrp x1, cli_data_path@PAGE
    add x1, x1, cli_data_path@PAGEOFF
    str x0, [x1]
.no_cli_data_r:
    ldr x19, [x20, #16]             // argv[2] = .bin file
    mov x0, x19
    mov x1, #O_RDONLY
    mov x2, #0
    mov x16, #SYS_OPEN
    svc #0x80
    b.cs file_error
    mov x21, x0

    mov x0, x21
    adrp x1, code_buf@PAGE
    add x1, x1, code_buf@PAGEOFF
    mov x2, #(MAX_INSNS * 4)
    mov x16, #SYS_READ
    svc #0x80
    b.cs file_error
    lsr x22, x0, #2                 // insn_count = bytes_read / 4

    mov x0, x21
    mov x16, #SYS_CLOSE
    svc #0x80

    adrp x0, insn_count@PAGE
    add x0, x0, insn_count@PAGEOFF
    str x22, [x0]

    bl execute_binary

    mov x0, #0
    mov x16, #SYS_EXIT
    svc #0x80

launch_repl:
    bl repl_loop
    mov x0, #0
    mov x16, #SYS_EXIT
    svc #0x80

show_help:
    mov x0, #1
    adrp x1, help_msg@PAGE
    add x1, x1, help_msg@PAGEOFF
    adrp x2, help_msg_len@PAGE
    add x2, x2, help_msg_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80
    mov x0, #0
    mov x16, #SYS_EXIT
    svc #0x80

show_version:
    mov x0, #1
    adrp x1, ver_msg@PAGE
    add x1, x1, ver_msg@PAGEOFF
    adrp x2, ver_msg_len@PAGE
    add x2, x2, ver_msg_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80
    mov x0, #0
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
prng_state: .quad 0x123456789abcdef0
flag_run: .asciz "-r"
flag_help: .asciz "-h"
flag_help_long: .asciz "--help"
flag_ver: .asciz "-v"
flag_ver_long: .asciz "--version"

.align 3
help_msg_len: .quad (help_msg_end - help_msg)
help_msg: .ascii "BitLang ARM64 Compiler & NEON VM (v3.2)\nUsage:\n  bitc                        Launch interactive REPL\n  bitc <file.bit> [data.csv]  Compile to out.bin and execute\n  bitc -r <file.bin> [data]   Execute precompiled 32-bit binary\n  bitc -h | --help            Show this help message\n  bitc -v | --version         Show version\n"
help_msg_end:

.align 3
ver_msg_len: .quad (ver_msg_end - ver_msg)
ver_msg: .ascii "bitc 3.1 (ARM64 Apple Silicon / NEON SIMD)\n"
ver_msg_end:

.align 3
err_msg_len: .quad (err_msg_end - err_msg)
err_msg: .ascii "Error reading file\n"
err_msg_end:

.section __DATA,__bss
.align 4
vm_vregs:    .space 64              // v0..v3 (4 * 16 bytes)
.align 3
vm_sp:       .space 8               // stack pointer index (0..255)
var_count:   .space 8
vvar_count:  .space 8
arr_count:   .space 8
str_pool_len:.space 8
label_count: .space 8
insn_count:  .space 8
vm_regs:     .space 64              // r0..r7
vm_vars:     .space 512             // 64 x 64-bit named variables
vm_arrays:   .space 8192            // 16 arrays x 64 x 64-bit ints
str_pool:    .space 4096            // string literal pool
vm_stack:    .space 2048            // 256 x 64-bit stack slots
labels_tbl:  .space (MAX_LABELS * 32)
code_buf:    .space (MAX_INSNS * 4)
src_buf:     .space 32768
tok1:        .space 64
tok2:        .space 64
tok3:        .space 64
tok4:        .space 64
cli_data_path: .space 8
data_fd:       .space 8
data_pos:      .space 8
data_len:      .space 8
line_buf:      .space 1024
data_buf:      .space 65536
