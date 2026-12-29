FAP Container Format
====================

All integers are little-endian.  A container begins with a 128-byte header.

Header layout
-------------

================  ======  =========================================
Offset            Size    Field
================  ======  =========================================
0                 8       Magic ``FAPID01\0``
8                 4       Format version
12                4       Encryption algorithm identifier
16                4       KDF identifier
20                4       Compression identifier
24                4       Reserved flags
28                4       Reserved
32                4       Argon2id operation limit
36                4       Argon2id memory limit
40                16      Random Argon2id salt
56                24      libsodium secret-stream header
80                8       Plaintext metadata length
88                8       Plaintext payload length
96                8       Creation metadata
104               8       Container size
112               16      Reserved
================  ======  =========================================

Payload layout
--------------

The encrypted payload begins at offset 128.  It contains a secret-stream
metadata chunk, followed by payload chunks.  Each ciphertext chunk has a
17-byte libsodium authentication tag overhead.

Metadata
--------

Encrypted metadata starts with a 32-bit kind, 32-bit mode, 32-bit name
length, and UTF-8 name bytes.  Kind 1 is a file and kind 2 is a directory.
The directory payload is a TAR archive and may be Zstandard compressed.

Validation
----------

Readers verify the magic, version, algorithm identifiers, bounds, payload
length, and container size.  Authentication tags are verified before
temporary plaintext is released or an archive is extracted.
