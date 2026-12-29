.include "include/constants.asm"
.section __TEXT,__text
.globl prompt_password_confirm
.globl prompt_password_hidden
.globl prompt_password_decrypt
prompt_password_confirm:
    sub sp, sp, #16
    str x30, [sp]
    bl _sodium_init
    cmp w0, #0
    b.gt password_error
    adrp x0, tty_prompt_encrypt1@PAGE
    add x0, x0, tty_prompt_encrypt1@PAGEOFF
    adrp x1, password_buffer@PAGE
    add x1, x1, password_buffer@PAGEOFF
    bl prompt_password_hidden
    mov w19, w0
    cmp w19, #0
    b.lt password_error
    adrp x0, tty_prompt_encrypt2@PAGE
    add x0, x0, tty_prompt_encrypt2@PAGEOFF
    adrp x1, password_confirm_buffer@PAGE
    add x1, x1, password_confirm_buffer@PAGEOFF
    bl prompt_password_hidden
    mov w20, w0
    cmp w20, #0
    b.lt password_error
    cmp w19, w20
    b.ne password_mismatch
    adrp x0, password_buffer@PAGE
    add x0, x0, password_buffer@PAGEOFF
    adrp x1, password_confirm_buffer@PAGE
    add x1, x1, password_confirm_buffer@PAGEOFF
    mov x2, x19
    bl _memcmp
    cbnz w0, password_mismatch
    adrp x0, password_length@PAGE
    add x0, x0, password_length@PAGEOFF
    str w19, [x0]
    mov w0, #0
    b password_done
password_mismatch:
    adrp x0, str_password_mismatch@PAGE
    add x0, x0, str_password_mismatch@PAGEOFF
    bl _puts
    mov w0, #1
    b password_done
password_error:
    mov w0, #1
password_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret

prompt_password_hidden:
    sub sp, sp, #16
    str x30, [sp]
    mov x19, x0
    mov x20, x1
    adrp x0, dev_tty@PAGE
    add x0, x0, dev_tty@PAGEOFF
    mov w1, #2
    bl _open
    cmp w0, #0
    b.lt prompt_stdin
    mov w21, w0
    mov w22, #0
    b prompt_tty
prompt_stdin:
    mov w21, #0
prompt_tty:
    mov x0, x19
    mov x1, x21
    mov x2, #0
    bl _write
    sub sp, sp, #80
    mov x0, x21
    mov x1, sp
    bl _tcgetattr
    cmp w0, #0
    b.ne prompt_read
    ldr w0, [sp, #12]
    bic w0, w0, #8
    str w0, [sp, #12]
    mov x0, x21
    mov w1, #2
    mov x2, sp
    bl _tcsetattr
prompt_read:
    mov w19, #0
prompt_read_loop:
    mov x0, x21
    mov x1, sp
    mov x2, #1
    bl _read
    cmp w0, #1
    b.ne prompt_restore
    ldrb w0, [sp]
    cmp w0, #10
    b.eq prompt_restore
    cmp w0, #13
    b.eq prompt_restore
    cmp w19, #1023
    b.ge prompt_read_loop
    strb w0, [x20, x19]
    add w19, w19, #1
    b prompt_read_loop
prompt_restore:
    mov x0, x21
    mov x1, sp
    bl _tcgetattr
    cmp w0, #0
    b.ne prompt_close
    ldr w0, [sp, #12]
    orr w0, w0, #8
    str w0, [sp, #12]
    mov x0, x21
    mov w1, #2
    mov x2, sp
    bl _tcsetattr
prompt_close:
    add sp, sp, #80
    cmp w21, #0
    b.eq prompt_done
    mov w0, w21
    bl _close
prompt_done:
    mov w0, w19
    ldr x30, [sp]
    add sp, sp, #16
    ret


prompt_password_decrypt:
    sub sp, sp, #16
    str x30, [sp]
    bl _sodium_init
    adrp x0, tty_prompt_decrypt@PAGE
    add x0, x0, tty_prompt_decrypt@PAGEOFF
    adrp x1, password_buffer@PAGE
    add x1, x1, password_buffer@PAGEOFF
    bl prompt_password_hidden
    cmp w0, #0
    b.lt prompt_password_decrypt_error
    adrp x1, password_length@PAGE
    add x1, x1, password_length@PAGEOFF
    str w0, [x1]
    mov w0, #0
    b prompt_password_decrypt_done
prompt_password_decrypt_error:
    mov w0, #1
prompt_password_decrypt_done:
    ldr x30, [sp]
    add sp, sp, #16
    ret

.globl _fapid_decrypt
.p2align 2
