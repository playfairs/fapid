.section __TEXT,__text
.globl _main
.p2align 2
_main:
    sub sp, sp, #16
    str x30, [sp]
    bl _sodium_init
    cmp w0, #0
    b.lt test_fail
    adrp x0, key@PAGE
    add x0, x0, key@PAGEOFF
    mov x1, #32
    bl _randombytes_buf
    adrp x0, key@PAGE
    add x0, x0, key@PAGEOFF
    mov x1, #32
    bl _sodium_memzero
    mov w0, #0
    b test_done
test_fail:
    mov w0, #1
test_done:
    ldr x30, [sp]
    add sp, sp, #16
    bl _exit

.section __DATA,__bss
.zerofill __DATA,__bss, key,32,3
