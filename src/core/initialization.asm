.section __TEXT,__text
.globl _core_initialize
.p2align 2
_core_initialize:
    sub sp, sp, #16
    str x30, [sp]
    bl _sodium_init
    cmp w0, #0
    b.lt core_init_fail
    mov w0, #0
    b core_init_done
core_init_fail:
    mov w0, #1
core_init_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
