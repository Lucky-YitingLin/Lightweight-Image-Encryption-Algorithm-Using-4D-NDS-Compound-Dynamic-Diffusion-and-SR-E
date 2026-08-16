function results = benchmark_encryption(image_size, repetitions, output_dir)
%BENCHMARK_ENCRYPTION Measure local encryption/decryption wall-clock time.
%
% The paper states its MATLAB 2022b hardware environment but does not publish
% a timing table in the provided article. This script reports only values
% measured on the current machine and never substitutes paper values.

setup;
root_dir = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1 || isempty(image_size), image_size = 256; end
if nargin < 2 || isempty(repetitions), repetitions = 3; end
if nargin < 3 || isempty(output_dir)
    output_dir = fullfile(root_dir, 'results', 'benchmark');
end
if ~exist(output_dir, 'dir'), mkdir(output_dir); end

cfg = default_config();
plaintext = make_demo_image(image_size, image_size);
enc = zeros(1, repetitions); dec = zeros(1, repetitions);
for k = 1:repetitions
    tic; [ciphertext, context] = encrypt_4d_ndtd(plaintext, cfg); enc(k) = toc;
    tic; recovered = decrypt_4d_ndtd(ciphertext, context, cfg); dec(k) = toc;
    assert(isequal(plaintext, recovered));
end
results = struct('image_size', image_size, 'repetitions', repetitions, ...
    'encryption_seconds', enc, 'decryption_seconds', dec, ...
    'mean_encryption_seconds', mean(enc), 'mean_decryption_seconds', mean(dec));
save(fullfile(output_dir, 'benchmark.mat'), 'results');
fprintf('Mean encryption %.4fs; mean decryption %.4fs (%dx%d).\n', ...
    results.mean_encryption_seconds, results.mean_decryption_seconds, image_size, image_size);
end
