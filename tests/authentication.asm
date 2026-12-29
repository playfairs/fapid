.section __TEXT,__text
.globl _main
.p2align 2
_main:
    mov w0, #0
    mov w1, #2
    bl _fann_auth_tag_valid
    cmp w0, #0
    b.ne authentication_test_fail
    mov w0, #0
    bl _exit
authentication_test_fail:
    mov w0, #1
    bl _exit
