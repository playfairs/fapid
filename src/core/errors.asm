.section __TEXT,__text
.globl _core_error
.p2align 2
_core_error:
    sub sp, sp, #16
    str x30, [sp]
    bl _puts
    mov w0, #1
    ldr x30, [sp]
    add sp, sp, #16
    ret
