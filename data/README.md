# Input Data

The paper evaluates the cipher on standard grayscale test images such as **Baboon**, **Male**, **Couple**, **Peppers**, and **Boat**, but the provided PDF does not specify authoritative download URLs, checksums, exact file encodings, or a bundled dataset. This reproduction therefore does **not** redistribute third-party benchmark images or pretend that a similarly named image is byte-identical to the authors' copy.

Place your own legally obtained test images in `data/input/` and pass the path to the relevant experiment function, for example:

```matlab
setup;
reproduce_security_metrics('data/input/Peppers.png');
reproduce_plaintext_sensitivity('data/input/Peppers.png');
reproduce_robustness('data/input/Peppers.png');
```

RGB images are converted to a single `uint8` grayscale plane by `src/util/to_grayscale_uint8.m`. Because the paper describes a grayscale-pixel formulation and does not define an RGB extension, color-channel encryption is intentionally not invented here.

When no input path is provided, the experiment scripts use deterministic generated images from `make_demo_image` only to verify the software pipeline. Results from those generated inputs are **not** presented as reproductions of the paper's published benchmark values.
