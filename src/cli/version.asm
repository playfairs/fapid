.section __TEXT,__text
.globl _fapid_version
.p2align 2
_fapid_version:
    sub sp, sp, #16
    str x30, [sp]
    adrp x0, version_text@PAGE
    add x0, x0, version_text@PAGEOFF
    bl _puts
    mov w0, #0
    ldr x30, [sp]
    add sp, sp, #16
    ret
.section __TEXT,__cstring
version_text:
.asciz "fapid 1.0.0"
