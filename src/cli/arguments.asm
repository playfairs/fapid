.include "include/constants.asm"
.include "include/structures.asm"
.section __TEXT,__text
.globl _cli_dispatch
.p2align 2
_cli_dispatch:
    sub sp, sp, #16
    str x30, [sp]
    mov w19, w0
    mov x20, x1
    cmp w19, #2
    b.lt cli_help
    ldr x0, [x20, #8]
    adrp x1, str_encrypt@PAGE
    add x1, x1, str_encrypt@PAGEOFF
    bl _strcmp
    cbz w0, cli_prepare_encrypt
    ldr x0, [x20, #8]
    adrp x1, str_decrypt@PAGE
    add x1, x1, str_decrypt@PAGEOFF
    bl _strcmp
    cbz w0, cli_prepare_decrypt
    ldr x0, [x20, #8]
    adrp x1, str_inspect@PAGE
    add x1, x1, str_inspect@PAGEOFF
    bl _strcmp
    cbz w0, cli_prepare_inspect
    ldr x0, [x20, #8]
    adrp x1, str_help@PAGE
    add x1, x1, str_help@PAGEOFF
    bl _strcmp
    cbz w0, cli_help
    ldr x0, [x20, #8]
    adrp x1, str_version@PAGE
    add x1, x1, str_version@PAGEOFF
    bl _strcmp
    cbz w0, cli_version
    b cli_unknown
cli_prepare_encrypt:
    mov w21, #1
    mov w22, #1
    b cli_init
cli_prepare_decrypt:
    mov w21, #2
    mov w22, #0
    b cli_init
cli_prepare_inspect:
    mov w21, #3
    mov w22, #0
cli_init:
    adrp x23, cli_state@PAGE
    add x23, x23, cli_state@PAGEOFF
    str xzr, [x23, #STATE_INPUT]
    str xzr, [x23, #STATE_OUTPUT]
    str wzr, [x23, #STATE_RECURSIVE]
    str wzr, [x23, #STATE_FORCE]
    str wzr, [x23, #STATE_VERBOSE]
    str wzr, [x23, #STATE_QUIET]
    str wzr, [x23, #STATE_PASSWORD]
    str w21, [x23, #STATE_COMMAND]
    str w22, [x23, #STATE_COMPRESSION]
    mov w24, #2
cli_arg_loop:
    cmp w24, w19
    b.ge cli_dispatch_ready
    ldr x0, [x20, x24, lsl #3]
    ldrb w1, [x0]
    cmp w1, #45
    b.ne cli_positional
    adrp x1, arg_output_short@PAGE
    add x1, x1, arg_output_short@PAGEOFF
    bl _strcmp
    cbz w0, cli_output
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_output_long@PAGE
    add x1, x1, arg_output_long@PAGEOFF
    bl _strcmp
    cbz w0, cli_output
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_compression@PAGE
    add x1, x1, arg_compression@PAGEOFF
    bl _strcmp
    cbz w0, cli_compression
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_no_compression@PAGE
    add x1, x1, arg_no_compression@PAGEOFF
    bl _strcmp
    cbz w0, cli_no_compression
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_force@PAGE
    add x1, x1, arg_force@PAGEOFF
    bl _strcmp
    cbz w0, cli_force
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_force_short@PAGE
    add x1, x1, arg_force_short@PAGEOFF
    bl _strcmp
    cbz w0, cli_force
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_password@PAGE
    add x1, x1, arg_password@PAGEOFF
    bl _strcmp
    cbz w0, cli_password
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_password_short@PAGE
    add x1, x1, arg_password_short@PAGEOFF
    bl _strcmp
    cbz w0, cli_password
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_verbose@PAGE
    add x1, x1, arg_verbose@PAGEOFF
    bl _strcmp
    cbz w0, cli_verbose
    ldr x0, [x20, x24, lsl #3]
    adrp x1, arg_quiet@PAGE
    add x1, x1, arg_quiet@PAGEOFF
    bl _strcmp
    cbz w0, cli_quiet
    b cli_invalid
cli_positional:
    ldr x0, [x23, #STATE_INPUT]
    cbnz x0, cli_invalid
    ldr x0, [x20, x24, lsl #3]
    str x0, [x23, #STATE_INPUT]
    add w24, w24, #1
    b cli_arg_loop
cli_output:
    add w24, w24, #1
    cmp w24, w19
    b.ge cli_invalid
    ldr x0, [x20, x24, lsl #3]
    str x0, [x23, #STATE_OUTPUT]
    add w24, w24, #1
    b cli_arg_loop
cli_compression:
    mov w0, #1
    str w0, [x23, #STATE_COMPRESSION]
    add w24, w24, #1
    b cli_arg_loop
cli_no_compression:
    str wzr, [x23, #STATE_COMPRESSION]
    add w24, w24, #1
    b cli_arg_loop
cli_force:
    mov w0, #1
    str w0, [x23, #STATE_FORCE]
    add w24, w24, #1
    b cli_arg_loop
cli_password:
    mov w0, #1
    str w0, [x23, #STATE_PASSWORD]
    add w24, w24, #1
    b cli_arg_loop
cli_verbose:
    mov w0, #1
    str w0, [x23, #STATE_VERBOSE]
    str wzr, [x23, #STATE_QUIET]
    add w24, w24, #1
    b cli_arg_loop
cli_quiet:
    mov w0, #1
    str w0, [x23, #STATE_QUIET]
    str wzr, [x23, #STATE_VERBOSE]
    add w24, w24, #1
    b cli_arg_loop
cli_dispatch_ready:
    ldr x0, [x23, #STATE_INPUT]
    cbz x0, cli_help
    cmp w21, #1
    b.eq cli_call_encrypt
    cmp w21, #2
    b.eq cli_call_decrypt
    ldr x0, [x23, #STATE_INPUT]
    bl _fapid_inspect
    b cli_done
cli_call_encrypt:
    ldr x0, [x23, #STATE_INPUT]
    bl _fapid_encrypt
    b cli_done
cli_call_decrypt:
    ldr x0, [x23, #STATE_INPUT]
    bl _fapid_decrypt
    b cli_done
cli_help:
    bl _fapid_help
    mov w0, #0
    b cli_done
cli_version:
    bl _fapid_version
    mov w0, #0
    b cli_done
cli_unknown:
    adrp x0, str_unknown_command@PAGE
    add x0, x0, str_unknown_command@PAGEOFF
    bl _puts
    mov w0, #2
    b cli_done
cli_invalid:
    adrp x0, str_invalid_arg@PAGE
    add x0, x0, str_invalid_arg@PAGEOFF
    bl _puts
    mov w0, #2
cli_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret
