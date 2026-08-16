# Contributing

Contributions should preserve traceability to the supplied paper and must not silently change the cipher definition.

Before opening a pull request:

1. Run `setup; run_tests;` in MATLAB.
2. Keep core algorithm changes tied to a paper equation, figure, explicit erratum, or a clearly labeled reproduction assumption.
3. Update `docs/PAPER_TO_CODE.md` and `docs/IMPLEMENTATION_NOTES.md` when an interpretation changes.
4. Do not replace locally computed results with constants from the paper.
5. Do not add DNA, color-channel, neural-network, or other mechanisms unless a separate extension is clearly isolated from the paper reproduction.
6. Do not commit third-party benchmark images without a verified redistribution license.
7. Keep paths repository-relative and avoid machine-specific configuration.

Bug-fix pull requests should state whether they affect the `paper-reconstruction-v1` output stream. If a change alters ciphertext for the same input/configuration, consider introducing a new reconstruction-version label instead of silently changing historical behavior.
