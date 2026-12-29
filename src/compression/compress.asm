.include "include/constants.asm"
.section __TEXT,__text
.globl zstd_compress_file
zstd_compress_file:
    sub sp, sp, #128
    str x30, [sp]
    mov x19, x0
    adrp x0, zstd_payload_template@PAGE
    add x0, x0, zstd_payload_template@PAGEOFF
    bl _mkstemp
    cmp w0, #0
    b.lt zstd_compress_error
    mov w20, w0
    bl _ZSTD_createCStream
    mov x21, x0
    cbz x21, zstd_compress_close_error
    mov x0, x21
    bl _ZSTD_initCStream
    mov x0, x19
    mov w1, #0
    bl _open
    cmp w0, #0
    b.lt zstd_compress_close_error
    mov w22, w0
zstd_compress_loop:
    mov x0, x22
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    mov x2, #65536
    bl _read
    cmp w0, #0
    b.le zstd_compress_finish
    mov w23, w0
    sub sp, sp, #64
    adrp x0, io_buffer@PAGE
    add x0, x0, io_buffer@PAGEOFF
    str x0, [sp, #24]
    mov x0, x23
    str x0, [sp, #32]
    str xzr, [sp, #40]
    adrp x0, zstd_output_buffer@PAGE
    add x0, x0, zstd_output_buffer@PAGEOFF
    str x0, [sp]
    mov x0, #131072
    str x0, [sp, #8]
    str xzr, [sp, #16]
    mov x0, x21
    mov x1, sp
    add x2, sp, #24
    mov x3, #0
    bl _ZSTD_compressStream2
    ldr x23, [sp, #16]
    cmp x23, #0
    b.eq zstd_compress_continue
    mov x0, x20
    adrp x1, zstd_output_buffer@PAGE
    add x1, x1, zstd_output_buffer@PAGEOFF
    mov x2, x23
    bl _write
zstd_compress_continue:
    add sp, sp, #64
    b zstd_compress_loop
zstd_compress_finish:
    mov x0, x22
    bl _close
zstd_compress_end_loop:
    sub sp, sp, #64
    adrp x0, zstd_output_buffer@PAGE
    add x0, x0, zstd_output_buffer@PAGEOFF
    str x0, [sp]
    mov x0, #131072
    str x0, [sp, #8]
    str xzr, [sp, #16]
    str xzr, [sp, #24]
    str xzr, [sp, #32]
    str xzr, [sp, #40]
    mov x0, x21
    mov x1, sp
    add x2, sp, #24
    mov x3, #2
    bl _ZSTD_compressStream2
    mov x24, x0
    ldr x23, [sp, #16]
    cmp x23, #0
    b.eq zstd_compress_end_check
    mov x0, x20
    adrp x1, zstd_output_buffer@PAGE
    add x1, x1, zstd_output_buffer@PAGEOFF
    mov x2, x23
    bl _write
zstd_compress_end_check:
    add sp, sp, #64
    cmp x24, #0
    b.ne zstd_compress_end_loop
    mov x0, x21
    bl _ZSTD_freeCStream
    mov x0, x20
    bl _close
    mov w0, #0
    b zstd_compress_done
zstd_compress_close_error:
    mov x0, x21
    cbz x0, zstd_compress_error
    bl _ZSTD_freeCStream
zstd_compress_error:
    mov w0, #1
zstd_compress_done:
    ldr x30, [sp]
    add sp, sp, #128
    ret
