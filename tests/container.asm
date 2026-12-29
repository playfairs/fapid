.include "include/constants.asm"
.section __TEXT,__text
.globl _main
.p2align 2
_main:
    adrp x0, test_header@PAGE
    add x0, x0, test_header@PAGEOFF
    mov w1, #1
    str w1, [x0, #8]
    ldr w0, [x0, #8]
    cmp w0, #1
    b.ne container_test_fail
    mov w0, #0
    bl _exit
container_test_fail:
    mov w0, #1
    bl _exit
.section __DATA,__bss
.zerofill __DATA,__bss, test_header,128,3
