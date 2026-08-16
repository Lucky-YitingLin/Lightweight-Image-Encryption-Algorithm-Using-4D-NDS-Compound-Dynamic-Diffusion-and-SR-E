function results = reproduce_robustness(input_path, output_dir)
%REPRODUCE_ROBUSTNESS Reproduce cropping and salt-and-pepper attack demos.
%
% Paper mapping: Section IV-F, Figures 10-11. The same decryption context from
% the clean encryption is used after ciphertext corruption.

setup;
root_dir = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1, input_path = ''; end
if nargin < 2 || isempty(output_dir)
    output_dir = fullfile(root_dir, 'results', 'robustness');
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
attack_cfg = cfg;
attack_cfg.verify_bitwise_seed = false; % Expected corruption in this experiment.

crop_specs = {'left_strip', 0.125; 'center_square', 0.125; 'center_square', 0.25};
crop_outputs = cell(1, size(crop_specs,1));
for k = 1:size(crop_specs,1)
    attacked = apply_cropping_attack(ciphertext, crop_specs{k,1}, crop_specs{k,2});
    recovered = decrypt_4d_ndtd(attacked, context, attack_cfg);
    crop_outputs{k} = recovered;
    imwrite(attacked, fullfile(output_dir, sprintf('crop_cipher_%d.png', k)));
    imwrite(recovered, fullfile(output_dir, sprintf('crop_recovered_%d.png', k)));
end

noise_levels = [0.01, 0.05, 0.10];
noise_outputs = cell(1, numel(noise_levels));
for k = 1:numel(noise_levels)
    attacked = add_salt_pepper_noise(ciphertext, noise_levels(k), cfg.experiment_seed + k);
    recovered = decrypt_4d_ndtd(attacked, context, attack_cfg);
    noise_outputs{k} = recovered;
    imwrite(attacked, fullfile(output_dir, sprintf('noise_cipher_%02d.png', round(100*noise_levels(k)))));
    imwrite(recovered, fullfile(output_dir, sprintf('noise_recovered_%02d.png', round(100*noise_levels(k)))));
end

results = struct('source', source, 'crop_specs', {crop_specs}, 'noise_levels', noise_levels);
save(fullfile(output_dir, 'robustness_results.mat'), 'results');
fprintf('Robustness images written to %s\n', output_dir);
end
