.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl _fapid_encrypt
.globl _fapid_decrypt
.globl _fapid_inspect
_fapid_encrypt:
    sub sp, sp, #16
    str x30, [sp]
    mov x19, x0
    str x19, [sp, #8]
    bl prompt_password_confirm
    cbnz w0, encrypt_return_error
    ldr x19, [sp, #8]
    mov x0, x19
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    bl _lstat
    cmp w0, #0
    b.ne encrypt_missing
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    ldrh w0, [x1, #4]
    and w0, w0, #0xf000
    cmp w0, #0x4000
    b.eq encrypt_directory
    cmp w0, #0xa000
    b.eq encrypt_symlink
    mov x0, x19
    bl encrypt_file_impl
    b encrypt_return
encrypt_directory:
    mov x0, x19
    bl encrypt_directory_impl
    b encrypt_return
encrypt_symlink:
    adrp x0, str_unsafe_symlink@PAGE
    add x0, x0, str_unsafe_symlink@PAGEOFF
    bl _puts
    mov w0, #5
    b encrypt_return
encrypt_missing:
    adrp x0, str_missing_input@PAGE
    add x0, x0, str_missing_input@PAGEOFF
    bl _puts
    mov w0, #3
    b encrypt_return
encrypt_return_error:
    mov w0, #4
encrypt_return:
    ldr x30, [sp]
    add sp, sp, #16
    ret
_fapid_decrypt:
    sub sp, sp, #16
    str x30, [sp]
    bl prompt_password_decrypt
    cbnz w0, decrypt_return_error
    mov x19, x0
    adrp x0, cli_state@PAGE
    add x0, x0, cli_state@PAGEOFF
    ldr x0, [x0, #STATE_INPUT]
    mov w1, #0
    bl _access
    cmp w0, #0
    b.ne decrypt_missing
    adrp x0, cli_state@PAGE
    add x0, x0, cli_state@PAGEOFF
    ldr x0, [x0, #STATE_INPUT]
    mov w1, #0
    bl _open
    cmp w0, #0
    b.lt decrypt_missing
    mov w19, w0
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    mov x2, #128
    bl _read
    cmp w0, #128
    b.ne decrypt_invalid
    bl validate_header
    cbnz w0, decrypt_invalid
    bl derive_key
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    add x1, x1, #56
    adrp x2, key_buffer@PAGE
    add x2, x2, key_buffer@PAGEOFF
    bl _crypto_secretstream_xchacha20poly1305_init_pull
    cbnz w0, decrypt_invalid
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    ldr x21, [x0, #80]
    cmp x21, #4096
    b.hi decrypt_invalid
    add x21, x21, #17
    adrp x0, cipher_chunk@PAGE
    add x0, x0, cipher_chunk@PAGEOFF
    mov x1, x21
    mov w2, w19
    bl _read
    cmp w0, w21
    b.ne decrypt_invalid
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, metadata_buffer@PAGE
    add x1, x1, metadata_buffer@PAGEOFF
    sub sp, sp, #16
    mov x2, sp
    adrp x3, cipher_chunk@PAGE
    add x3, x3, cipher_chunk@PAGEOFF
    mov x4, x21
    mov x5, #0
    mov x6, #0
    mov x7, sp
    add x7, x7, #8
    bl _crypto_secretstream_xchacha20poly1305_pull
    cbnz w0, decrypt_auth_failed_sp
    ldr w0, [sp, #8]
    cmp w0, #0
    b.ne decrypt_auth_failed_sp
    ldr x0, [sp]
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    ldr x2, [x1, #80]
    cmp x0, x2
    b.ne decrypt_auth_failed_sp
    add sp, sp, #16
    adrp x0, decrypt_payload_template@PAGE
    add x0, x0, decrypt_payload_template@PAGEOFF
    bl _mkstemp
    cmp w0, #0
    b.lt decrypt_internal_error
    mov w20, w0
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    ldr x21, [x0, #88]
    mov x22, #0
decrypt_payload_loop:
    cmp x22, x21
    b.ge decrypt_payload_empty
    sub x23, x21, x22
    cmp x23, #65536
    b.ls decrypt_payload_last_size
    mov x23, #65536
decrypt_payload_last_size:
    add x24, x23, #17
    mov x0, x19
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    mov x2, x24
    bl _read
    cmp x0, x24
    b.ne decrypt_auth_failed
    sub sp, sp, #16
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    mov x2, sp
    adrp x3, cipher_chunk@PAGE
    add x3, x3, cipher_chunk@PAGEOFF
    mov x4, x24
    mov x5, #0
    mov x6, #0
    mov x7, sp
    add x7, x7, #8
    bl _crypto_secretstream_xchacha20poly1305_pull
    cbnz w0, decrypt_auth_failed_sp
    ldr w0, [sp, #8]
    add x23, x23, x22
    cmp x23, x21
    b.lt decrypt_payload_tag_message
    cmp w0, #2
    b.ne decrypt_auth_failed_sp
    b decrypt_payload_tag_ok
decrypt_payload_tag_message:
    cmp w0, #0
    b.ne decrypt_auth_failed_sp
decrypt_payload_tag_ok:
    ldr x2, [sp]
    mov x0, x20
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    bl _write
    add sp, sp, #16
    mov x22, x23
    b decrypt_payload_loop
decrypt_payload_empty:
    cmp x21, #0
    b.ne decrypt_payload_finalize
    mov x24, #17
    mov x0, x19
    adrp x1, cipher_chunk@PAGE
    add x1, x1, cipher_chunk@PAGEOFF
    mov x2, #17
    bl _read
    cmp w0, #17
    b.ne decrypt_auth_failed
    sub sp, sp, #16
    adrp x0, secretstream_state@PAGE
    add x0, x0, secretstream_state@PAGEOFF
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    mov x2, sp
    adrp x3, cipher_chunk@PAGE
    add x3, x3, cipher_chunk@PAGEOFF
    mov x4, #17
    mov x5, #0
    mov x6, #0
    mov x7, sp
    add x7, x7, #8
    bl _crypto_secretstream_xchacha20poly1305_pull
    cbnz w0, decrypt_auth_failed_sp
    ldr w0, [sp, #8]
    cmp w0, #2
    b.ne decrypt_auth_failed_sp
    add sp, sp, #16
decrypt_payload_finalize:
    mov x0, x20
    bl _close
    mov x0, x19
    bl _close
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    ldr w0, [x0]
    cmp w0, #2
    b.ne decrypt_file_output
    bl decrypt_directory_impl
    b decrypt_return
decrypt_file_output:
    bl release_file_output
    b decrypt_return
decrypt_auth_failed_sp:
    add sp, sp, #16
decrypt_auth_failed:
    mov x0, x19
    bl _close
    adrp x0, str_auth_failed@PAGE
    add x0, x0, str_auth_failed@PAGEOFF
    bl _puts
    mov w0, #7
    b decrypt_return
decrypt_invalid:
    mov x0, x19
    bl _close
    adrp x0, str_invalid_container@PAGE
    add x0, x0, str_invalid_container@PAGEOFF
    bl _puts
    mov w0, #8
    b decrypt_return
decrypt_missing:
    adrp x0, str_missing_input@PAGE
    add x0, x0, str_missing_input@PAGEOFF
    bl _puts
    mov w0, #3
    b decrypt_return
decrypt_internal_error:
    mov w0, #9
    b decrypt_return

_fapid_inspect:
    sub sp, sp, #16
    str x30, [sp]
    mov x19, x0
    mov w1, #0
    bl _access
    cmp w0, #0
    b.ne inspect_missing
    mov x0, x19
    mov w1, #0
    bl _open
    cmp w0, #0
    b.lt inspect_missing
    mov w19, w0
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    mov x2, #128
    bl _read
    cmp w0, #128
    b.ne inspect_invalid
    bl validate_header
    cbnz w0, inspect_invalid
    mov w0, w19
    bl _close
    adrp x0, inspect_format@PAGE
    add x0, x0, inspect_format@PAGEOFF
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    ldr x1, [x1, #88]
    adrp x2, header_buffer@PAGE
    add x2, x2, header_buffer@PAGEOFF
    ldr w2, [x2, #8]
    adrp x3, header_buffer@PAGE
    add x3, x3, header_buffer@PAGEOFF
    ldr w3, [x3, #12]
    adrp x4, header_buffer@PAGE
    add x4, x4, header_buffer@PAGEOFF
    ldr w4, [x4, #16]
    bl _printf
    adrp x0, inspect_kdf@PAGE
    add x0, x0, inspect_kdf@PAGEOFF
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    ldr w1, [x1, #32]
    ldr w2, [x1, #36]
    bl _printf
    adrp x0, inspect_payload@PAGE
    add x0, x0, inspect_payload@PAGEOFF
    adrp x1, header_buffer@PAGE
    add x1, x1, header_buffer@PAGEOFF
    ldr x1, [x1, #88]
    adrp x2, header_buffer@PAGE
    add x2, x2, header_buffer@PAGEOFF
    ldr w2, [x2, #20]
    bl _printf
    mov w0, #0
    b inspect_done
inspect_missing:
    adrp x0, str_missing_input@PAGE
    add x0, x0, str_missing_input@PAGEOFF
    bl _puts
    mov w0, #3
    b inspect_done
inspect_invalid:
    mov x0, x19
    bl _close
    adrp x0, str_invalid_container@PAGE
    add x0, x0, str_invalid_container@PAGEOFF
    bl _puts
    mov w0, #8
inspect_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
decrypt_return_error:
    mov w0, #4
decrypt_return:
    adrp x0, key_buffer@PAGE
    add x0, x0, key_buffer@PAGEOFF
    mov x1, #32
    bl _sodium_memzero
    ldr x30, [sp]
    add sp, sp, #16
    ret
