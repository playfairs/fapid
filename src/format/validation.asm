.include "include/constants.asm"
.section __TEXT,__text
.globl validate_header
validate_header:
    sub sp, sp, #16
    str x30, [sp]
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    adrp x1, str_magic@PAGE
    add x1, x1, str_magic@PAGEOFF
    mov x2, #8
    bl _memcmp
    cbnz w0, validate_header_bad
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    ldr w1, [x0, #8]
    cmp w1, #1
    b.ne validate_header_bad
    ldr w1, [x0, #12]
    cmp w1, #1
    b.ne validate_header_bad
    ldr w1, [x0, #16]
    cmp w1, #1
    b.ne validate_header_bad
    ldr w1, [x0, #20]
    cmp w1, #0
    b.eq validate_header_ok
    cmp w1, #1
    b.ne validate_header_bad
validate_header_ok:
    mov w0, #0
    b validate_header_done
validate_header_bad:
    mov w0, #1
validate_header_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
