.section __TEXT,__text
.globl _filesystem_mkdir
.p2align 2
_filesystem_mkdir:
    sub sp, sp, #16
    str x30, [sp]
    bl _mkdir
    ldr x30, [sp]
    add sp, sp, #16
    ret
