# Implementation Notes and Reproduction Decisions

## Reproduction principle

The supplied paper is treated as the highest-level specification. When a formula can be implemented literally, the code follows it. When the printed formula is not executable, internally inconsistent, or insufficient to define decryption, the code uses the smallest compatibility interpretation needed for a deterministic, reversible implementation and documents that interpretation here.

These choices are **not claimed to be the authors' unpublished source code**.

## 1. 4D-NDS, Eq. (2)-(6)

The state update is implemented directly as

```text
x(k+1) = A x(k) + epsilon * sin(2*pi*x(k)) ./ (1 + sigma*x(k).^2)
```

with the matrix in Eq. (2) and the paper's base values `x0=[0.1,0.2,0.3,0.4]`, `sigma=1`, `epsilon=1`.

The paper does not state a transient-discard count for cipher sequence generation. `default_config.m` uses `burn_in=1000` as a reproducible project choice. Dynamical experiment scripts record their own finite-run settings.

## 2. PLCS / plaintext-associated parameters, Eq. (7)-(9)

The SHA-256 digest is represented as 32 bytes `N1..N32`. This is equivalent to splitting the conventional 64-character SHA-256 hex string into 32 two-character groups.

For each group of four digest bytes, the implementation evaluates the printed structure

```text
n_i = mod(N_{4i-3} XOR N_{4i-2} XOR N_{4i-1}, N_{4i}) / (H*W)
```

then applies `n1..n4` to the four initial states and `n5,n6` to `sigma,epsilon` as displayed in Eq. (9).

### Zero modulus

A hash byte can be zero, making the printed modulus undefined. The default `zero_modulus_policy='use256'` interprets the byte-sized modulus domain as 256 in this edge case. Users who prefer strict rejection can set it to `'error'`.

### Image-byte serialization

The paper does not state how a 2-D MATLAB image is serialized before SHA-256. The reconstruction hashes `plaintext(:)`, i.e. MATLAB column-major byte order. This choice affects all plaintext-associated sequences and is therefore explicitly documented.

## 3. Sequence length and material extraction

The paper gives extraction formulas but not a single global chaotic-sequence length. The code generates enough samples to support:

- the first `H` and last `W` samples used by dynamic permutation;
- first and last `H*W` streams for `Kd1/Kd2`;
- at least `H*W` odd samples for both `Da` and `Dc`;
- full `H*W` matrices for `Db`, `Dd`, and `Kc`.

The default is `max(4096, 4*N + H + W)`, where `N=H*W`. If an unusual sequence yields too few odd multipliers, the code fails explicitly rather than silently recycling values.

## 4. Dynamic permutation, Eq. (10)-(11)

The paper writes `Kpr=sort(x1(...))` / `Kpc=sort(x1(...))`, then uses `Kpr(i)` and `Kpc(j)` as `circshift` amounts. Chaotic values are real numbers and cannot be passed directly as MATLAB shift distances.

The reproduction therefore uses the **indices returned by sorting**. They are deterministic integer controls derived from the same chaotic samples. This is a compatibility correction, not a claim about an unreleased implementation.

## 5. Dynamic bitwise diffusion, Eq. (12)-(14)

Eq. (12) is implemented directly with floor, scaling, and modulo-256 conversion.

The printed Eq. (13)-(14) is not a complete invertible recurrence: the displayed `sum(i)` expression is malformed, and Eq. (14) shows `Kd2(1)` for every subsequent pixel. To preserve the paper's stated ingredients with minimal invention, `paper-reconstruction-v1` uses:

1. `seed = mod(sum(C1(2:end)),256)`, corresponding to the paper's first-pixel sum excluding `C1(1)`;
2. first pixel: `C2(1) = C1(1) XOR Kd1(1) XOR mod(seed + Kd2(1),256)`;
3. before processing position `i>1`, update `sum_state = mod(sum_state - C1(i-1),256)`;
4. use the generated `Kd2(i)` at position `i`;
5. `a dot-times b` is implemented as `mod(a+b,256)` exactly as defined below Eq. (13).

The one-byte `seed` is placed in an explicit decryption context. The paper does not define how a receiver obtains plaintext-associated state, so the repository does not hide that missing protocol assumption.

The seed check is an **internal consistency check, not cryptographic authentication**. It is enabled by default and explicitly disabled in cropping/noise experiments, where ciphertext corruption is intentional.

## 6. Row-column dynamic diffusion, Eq. (15)-(18)

### Byte conversion and odd multipliers

The displayed Eq. (15)-(16) uses modulo 256 but does not clearly print `floor` for every matrix. Since matrix values must be integer bytes, the reconstruction applies the same floor-and-mod byte conversion used elsewhere.

`Da` and `Dc` retain odd values, consistent with the paper's odd-value condition. This also makes the multiplication invertible modulo 256, because exactly the odd residues have multiplicative inverses mod 256.

Apparent variable-name copy errors in the displayed reshapes are corrected so `Dc` is reshaped from the `x3`-derived odd sequence and `Dd` from `x4`.

### Eq. (18) dependency

Eq. (17) is a left-to-right recurrence within each row. Eq. (18) is described as the complementary row-column diffusion but prints `C3(i,j-1)` while advancing `i`. The expression is invalid at `j=1` and otherwise duplicates a horizontal dependency.

The reconstruction uses `C3(i-1,j)` for the second pass, yielding the stated top-to-bottom column diffusion and a well-defined inverse.

## 7. Final XOR confusion, Eq. (19)

The final byte matrix `Kc` is generated from `x4` with the paper's `10^5` scaling and XORed with the output of the composite diffusion (`C3`), following Eq. (19).

## 8. Decryption context

`encrypt_4d_ndtd` returns:

- the SHA-256 digest needed to reconstruct PLCS parameters;
- the one-byte bitwise diffusion seed introduced by the documented Eq. (13)-(14) reconstruction;
- image dimensions;
- the reconstruction-version identifier.

This is deliberately explicit. It is not presented as a secure key-exchange format, authenticated metadata format, or a protocol specified by the paper.

## 9. Security-analysis implementation choices

- **Lyapunov exponents:** analytical Jacobian + QR accumulation; finite-run values need not exactly match the paper because the paper omits implementation details.
- **0-1 test:** standard correlation-form Gottwald-Melbourne test over multiple `c` values; the random seed and sample counts are recorded.
- **Correlation:** random adjacent pairs with fixed seeds; sample count is explicit because the paper does not give one.
- **Plaintext sensitivity:** increment one random pixel by 1 modulo 256 and compare the two ciphertexts via NPCR/UACI, as described by the paper.
- **Cropping/noise:** deterministic geometries/noise densities reproduce the captions qualitatively; exact crop coordinates are not published.

## 10. What is intentionally not implemented

- DNA encoding or DNA arithmetic: not part of the proposed method.
- Color-channel-specific cipher logic: the proposed equations are reconstructed for one grayscale plane.
- Network/key exchange/authentication: not described by the paper.
- Invented benchmark images, fabricated tables, or substituted paper timing values.
