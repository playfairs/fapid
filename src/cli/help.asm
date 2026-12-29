.section __TEXT,__text
.globl _fapid_help
.p2align 2
_fapid_help:
    sub sp, sp, #16
    str x30, [sp]
    adrp x0, help_text@PAGE
    add x0, x0, help_text@PAGEOFF
    bl _puts
    mov w0, #0
    ldr x30, [sp]
    add sp, sp, #16
    ret
.section __TEXT,__cstring
help_text:
.ascii "FAPID - An AArch64 file encryption utility, to test Assembly.\n"
.ascii "Usage:\n"
.ascii "  fapid encrypt <path> [-o <path>] [-p] [-r] [-c|--no-compression] [-f] [-v] [-q]\n"
.ascii "  fapid decrypt <container.fap> [-o <path>] [-p] [-f] [-v] [-q]\n"
.ascii "  fapid inspect <container.fap>\n"
.ascii "  fapid help\n"
.ascii "  fapid version\n"
.ascii "\nOptions:\n"
.ascii "  -o, --output <path>       Output path\n"
.ascii "  -p, --password            Prompt for password\n"
.ascii "  -r, --recursive           Recursively process directories\n"
.ascii "  -c, --compression         Enable Zstandard compression\n"
.ascii "  --no-compression          Disable compression\n"
.ascii "  -f, --force               Allow overwriting existing output\n"
.ascii "  -v, --verbose             Display detailed operation information\n"
.ascii "  -q, --quiet               Suppress nonessential output\n"
.ascii "  --help                    Display help\n"
.ascii "  --version                 Display version\n"
.asciz ""
