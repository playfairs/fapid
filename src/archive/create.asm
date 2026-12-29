.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl encrypt_directory_impl
encrypt_directory_impl:
    sub sp, sp, #16
    str x30, [sp]
    mov x19, x0
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    mov w1, #2
    str w1, [x0]
    mov w1, #0755
    str w1, [x0, #4]
    mov x1, x19
    bl base_name
    mov x1, x0
    mov x0, x1
    bl _strlen
    adrp x1, metadata_buffer@PAGE
    add x1, x1, metadata_buffer@PAGEOFF
    str w0, [x1, #8]
    mov x0, x19
    bl base_name
    mov x1, x0
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    add x0, x0, #12
    bl copy_c_string
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    ldr w1, [x0, #8]
    add w1, w1, #12
    adrp x0, metadata_length@PAGE
    add x0, x0, metadata_length@PAGEOFF
    str w1, [x0]
    adrp x0, tar_template@PAGE
    add x0, x0, tar_template@PAGEOFF
    bl _mkstemp
    cmp w0, #0
    b.lt encrypt_directory_error
    mov w20, w0
    bl _close
    adrp x0, tar_template@PAGE
    add x0, x0, tar_template@PAGEOFF
    bl build_tar_payload
    cbnz w0, encrypt_directory_error
    adrp x1, cli_state@PAGE
    add x1, x1, cli_state@PAGEOFF
    ldr w0, [x1, #STATE_COMPRESSION]
    cmp w0, #1
    b.ne encrypt_directory_raw
    adrp x0, tar_template@PAGE
    add x0, x0, tar_template@PAGEOFF
    bl zstd_compress_file
    adrp x0, zstd_payload_template@PAGE
    add x0, x0, zstd_payload_template@PAGEOFF
    mov x19, x0
    b encrypt_directory_stream
encrypt_directory_raw:
    adrp x0, tar_template@PAGE
    add x0, x0, tar_template@PAGEOFF
    mov x19, x0
encrypt_directory_stream:
    bl make_container_output
    cbnz w0, encrypt_directory_error
    bl create_container_stream
    mov w0, #0
    b encrypt_directory_done
encrypt_directory_error:
    mov w0, #9
encrypt_directory_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
.globl decrypt_directory_impl
.p2align 2
decrypt_directory_impl:
    sub sp, sp, #16
    str x30, [sp]
    adrp x20, cli_state@PAGE
    add x20, x20, cli_state@PAGEOFF
    ldr x0, [x20, #STATE_OUTPUT]
    cbnz x0, decrypt_directory_output
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    add x0, x0, #12
decrypt_directory_output:
    adrp x1, target_output@PAGE
    add x1, x1, target_output@PAGEOFF
decrypt_directory_copy_loop:
    ldrb w2, [x0]
    strb w2, [x1]
    cbz w2, decrypt_directory_copy_done
    add x0, x0, #1
    add x1, x1, #1
    b decrypt_directory_copy_loop
decrypt_directory_copy_done:
    adrp x0, target_output@PAGE
    add x0, x0, target_output@PAGEOFF
    mov w1, #0755
    bl _mkdir
    adrp x0, tar_extract_argv@PAGE
    add x0, x0, tar_extract_argv@PAGEOFF
    adrp x1, str_tar_path@PAGE
    add x1, x1, str_tar_path@PAGEOFF
    str x1, [x0]
    adrp x1, str_tar_extract@PAGE
    add x1, x1, str_tar_extract@PAGEOFF
    str x1, [x0, #8]
    adrp x1, decrypt_payload_template@PAGE
    add x1, x1, decrypt_payload_template@PAGEOFF
    str x1, [x0, #16]
    adrp x1, str_tar_directory@PAGE
    add x1, x1, str_tar_directory@PAGEOFF
    str x1, [x0, #24]
    adrp x1, target_output@PAGE
    add x1, x1, target_output@PAGEOFF
    str x1, [x0, #32]
    str xzr, [x0, #40]
    bl _archive_extract_tar
    ldr x30, [sp]
    add sp, sp, #16
    ret

copy_c_string:
copy_c_loop:
    ldrb w2, [x1]
    strb w2, [x0]
    cbz w2, copy_c_done
    add x0, x0, #1
    add x1, x1, #1
    b copy_c_loop
copy_c_done:
    ret

build_tar_payload:
    sub sp, sp, #16
    str x30, [sp]
    mov x19, x0
    mov x0, x19
    bl base_name
    mov x20, x0
    mov x24, x19
    adrp x0, tar_argv@PAGE
    add x0, x0, tar_argv@PAGEOFF
    adrp x1, str_tar@PAGE
    add x1, x1, str_tar@PAGEOFF
    str x1, [x0]
    adrp x1, str_tar_create@PAGE
    add x1, x1, str_tar_create@PAGEOFF
    str x1, [x0, #8]
    adrp x1, tar_template@PAGE
    add x1, x1, tar_template@PAGEOFF
    str x1, [x0, #16]
    str x24, [x0, #24]
    str xzr, [x0, #32]
    bl _fork
    cmp w0, #0
    b.lt tar_fork_error
    cbnz w0, tar_wait
    adrp x0, str_tar_path@PAGE
    add x0, x0, str_tar_path@PAGEOFF
    adrp x1, tar_argv@PAGE
    add x1, x1, tar_argv@PAGEOFF
    mov x2, #0
    bl _execve
    mov w0, #127
    bl _exit
tar_wait:
    mov w20, w0
    adrp x1, wait_status@PAGE
    add x1, x1, wait_status@PAGEOFF
    mov w2, #0
    mov w0, w20
    bl _waitpid
    adrp x0, wait_status@PAGE
    add x0, x0, wait_status@PAGEOFF
    ldr w0, [x0]
    cmp w0, #0
    b.eq tar_success
tar_fork_error:
    mov w0, #1
    b tar_done
tar_success:
    mov w0, #0
tar_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
