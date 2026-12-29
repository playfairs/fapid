.section __TEXT,__text
.globl _main
.p2align 2
_main:
    bl _ZSTD_createCStream
    cbz x0, compression_test_fail
    mov x19, x0
    bl _ZSTD_freeCStream
    mov w0, #0
    bl _exit
compression_test_fail:
    mov w0, #1
    bl _exit
