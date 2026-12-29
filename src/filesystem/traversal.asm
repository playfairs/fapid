.section __TEXT,__text
.globl _filesystem_open_directory
.p2align 2
_filesystem_open_directory:
    sub sp, sp, #16
    str x30, [sp]
    bl _opendir
    ldr x30, [sp]
    add sp, sp, #16
    ret
