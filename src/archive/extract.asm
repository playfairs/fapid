.section __TEXT,__text
.globl _archive_extract_tar
.p2align 2
_archive_extract_tar:
    sub sp, sp, #16
    str x30, [sp]
    bl _fork
    cbnz w0, archive_extract_wait
    adrp x0, str_tar_path@PAGE
    add x0, x0, str_tar_path@PAGEOFF
    adrp x1, tar_extract_argv@PAGE
    add x1, x1, tar_extract_argv@PAGEOFF
    mov x2, #0
    bl _execve
    mov w0, #127
    bl _exit
archive_extract_wait:
    mov w20, w0
    adrp x1, wait_status@PAGE
    add x1, x1, wait_status@PAGEOFF
    mov w2, #0
    mov w0, w20
    bl _waitpid
    adrp x0, wait_status@PAGE
    add x0, x0, wait_status@PAGEOFF
    ldr w0, [x0]
    ldr x30, [sp]
    add sp, sp, #16
    ret
