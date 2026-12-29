.section __TEXT,__text
.globl _main
.p2align 2
_main:
    adrp x0, missing_path@PAGE
    add x0, x0, missing_path@PAGEOFF
    mov w1, #0
    bl _access
    cmp w0, #0
    b.eq filesystem_test_fail
    mov w0, #0
    bl _exit
filesystem_test_fail:
    mov w0, #1
    bl _exit
.section __TEXT,__cstring
missing_path:
.asciz "/tmp/fapid-no-such-file"
