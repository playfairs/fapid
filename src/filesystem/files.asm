.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl build_file_metadata
.globl base_name
.globl make_container_output
build_file_metadata:
    sub sp, sp, #16
    str x30, [sp]
    adrp x0, stat_buffer@PAGE
    add x0, x0, stat_buffer@PAGEOFF
    mov x1, x19
    bl _lstat
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    mov w1, #1
    str w1, [x0]
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    ldrh w1, [x1, #4]
    and w1, w1, #0777
    str w1, [x0, #4]
    mov x1, x19
    bl base_name
    mov x2, x0
    mov x0, x2
    bl _strlen
    adrp x1, metadata_buffer@PAGE
    add x1, x1, metadata_buffer@PAGEOFF
    str w0, [x1, #8]
    adrp x2, metadata_buffer@PAGE
    add x2, x2, metadata_buffer@PAGEOFF
    add x2, x2, #12
    mov x0, x2
    mov x1, x19
    bl base_name_copy
    adrp x0, metadata_buffer@PAGE
    add x0, x0, metadata_buffer@PAGEOFF
    ldr w1, [x0, #8]
    add w1, w1, #12
    adrp x0, metadata_length@PAGE
    add x0, x0, metadata_length@PAGEOFF
    str w1, [x0]
    ldr x30, [sp]
    add sp, sp, #16
    ret

base_name:
    mov x1, x0
    mov x2, x0
base_name_loop:
    ldrb w3, [x1]
    cbz w3, base_name_done
    cmp w3, #47
    b.ne base_name_next
    add x2, x1, #1
base_name_next:
    add x1, x1, #1
    b base_name_loop
base_name_done:
    mov x0, x2
    ret

base_name_copy:
    mov x2, x0
    mov x0, x1
    bl base_name
    mov x1, x0
    mov x0, x2
base_name_copy_loop:
    ldrb w2, [x1]
    strb w2, [x0]
    cbz w2, base_name_copy_done
    add x0, x0, #1
    add x1, x1, #1
    b base_name_copy_loop
base_name_copy_done:
make_container_output:
    adrp x20, cli_state@PAGE
    add x20, x20, cli_state@PAGEOFF
    ldr x0, [x20, #STATE_OUTPUT]
    cbnz x0, copy_custom_output
    ldr x0, [x20, #STATE_INPUT]
    bl base_name
    mov x1, x0
    adrp x0, container_output@PAGE
    add x0, x0, container_output@PAGEOFF
copy_output_loop:
    ldrb w2, [x1]
    strb w2, [x0]
    cbz w2, copy_output_done
    add x0, x0, #1
    add x1, x1, #1
    b copy_output_loop
copy_custom_output:
    mov x1, x0
    adrp x0, container_output@PAGE
    add x0, x0, container_output@PAGEOFF
copy_custom_loop:
    ldrb w2, [x1]
    strb w2, [x0]
    cbz w2, copy_output_done
    add x0, x0, #1
    add x1, x1, #1
    b copy_custom_loop
copy_output_done:
    ldr x0, [x20, #STATE_OUTPUT]
    cbnz x0, check_output_exists
    adrp x0, container_output@PAGE
    add x0, x0, container_output@PAGEOFF
    mov x1, x0
    bl _strlen
    adrp x1, container_output@PAGE
    add x1, x1, container_output@PAGEOFF
    add x1, x1, x0
    mov x2, x1
find_dot_loop:
    cmp x2, x1
    b.eq add_fap_extension
find_dot_last:
    sub x2, x2, #1
    ldrb w3, [x2]
    cmp w3, #46
    b.eq replace_extension
    cmp x2, x1
    b.eq add_fap_extension
    b find_dot_loop
replace_extension:
    mov w3, #0
    strb w3, [x2]
add_fap_extension:
    adrp x0, container_output@PAGE
    add x0, x0, container_output@PAGEOFF
    bl _strlen
    adrp x1, container_output@PAGE
    add x1, x1, container_output@PAGEOFF
    add x1, x1, x0
    adrp x0, str_fap_suffix@PAGE
    add x0, x0, str_fap_suffix@PAGEOFF
    mov x2, x0
append_suffix_loop:
    ldrb w0, [x2]
    strb w0, [x1]
    cbz w0, check_output_exists
    add x1, x1, #1
    add x2, x2, #1
    b append_suffix_loop
check_output_exists:
    adrp x0, container_output@PAGE
    add x0, x0, container_output@PAGEOFF
    adrp x1, stat_buffer@PAGE
    add x1, x1, stat_buffer@PAGEOFF
    bl _lstat
    cmp w0, #0
    b.ne output_available
    ldr w0, [x20, #STATE_FORCE]
    cbz w0, output_exists
output_available:
    mov w0, #0
    ret
output_exists:
    adrp x0, str_output_exists@PAGE
    add x0, x0, str_output_exists@PAGEOFF
    bl _puts
    mov w0, #1
    ret
