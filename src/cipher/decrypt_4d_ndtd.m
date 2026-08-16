function [plaintext, trace] = decrypt_4d_ndtd(ciphertext, context, cfg)
%DECRYPT_4D_NDTD Invert the reconstructed 4D-NDTD encryption pipeline.
%
% plaintext = decrypt_4d_ndtd(ciphertext, context, cfg)
%
% The paper describes encryption and robustness experiments but does not give
% a separate decryption algorithm. This function derives the mathematical
% inverse of the executable interpretations used in the corresponding
% encryption modules. See docs/IMPLEMENTATION_NOTES.md.

if nargin < 3 || isempty(cfg)
    cfg = default_config();
end
validate_grayscale_uint8(ciphertext);
[H, W] = size(ciphertext);

required = {'digest', 'bitwise_seed', 'height', 'width', 'reconstruction_version'};
for idx = 1:numel(required)
    if ~isfield(context, required{idx})
        error('Decryption context is missing field: %s', required{idx});
    end
end
if H ~= context.height || W ~= context.width
    error('Ciphertext dimensions do not match the decryption context.');
end
if ~strcmp(context.reconstruction_version, cfg.reconstruction_version)
    error('Context reconstruction version does not match the active config.');
end

plcs = derive_plcs_from_digest(context.digest, H, W, cfg);
material = generate_key_material(H, W, plcs, cfg);

C3 = xor_confuse(ciphertext, material.Kc);
C2 = inverse_row_column_diffuse(C3, material);
verify_seed = true;
if isfield(cfg, 'verify_bitwise_seed')
    verify_seed = logical(cfg.verify_bitwise_seed);
end
C1 = inverse_dynamic_bitwise_diffuse(C2, material, context.bitwise_seed, verify_seed);
plaintext = inverse_dynamic_permute(C1, material);

if nargout >= 2
    trace = struct();
    trace.after_xor_inverse = C3;
    trace.after_row_column_inverse = C2;
    trace.after_bitwise_inverse = C1;
    trace.plcs = plcs;
else
    trace = [];
end
end
