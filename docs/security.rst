Security
========

Cryptography
------------

F_ANNIHILATOR uses libsodium Argon2id for password key derivation and
XChaCha20-Poly1305 secret streams for authenticated encryption.  It uses a
16-byte random salt and a 24-byte random stream header.  Argon2id is
configured for 64 MiB and three operations.

Password handling
----------------

Encryption prompts twice.  Decryption prompts once.  Prompts use ``/dev/tty``
and disable terminal echo while reading.  Passwords are not written to the
container or process arguments.  Key and password buffers are zeroed after use
where supported.

Threat assumptions
-----------------

The format protects payload confidentiality and integrity against container
modification.  Header fields are not encrypted and should not contain
filenames or user data.  A weak password remains vulnerable to offline
guessing.  An attacker controlling the local host or process memory can
observe secrets.

Known limitations
----------------

This initial implementation relies on macOS tar for directory archive
creation and extraction.  Archive entry validation and metadata preservation
depend on the platform tar implementation.  Passwords can only be supplied
through hidden terminal prompting, not command-line arguments.
