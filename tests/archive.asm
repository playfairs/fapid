.section __TEXT,__text
.globl _main
.p2align 2
_main:
    adrp x0, safe_entry@PAGE
    add x0, x0, safe_entry@PAGEOFF
    bl _archive_validate_entry
    cmp w0, #1
    b.ne archive_test_fail
    adrp x0, unsafe_entry@PAGE
    add x0, x0, unsafe_entry@PAGEOFF
    bl _archive_validate_entry
    cmp w0, #0
    b.ne archive_test_fail
    mov w0, #0
    bl _exit
archive_test_fail:
    mov w0, #1
    bl _exit
.section __TEXT,__cstring
safe_entry:
.asciz "folder/file.txt"
unsafe_entry:
.asciz "../escape.txt"
