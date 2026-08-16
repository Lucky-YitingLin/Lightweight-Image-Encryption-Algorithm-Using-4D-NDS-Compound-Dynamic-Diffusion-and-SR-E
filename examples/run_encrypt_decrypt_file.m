function result = run_encrypt_decrypt_file(input_path, output_dir)
%RUN_ENCRYPT_DECRYPT_FILE Encrypt and decrypt one image file.
%
% result = run_encrypt_decrypt_file(input_path, output_dir)
%
% RGB input is converted to grayscale as an I/O adaptation; the core paper
% model itself operates on a single H-by-W uint8 plane.

setup;
if nargin < 2 || isempty(output_dir)
    output_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'results', 'file_demo');
end
if ~exist(output_dir, 'dir'), mkdir(output_dir); end

raw = imread(input_path);
plaintext = to_grayscale_uint8(raw);
cfg = default_config();
[ciphertext, context] = encrypt_4d_ndtd(plaintext, cfg);
recovered = decrypt_4d_ndtd(ciphertext, context, cfg);
assert(isequal(plaintext, recovered), 'Round-trip recovery failed.');

imwrite(plaintext, fullfile(output_dir, 'input_gray.png'));
imwrite(ciphertext, fullfile(output_dir, 'ciphertext.png'));
imwrite(recovered, fullfile(output_dir, 'recovered.png'));
save(fullfile(output_dir, 'decryption_context.mat'), 'context');

result = struct('input_path', input_path, 'output_dir', output_dir, ...
    'entropy', information_entropy_uint8(ciphertext), 'round_trip_ok', true);
end
