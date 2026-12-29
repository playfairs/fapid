.include "include/constants.asm"
.section __TEXT,__text
.globl _main
.p2align 2
_main:
    sub sp, sp, #16
    str x30, [sp]
    bl _cli_dispatch
    bl _exit
