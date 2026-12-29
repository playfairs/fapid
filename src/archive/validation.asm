.section __TEXT,__text
.globl _archive_validate_entry
.p2align 2
_archive_validate_entry:
    ldrb w1, [x0]
    cmp w1, #47
    b.eq archive_invalid
archive_validate_loop:
    ldrb w1, [x0]
    cbz w1, archive_valid
    cmp w1, #46
    b.ne archive_validate_next
    ldrb w2, [x0, #1]
    cmp w2, #46
    b.ne archive_validate_next
    ldrb w2, [x0, #2]
    cmp w2, #47
    b.eq archive_invalid
archive_validate_next:
    add x0, x0, #1
    b archive_validate_loop
archive_valid:
    mov w0, #1
    ret
archive_invalid:
    mov w0, #0
    ret
