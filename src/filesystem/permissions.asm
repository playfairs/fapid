.section __TEXT,__text
.globl _filesystem_chmod
.p2align 2
_filesystem_chmod:
    sub sp, sp, #16
    str x30, [sp]
    bl _chmod
    ldr x30, [sp]
    add sp, sp, #16
    ret
