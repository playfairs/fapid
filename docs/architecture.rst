Architecture
============

FAPID is organized around a small AArch64 entrypoint and focused assembly
modules.  ``src/main.asm`` owns command dispatch, container streaming,
password prompting, and output safety.  CLI help and version modules are
separate.

Subsystem flow
--------------

Encryption
~~~~~~~~~~

The input is classified as file or directory.  Directory inputs are tarred,
optional Zstandard streaming compresses the payload, F_ANNIHILATOR derives
a key and encrypts metadata and payload, and the container is atomically
renamed into place.

Decryption
~~~~~~~~~~

The header is validated, the password is derived, and secret-stream chunks
are verified.  Payload plaintext remains in temporary storage until the final
tag passes.  Only then is a file renamed or a directory archive extracted.

External boundary
-----------------

libsodium supplies Argon2id and XChaCha20-Poly1305.  Zstandard supplies
streaming compression.  macOS system calls and tar supply filesystem and
archive operations.  No C or scripting implementation is used.
