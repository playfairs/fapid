.section __TEXT,__text
.globl _core_log
.p2align 2
_core_log:
    sub sp, sp, #16
    str x30, [sp]
    bl _puts
    ldr x30, [sp]
    add sp, sp, #16
    ret
