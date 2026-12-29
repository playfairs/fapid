.section __TEXT,__text
.globl _main
.p2align 2
_main:
    sub sp, sp, #16
    str x30, [sp]
    mov w0, #1
    bl _cli_dispatch
    cmp w0, #0
    b.ne cli_test_fail
    mov w0, #0
    b cli_test_done
cli_test_fail:
    mov w0, #1
cli_test_done:
    ldr x30, [sp]
    add sp, sp, #16
    bl _exit
