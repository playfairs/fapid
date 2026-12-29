.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl create_container_stream
create_container_stream:
    sub sp, sp, #32
    str x30, [sp]
    str x19, [sp, #8]
    adrp x0, container_template@PAGE
    add x0, x0, container_template@PAGEOFF
    bl _mkstemp
    cmp w0, #0
    b.lt create_container_error
    mov w19, w0
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    mov x1, #128
    bl _sodium_memzero
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    adrp x1, str_magic@PAGE
    add x1, x1, str_magic@PAGEOFF
    mov x2, #8
    bl _memcpy
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    mov w1, #1
    str w1, [x0, #8]
    mov w1, #1
    str w1, [x0, #12]
    mov w1, #1
    str w1, [x0, #16]
    adrp x1, cli_state@PAGE
    add x1, x1, cli_state@PAGEOFF
    ldr w2, [x1, #STATE_COMPRESSION]
    str w2, [x0, #20]
    mov w1, #3
    str w1, [x0, #32]
    mov w1, #67108864
    str w1, [x0, #36]
    adrp x1, salt_buffer@PAGE
    add x1, x1, salt_buffer@PAGEOFF
    add x2, x0, #40
    mov x0, x2
    mov x2, #16
    bl _memcpy
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, stream_header@PAGE
    add x1, x1, stream_header@PAGEOFF
    adrp x2, key_buffer@PAGE
    add x2, x2, key_buffer@PAGEOFF
    bl _crypto_secretstream_xchacha20poly1305_init_push
    cbnz w0, create_container_error
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    adrp x1, stream_header@PAGE
    add x1, x1, stream_header@PAGEOFF
    mov x2, #24
    add x0, x0, #56
    bl _memcpy
    mov x0, x19
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    mov x2, #128
    bl _write
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    sub sp, sp, #16
    mov x2, sp
    adrp x3, metadata_buffer@PAGE
    add x3, x3, metadata_buffer@PAGEOFF
    adrp x4, metadata_length@PAGE
    add x4, x4, metadata_length@PAGEOFF
    ldr w4, [x4]
    mov x5, #0
    mov x6, #0
    mov x7, #0
    bl _crypto_secretstream_xchacha20poly1305_push
    cbnz w0, create_container_error_sp
    ldr x2, [sp]
    mov x0, x19
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    bl _write
    add sp, sp, #16
    adrp x0, cli_state@PAGE
    add x0, x0, cli_state@PAGEOFF
    ldr w0, [x0, #STATE_COMPRESSION]
    cmp w0, #1
    b.eq open_zstd_payload
    ldr x0, [sp, #8]
    b open_payload
open_zstd_payload:
    adrp x0, zstd_payload_template@PAGE
    add x0, x0, zstd_payload_template@PAGEOFF
open_payload:
    mov w1, #0
    bl _open
    cmp w0, #0
    b.lt create_container_error
    mov w20, w0
create_payload_loop:
    mov x0, x20
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    mov x2, #65536
    bl _read
    cmp w0, #0
    b.le create_payload_empty
    mov w21, w0
    cmp w21, #65536
    b.eq create_payload_chunk
    mov w22, #2
    b create_payload_push
create_payload_chunk:
    mov w22, #0
create_payload_push:
    sub sp, sp, #16
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    mov x2, sp
    adrp x3, io_buffer@PAGE
    add x3, x3, io_buffer@PAGEOFF
    mov x4, x21
    mov x5, #0
    mov x6, #0
    mov x7, x22
    bl _crypto_secretstream_xchacha20poly1305_push
    cbnz w0, create_container_error_sp
    ldr x2, [sp]
    mov x0, x19
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    bl _write
    add sp, sp, #16
    cmp w21, #65536
    b.ne create_payload_close
    b create_payload_loop
create_payload_empty:
    sub sp, sp, #16
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    mov x2, sp
    mov x3, #0
    mov x4, #0
    mov x5, #0
    mov x6, #0
    mov x7, #2
    bl _crypto_secretstream_xchacha20poly1305_push
    cbnz w0, create_container_error_sp
    ldr x2, [sp]
    mov x0, x19
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    bl _write
    add sp, sp, #16
create_payload_close:
    mov x0, x20
    bl _close
    adrp x1, cli_state@PAGE
    add x1, x1, cli_state@PAGEOFF
    ldr w1, [x1, #STATE_COMPRESSION]
    cmp w1, #1
    b.eq update_payload_zstd_size
    ldr x1, [sp, #8]
    b update_payload_size
update_payload_zstd_size:
    adrp x1, zstd_payload_template@PAGE
    add x1, x1, zstd_payload_template@PAGEOFF
update_payload_size:
    adrp x0, stat_buffer@PAGE
    add x0, x0, stat_buffer@PAGEOFF
    bl _stat
    adrp x0, stat_buffer@PAGE
    add x0, x0, stat_buffer@PAGEOFF
    ldr x1, [x0, #88]
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    str x1, [x0, #88]
    adrp x0, container_template@PAGE
    add x0, x0, container_template@PAGEOFF
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    bl _stat
    adrp x0, stat_buffer@PAGE
    add x0, x0, stat_buffer@PAGEOFF
    ldr x1, [x0, #88]
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    str x1, [x0, #104]
    mov w0, w19
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    mov x2, #128
    mov x3, #0
    bl _pwrite
    mov w0, w19
    bl _close
    adrp x0, container_template@PAGE
    add x0, x0, container_template@PAGEOFF
    adrp x1, container_output@PAGE
    add x1, x1, container_output@PAGEOFF
    bl _rename
    cmp w0, #0
    b.ne create_container_error
    mov w0, #0
    b create_container_done
create_container_error_sp:
    add sp, sp, #16
create_container_error:
    adrp x0, str_encryption_failed@PAGE
    add x0, x0, str_encryption_failed@PAGEOFF
    bl _puts
    mov w0, #1
create_container_done:
    ldr x30, [sp]
    add sp, sp, #32
    ret
