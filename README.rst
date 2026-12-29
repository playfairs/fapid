FAPID
=====

FAPID is a native Apple Silicon command-line file encryption utility
implemented in AArch64 assembly. It creates versioned ``.fap`` containers
with F_ANNIHILATOR (Femboy ANNIHILATOR) authenticated encryption.

.. important::

   I mainly made this to test ARM assembly, not for use in production.
   I do not plan to maintain it.

Features
--------

* XChaCha20-Poly1305 authenticated encryption through libsodium
* Argon2id password-based key derivation
* Streaming file encryption and Zstandard compression
* Recursive directory archives through macOS ``tar``
* Hidden terminal password prompts
* Strict container validation and authentication-before-output
* Safe output overwrite controls

Architecture
------------

The executable is assembled from the AArch64 modules in ``src``.  External
libraries provide cryptographic primitives, Zstandard streaming, and
filesystem primitives; FAPID assembly owns command handling, container
layout, authentication flow, and output policy.

Requirements
------------

* Apple Silicon macOS (M Series macs)
* Nix with flakes enabled

.. note::

   Nix is the supported and reproducible build method. Without Nix, install
   Apple Clang and the macOS SDK toolchain, the AArch64 LLVM linker,
   libsodium, Zstandard, and ``just``. macOS ``tar`` is also required for
   directory archive operations.

   Manual dependency checklist:

   * Apple Clang for ARM64 assembly and linking
   * Apple macOS SDK
   * LLVM ``lld`` linker
   * libsodium with Argon2id and XChaCha20-Poly1305 support
   * Zstandard C library
   * macOS ``tar``
   * ``just`` task runner (though you don't actually need this, it just makes it quicker to run stuff)

Nix installation
----------------

Install Nix, enable flakes, and enter the development environment:

.. code-block:: console

   nix develop

Build instructions
------------------

.. code-block:: console

   nix build
   just build

The native executable is a (symbolic link?) available at ``result/bin/fapid``.

Usage
-----

.. code-block:: console

   fapid encrypt document.pdf
   fapid decrypt document.fap
   fapid encrypt ./file-or-folder/ --compression
   fapid decrypt secret.fap --output ./restored/
   fapid inspect secret.fap

CLI reference
-------------

``encrypt`` creates a container. ``decrypt`` authenticates and restores
plaintext. ``inspect`` shows only non-sensitive header fields.

``-o/--output`` selects an output path, ``-p/--password`` enables password
prompting, ``-r/--recursive`` selects directory recursion,
``-c/--compression`` enables Zstandard, ``--no-compression`` disables it,
``-f/--force`` allows overwrite, ``-v/--verbose`` requests detail,
``-q/--quiet`` suppresses optional output, ``--help`` prints help, and
``--version`` prints the version.

Security overview
-----------------

F_ANNIHILATOR (Femboy ANNIHILATOR) derives a 256-bit key with libsodium Argon2id and uses
libsodium XChaCha20-Poly1305 secret streams.  The header is validated before
key use and all decrypted payload remains in temporary storage until the
final authentication tag succeeds.  Passwords are read with terminal echo
disabled and cleared from application buffers after use.


Name origin
-----------

FAPID stands for **Femboy Ass Pounder Information Defense**. FAP expands to
**Femboy Ass Pounder**, and F_ANNIHILATOR expands to **Femboy ANNIHILATOR**.