.include "include/constants.asm"
.section __TEXT,__text
.globl zstd_decompress_file
zstd_decompress_file:
    sub sp, sp, #128
    str x30, [sp]
    mov x19, x0
    mov x20, x1
    bl _ZSTD_createDStream
    mov x21, x0
    cbz x21, zstd_decompress_error
    mov x0, x21
    bl _ZSTD_initDStream
    mov x0, x19
    mov w1, #0
    bl _open
    cmp w0, #0
    b.lt zstd_decompress_error
    mov w22, w0
zstd_decompress_loop:
    mov x0, x22
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    mov x2, #65536
    bl _read
    cmp w0, #0
    b.le zstd_decompress_finish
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
    bl _ZSTD_decompressStream
    ldr x23, [sp, #16]
    cmp x23, #0
    b.eq zstd_decompress_continue
    mov x0, x20
    adrp x1, zstd_output_buffer@PAGE
    add x1, x1, zstd_output_buffer@PAGEOFF
    mov x2, x23
    bl _write
zstd_decompress_continue:
    add sp, sp, #64
    b zstd_decompress_loop
zstd_decompress_finish:
    mov x0, x22
    bl _close
    mov x0, x21
    bl _ZSTD_freeDStream
    mov w0, #0
    b zstd_decompress_done
zstd_decompress_error:
    mov w0, #1
zstd_decompress_done:
    ldr x30, [sp]
    add sp, sp, #128
    ret
