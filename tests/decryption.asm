.section __TEXT,__text
.globl _main
.p2align 2
_main:
    bl _core_initialize
    cmp w0, #0
    b.ne decryption_test_fail
    mov w0, #0
    bl _exit
decryption_test_fail:
    mov w0, #1
    bl _exit
