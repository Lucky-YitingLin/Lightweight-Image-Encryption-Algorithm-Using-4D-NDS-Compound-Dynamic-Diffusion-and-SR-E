function results = reproduce_security_metrics(input_path, output_dir)
%REPRODUCE_SECURITY_METRICS Encrypt one image and compute paper-style metrics.
%
% Paper mapping: Section IV-B/C, Tables 1-3, Figures 6-7.
% If input_path is empty, a deterministic generated image is used. Published
% test images are not redistributed by this repository; see data/README.md.

setup;
root_dir = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1, input_path = ''; end
if nargin < 2 || isempty(output_dir)
    output_dir = fullfile(root_dir, 'results', 'security_metrics');
end
if ~exist(output_dir, 'dir'), mkdir(output_dir); end

if isempty(input_path)
    plaintext = make_demo_image(256, 256);
    source = 'generated-demo-256';
else
    plaintext = to_grayscale_uint8(imread(input_path));
    source = input_path;
end

cfg = default_config();
[ciphertext, context] = encrypt_4d_ndtd(plaintext, cfg);
recovered = decrypt_4d_ndtd(ciphertext, context, cfg);
assert(isequal(plaintext, recovered), 'Round-trip failed before metric analysis.');

entropy_cipher = information_entropy_uint8(ciphertext);
[plain_h, ~, ~] = adjacent_correlation(plaintext, 'horizontal', 5000, cfg.experiment_seed);
[cipher_h, xh, yh] = adjacent_correlation(ciphertext, 'horizontal', 5000, cfg.experiment_seed);
[plain_v, ~, ~] = adjacent_correlation(plaintext, 'vertical', 5000, cfg.experiment_seed+1);
[cipher_v, ~, ~] = adjacent_correlation(ciphertext, 'vertical', 5000, cfg.experiment_seed+1);
[plain_d, ~, ~] = adjacent_correlation(plaintext, 'diagonal', 5000, cfg.experiment_seed+2);
[cipher_d, ~, ~] = adjacent_correlation(ciphertext, 'diagonal', 5000, cfg.experiment_seed+2);

% Figure 6-style histograms.
fig = figure('Visible','off'); histogram(double(plaintext(:)), -0.5:255.5);
xlabel('Pixel gray value'); ylabel('Frequency'); title('Plain-image histogram');
save_figure_png(fig, fullfile(output_dir, 'histogram_plain.png')); close(fig);
fig = figure('Visible','off'); histogram(double(ciphertext(:)), -0.5:255.5);
xlabel('Pixel gray value'); ylabel('Frequency'); title('Cipher-image histogram');
save_figure_png(fig, fullfile(output_dir, 'histogram_cipher.png')); close(fig);

% Figure 7-style cipher scatter (horizontal representative direction).
fig = figure('Visible','off'); scatter(xh, yh, 5, '.');
xlabel('Pixel x'); ylabel('Adjacent pixel y'); title(sprintf('Cipher horizontal correlation: %.5f', cipher_h));
xlim([0 255]); ylim([0 255]); grid on;
save_figure_png(fig, fullfile(output_dir, 'correlation_cipher_horizontal.png')); close(fig);

imwrite(plaintext, fullfile(output_dir, 'plaintext.png'));
imwrite(ciphertext, fullfile(output_dir, 'ciphertext.png'));
imwrite(recovered, fullfile(output_dir, 'recovered.png'));

results = struct();
results.source = source;
results.entropy_cipher = entropy_cipher;
results.correlation_plain = [plain_h, plain_v, plain_d];
results.correlation_cipher = [cipher_h, cipher_v, cipher_d];
results.paper_reference = paper_reference_values();
save(fullfile(output_dir, 'security_metrics.mat'), 'results');

fprintf('Cipher entropy: %.6f bits\n', entropy_cipher);
fprintf('Cipher correlation [H V D]: [%.5f %.5f %.5f]\n', results.correlation_cipher);
end
