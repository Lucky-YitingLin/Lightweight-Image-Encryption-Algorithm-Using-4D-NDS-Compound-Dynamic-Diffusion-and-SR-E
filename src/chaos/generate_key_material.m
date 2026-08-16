function material = generate_key_material(H, W, plcs_info, cfg)
%GENERATE_KEY_MATERIAL Convert 4D-NDS sequences into cipher control material.
%
% material = generate_key_material(H, W, plcs_info, cfg)
%
% Paper mapping:
%   Eq. (10): Kpr, Kpc for dynamic circular permutation.
%   Eq. (12): Kd1, Kd2 for dynamic bitwise diffusion.
%   Eq. (15)-(16): Da, Db, Dc, Dd for row-column diffusion.
%   Eq. (19): Kc for final XOR confusion.
%
% Paper-derived corrections:
%   * sort indices, rather than sorted floating-point values, are used as
%     circshift distances because MATLAB circshift requires integer shifts;
%   * Eq. (15)-(16) values are floored before byte modular reduction;
%   * Da and Dc retain only odd byte values so multiplication is invertible
%     modulo 256; obvious reshape-variable typos in Eq. (16) are corrected.
%
% See docs/IMPLEMENTATION_NOTES.md for the rationale and exact deviations.

N = H * W;
num_samples = max(cfg.minimum_sequence_length, cfg.sequence_factor * N + H + W);
[seq, ~] = nds4_generate(num_samples, plcs_info.initial_state, ...
    plcs_info.sigma, plcs_info.epsilon, cfg.burn_in);

% Eq. (10): the printed sort output is not a valid circshift amount. The
% permutation indices are the executable MATLAB interpretation.
[~, material.Kpr] = sort(seq(1, 1:H), 'ascend');
[~, material.Kpc] = sort(seq(1, end-W+1:end), 'ascend');
material.Kpr = double(material.Kpr(:));
material.Kpc = double(material.Kpc(:));

% Eq. (12).
material.Kd1 = chaotic_to_byte(seq(2, 1:N), 1e6);
material.Kd2 = chaotic_to_byte(seq(2, end-N+1:end), 1e5);
material.Kd1 = material.Kd1(:);
material.Kd2 = material.Kd2(:);

% Eq. (15)-(16). Odd multiplicative coefficients are necessary and sufficient
% for a multiplicative inverse modulo 256.
q1 = chaotic_to_byte(seq(1, :), 1e6);
q3 = chaotic_to_byte(seq(3, :), 1e6);
odd1 = q1(mod(double(q1), 2) == 1);
odd3 = q3(mod(double(q3), 2) == 1);
if numel(odd1) < N || numel(odd3) < N
    error(['Not enough odd Da/Dc coefficients were generated. Increase ' ...
        'cfg.sequence_factor and rerun.']);
end

material.Da = reshape(odd1(1:N), H, W);
material.Db = reshape(chaotic_to_byte(seq(2, 1:N), 1e6), H, W);
material.Dc = reshape(odd3(1:N), H, W);
material.Dd = reshape(chaotic_to_byte(seq(4, 1:N), 1e6), H, W);
material.Kc = reshape(chaotic_to_byte(seq(4, 1:N), 1e5), H, W);

material.sequence_length = num_samples;
end
