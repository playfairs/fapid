.section __TEXT,__cstring
.globl str_encrypt
str_encrypt:
.asciz "encrypt"
.globl str_decrypt
str_decrypt:
.asciz "decrypt"
.globl str_inspect
str_inspect:
.asciz "inspect"
.globl str_help
str_help:
.asciz "help"
.globl str_version
str_version:
.asciz "version"
.globl str_unknown_command
str_unknown_command:
.asciz "Unknown command"
.globl str_invalid_arg
str_invalid_arg:
.asciz "Invalid command-line argument"
.globl str_output_exists
str_output_exists:
.asciz "Refusing to overwrite existing output"
.globl str_missing_input
str_missing_input:
.asciz "Input file or directory does not exist"
.globl str_password_mismatch
str_password_mismatch:
.asciz "Passwords do not match"
.globl str_unsafe_symlink
str_unsafe_symlink:
.asciz "Refusing to encrypt a symbolic link"
.globl str_encryption_failed
str_encryption_failed:
.asciz "Encryption failed"
.globl str_auth_failed
str_auth_failed:
.asciz "Authentication failed"
.globl str_invalid_container
str_invalid_container:
.asciz "Invalid or unsupported FAP container"
.globl str_magic
str_magic:
.byte 'F','A','P','I','D','0','1',0
.globl str_fap_suffix
str_fap_suffix:
.asciz ".fap"
.globl str_dot
str_dot:
.asciz "."
.globl str_tar
str_tar:
.asciz "tar"
.globl str_tar_create
str_tar_create:
.asciz "-cf"
.globl str_tar_extract
str_tar_extract:
.asciz "-xf"
.globl str_tar_directory
str_tar_directory:
.asciz "-C"
.globl str_tar_path
str_tar_path:
.asciz "/usr/bin/tar"
.globl dev_tty
dev_tty:
.asciz "/dev/tty"
.globl tty_prompt_encrypt1
tty_prompt_encrypt1:
.asciz "Password: "
.globl tty_prompt_encrypt2
tty_prompt_encrypt2:
.asciz "Confirm password: "
.globl tty_prompt_decrypt
tty_prompt_decrypt:
.asciz "Password: "
.globl arg_output_short
arg_output_short:
.asciz "-o"
.globl arg_output_long
arg_output_long:
.asciz "--output"
.globl arg_password_short
arg_password_short:
.asciz "-p"
.globl arg_password
arg_password:
.asciz "--password"
.globl arg_recursive
arg_recursive:
.asciz "-r"
.globl arg_compression
arg_compression:
.asciz "-c"
.globl arg_no_compression
arg_no_compression:
.asciz "--no-compression"
.globl arg_force_short
arg_force_short:
.asciz "-f"
.globl arg_force
arg_force:
.asciz "--force"
.globl arg_verbose
arg_verbose:
.asciz "-v"
.globl arg_quiet
arg_quiet:
.asciz "-q"
.globl arg_help
arg_help:
.asciz "--help"
.globl arg_version
arg_version:
.asciz "--version"
.globl inspect_format
inspect_format:
.asciz "Format version: %u\nEncryption algorithm: XChaCha20-Poly1305\nContainer size: %llu\n"
.globl inspect_kdf
inspect_kdf:
.asciz "KDF: Argon2id\nKDF operations: %u\nKDF memory: %u bytes\n"
.globl inspect_payload
inspect_payload:
.asciz "Plaintext payload size: %llu\nCompression: %u\n"

.section __DATA,__data
.globl container_template
container_template:
.asciz "/tmp/fapid.XXXXXX"
.globl zstd_payload_template
zstd_payload_template:
.asciz "/tmp/fapid-zstd.XXXXXX"
.globl tar_template
tar_template:
.asciz "/tmp/fapid-tar.XXXXXX"
.globl decrypt_payload_template
decrypt_payload_template:
.asciz "/tmp/fapid-decrypt.XXXXXX"
.globl final_output_template
final_output_template:
.asciz "/tmp/fapid-output.XXXXXX"

.section __DATA,__bss
.globl cli_state
.zerofill __DATA,__bss, cli_state,72,3
.globl stat_buffer
.zerofill __DATA,__bss, stat_buffer,256,3
.globl header_buffer
.zerofill __DATA,__bss, header_buffer,128,3
.globl metadata_buffer
.zerofill __DATA,__bss, metadata_buffer,4096,3
.globl metadata_length
.zerofill __DATA,__bss, metadata_length,8,3
.globl password_buffer
.zerofill __DATA,__bss, password_buffer,1024,3
.globl password_confirm_buffer
.zerofill __DATA,__bss, password_confirm_buffer,1024,3
.globl password_length
.zerofill __DATA,__bss, password_length,8,3
.globl key_buffer
.zerofill __DATA,__bss, key_buffer,32,3
.globl salt_buffer
.zerofill __DATA,__bss, salt_buffer,16,3
.globl stream_header
.zerofill __DATA,__bss, stream_header,24,3
.globl secretstream_state
.zerofill __DATA,__bss, secretstream_state,64,3
.globl cipher_chunk
.zerofill __DATA,__bss, cipher_chunk,65553,3
.globl io_buffer
.zerofill __DATA,__bss, io_buffer,65536,3
.globl zstd_output_buffer
.zerofill __DATA,__bss, zstd_output_buffer,131072,3
.globl container_output
.zerofill __DATA,__bss, container_output,4096,3
.globl target_output
.zerofill __DATA,__bss, target_output,4096,3
.globl decrypted_name
.zerofill __DATA,__bss, decrypted_name,4096,3
.globl tag_buffer
.zerofill __DATA,__bss, tag_buffer,8,3
.globl tar_argv
.zerofill __DATA,__bss, tar_argv,64,3
.globl tar_extract_argv
.zerofill __DATA,__bss, tar_extract_argv,64,3
.globl wait_status
.zerofill __DATA,__bss, wait_status,8,3
