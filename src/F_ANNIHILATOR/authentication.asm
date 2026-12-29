.section __TEXT,__text
.globl _fann_auth_tag_valid
.p2align 2
_fann_auth_tag_valid:
    cmp w0, #0
    b.ne fann_auth_invalid
    cmp w1, #0
    b.ne fann_auth_invalid
    mov w0, #1
    ret
fann_auth_invalid:
    mov w0, #0
    ret
