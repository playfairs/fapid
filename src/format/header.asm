.include "include/constants.asm"
.section __TEXT,__text
.globl _format_write_header
.p2align 2
_format_write_header:
    sub sp, sp, #16
    str x30, [sp]
    bl _write
    ldr x30, [sp]
    add sp, sp, #16
    ret
