// repl.s - Interactive BitLang REPL in ARM64 Assembly

.include "src/defs.inc"

.global repl_loop

.align 2

repl_loop:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    mov x0, #1
    adrp x1, repl_banner@PAGE
    add x1, x1, repl_banner@PAGEOFF
    adrp x2, repl_banner_len@PAGE
    add x2, x2, repl_banner_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80

.rl_next:
    mov x0, #1
    adrp x1, repl_prompt@PAGE
    add x1, x1, repl_prompt@PAGEOFF
    adrp x2, repl_prompt_len@PAGE
    add x2, x2, repl_prompt_len@PAGEOFF
    ldr x2, [x2]
    mov x16, #SYS_WRITE
    svc #0x80

    // Read line from stdin (fd 0) into src_buf
    mov x0, #0
    adrp x1, src_buf@PAGE
    add x1, x1, src_buf@PAGEOFF
    mov x2, #1023
    mov x16, #SYS_READ
    svc #0x80
    b.cs .rl_done
    cmp x0, #0
    b.le .rl_done

    adrp x1, src_buf@PAGE
    add x1, x1, src_buf@PAGEOFF
    strb wzr, [x1, x0]

    // Check "quit" or "exit"
    mov x0, x1
    bl skip_spaces
    adrp x1, tok1@PAGE
    add x1, x1, tok1@PAGEOFF
    bl read_token

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_quit@PAGE
    add x1, x1, kw_quit@PAGEOFF
    bl str_eq
    cbnz x0, .rl_done

    adrp x0, tok1@PAGE
    add x0, x0, tok1@PAGEOFF
    adrp x1, kw_exit@PAGE
    add x1, x1, kw_exit@PAGEOFF
    bl str_eq
    cbnz x0, .rl_done

    // Compile single line and execute
    bl pass2_compile
    adrp x0, insn_count@PAGE
    add x0, x0, insn_count@PAGEOFF
    ldr x0, [x0]
    cbz x0, .rl_next

    bl execute_binary
    b .rl_next

.rl_done:
    ldp x29, x30, [sp], #16
    ret

.section __DATA,__data
kw_quit: .asciz "quit"
kw_exit: .asciz "exit"

.align 3
repl_banner_len: .quad (repl_banner_end - repl_banner)
repl_banner: .ascii "BitLang Interactive REPL (type 'quit' or 'exit' to leave)\n"
repl_banner_end:

.align 3
repl_prompt_len: .quad (repl_prompt_end - repl_prompt)
repl_prompt: .ascii "bitlang> "
repl_prompt_end:
