# Security Notice

This repository is a research reproduction of an academic image-encryption proposal. It is **not** a production cryptographic library, has not undergone independent security review, and does not provide an authenticated-encryption protocol, key-management protocol, or secure transport format.

The decryption `context` is reproduction metadata required to invert plaintext-associated and reconstructed diffusion state. It should not be interpreted as a standardized key container. The one-byte bitwise seed consistency check is not a MAC and provides no cryptographic authenticity.

If you discover a code defect that affects reproducibility, please report it with the MATLAB version, input dimensions, configuration, and a minimal non-sensitive reproduction case. Do not submit confidential plaintext, keys, or private datasets in public issues.
