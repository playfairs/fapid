.include "include/constants.asm"
.section __TEXT,__text
.globl derive_key
.p2align 2
derive_key:
    sub sp, sp, #16
    str x30, [sp]
    bl _sodium_init
    adrp x0, key_buffer@PAGE
    add x0, x0, key_buffer@PAGEOFF
    mov x1, #32
    adrp x2, password_buffer@PAGE
    add x2, x2, password_buffer@PAGEOFF
    adrp x3, password_length@PAGE
    add x3, x3, password_length@PAGEOFF
    ldr w3, [x3]
    adrp x4, salt_buffer@PAGE
    add x4, x4, salt_buffer@PAGEOFF
    mov x5, #3
    mov x6, #67108864
    mov x7, #2
    bl _crypto_pwhash
    ldr x30, [sp]
    add sp, sp, #16
    ret
