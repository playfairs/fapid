.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl encrypt_file_impl
encrypt_file_impl:
    sub sp, sp, #32
    str x30, [sp]
    str x19, [sp, #8]
    mov x19, x0
    bl derive_key
    bl random_salt
    adrp x0, stream_header@PAGE
    add x0, x0, stream_header@PAGEOFF
    mov x1, #24
    bl _randombytes_buf
    bl build_file_metadata
    adrp x1, cli_state@PAGE
    add x1, x1, cli_state@PAGEOFF
    ldr w0, [x1, #STATE_COMPRESSION]
    cmp w0, #1
    b.ne encrypt_file_raw
    mov x0, x19
    bl zstd_compress_file
    adrp x1, zstd_payload_template@PAGE
    add x1, x1, zstd_payload_template@PAGEOFF
    mov x19, x1
    b encrypt_file_payload_ready
encrypt_file_raw:
    mov x19, x19
encrypt_file_payload_ready:
    bl make_container_output
    cbnz w0, encrypt_file_output_error
    bl create_container_stream
    b encrypt_file_done
encrypt_file_output_error:
    mov w0, #6
encrypt_file_done:
    adrp x0, key_buffer@PAGE
    add x0, x0, key_buffer@PAGEOFF
    mov x1, #32
    bl _sodium_memzero
    ldr x19, [sp, #8]
    ldr x30, [sp]
    add sp, sp, #32
    ret
