.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl release_file_output
release_file_output:
    sub sp, sp, #16
    str x30, [sp]
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    add x0, x0, #12
    adrp x1, decrypted_name@PAGE
    add x1, x1, decrypted_name@PAGEOFF
release_name_loop:
    ldrb w2, [x0]
    strb w2, [x1]
    cbz w2, release_name_done
    add x0, x0, #1
    add x1, x1, #1
    b release_name_loop
release_name_done:
    adrp x20, cli_state@PAGE
    add x20, x20, cli_state@PAGEOFF
    ldr x0, [x20, #STATE_OUTPUT]
    cbnz x0, release_custom_output
    adrp x0, decrypted_name@PAGE
    add x0, x0, decrypted_name@PAGEOFF
    b release_output_ready
release_custom_output:
release_output_ready:
    adrp x1, target_output@PAGE
    add x1, x1, target_output@PAGEOFF
release_custom_copy:
    ldrb w2, [x0]
    strb w2, [x1]
    cbz w2, release_output_check
    add x0, x0, #1
    add x1, x1, #1
    b release_custom_copy
release_output_check:
    adrp x0, target_output@PAGE
    add x0, x0, target_output@PAGEOFF
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    bl _lstat
    cmp w0, #0
    b.ne release_output_available
    ldr w0, [x20, #STATE_FORCE]
    cbz w0, release_output_exists
release_output_available:
    adrp x0, final_output_template@PAGE
    add x0, x0, final_output_template@PAGEOFF
    bl _mkstemp
    cmp w0, #0
    b.lt release_output_error
    mov w21, w0
    adrp x0, header_buffer@PAGE
    add x0, x0, header_buffer@PAGEOFF
    ldr w0, [x0, #20]
    cmp w0, #1
    b.ne release_output_raw
    adrp x0, decrypt_payload_template@PAGE
    add x0, x0, decrypt_payload_template@PAGEOFF
    adrp x1, final_output_template@PAGE
    add x1, x1, final_output_template@PAGEOFF
    mov w22, w21
    bl zstd_decompress_file
    cbnz w0, release_output_error
    b release_output_rename
release_output_raw:
    adrp x0, decrypt_payload_template@PAGE
    add x0, x0, decrypt_payload_template@PAGEOFF
    mov w1, #0
    bl _open
    cmp w0, #0
    b.lt release_output_error
    mov w22, w0
release_copy_loop:
    mov x0, x22
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    mov x2, #65536
    bl _read
    cmp w0, #0
    b.le release_copy_close
    mov x2, x0
    mov x0, x21
    adrp x1, io_buffer@PAGE
    add x1, x1, io_buffer@PAGEOFF
    bl _write
    b release_copy_loop
release_copy_close:
    mov x0, x22
    bl _close
release_output_rename:
    mov x0, x21
    bl _close
    adrp x0, final_output_template@PAGE
    add x0, x0, final_output_template@PAGEOFF
    adrp x1, target_output@PAGE
    add x1, x1, target_output@PAGEOFF
    bl _rename
    cmp w0, #0
    b.ne release_output_error
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    ldr w1, [x0, #4]
    adrp x0, target_output@PAGE
    add x0, x0, target_output@PAGEOFF
    bl _chmod
    mov w0, #0
    b release_output_done
release_output_exists:
    adrp x0, str_output_exists@PAGE
    add x0, x0, str_output_exists@PAGEOFF
    bl _puts
    mov w0, #6
    b release_output_done
release_output_error:
    mov w0, #9
release_output_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
