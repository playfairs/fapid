.section __TEXT,__text
.globl random_salt
.p2align 2
random_salt:
    sub sp, sp, #16
    str x30, [sp]
    adrp x0, salt_buffer@PAGE
    add x0, x0, salt_buffer@PAGEOFF
    mov x1, #16
    bl _randombytes_buf
    ldr x30, [sp]
    add sp, sp, #16
    ret
