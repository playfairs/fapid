.section __TEXT,__text
.globl _main
.p2align 2
_main:
    bl _sodium_init
    cmp w0, #0
    b.lt encryption_test_fail
    mov w0, #0
    bl _exit
encryption_test_fail:
    mov w0, #1
    bl _exit
