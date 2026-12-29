Usage
=====

Encrypt
-------

.. code-block:: console

   fapid encrypt document.pdf
   fapid encrypt document.pdf -o secret.fap
   fapid encrypt ./my-project/ --compression

Decryption
----------

.. code-block:: console

   fapid decrypt document.fap
   fapid decrypt secret.fap --output ./restored/

Inspect
-------

.. code-block:: console

   fapid inspect secret.fap

Options
-------

``-o, --output``
   Output path.

``-p, --password``
   Enable hidden interactive password prompting.

``-r, --recursive``
   Recursively process directory targets.  Directory targets are recursive
   by default.

``-c, --compression``
   Enable Zstandard compression.

``--no-compression``
   Disable Zstandard compression.

``-f, --force``
   Permit output replacement.

``-v, --verbose``
   Show detailed operation information.

``-q, --quiet``
   Suppress nonessential output.

Exit codes
----------

0 success, 2 argument error, 3 missing input, 4 password error, 5 unsafe
symlink, 6 existing output, 7 authentication failure, 8 invalid container,
and 9 internal operation failure.
