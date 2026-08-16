function results = reproduce_plaintext_sensitivity(input_path, output_dir, trials)
%REPRODUCE_PLAINTEXT_SENSITIVITY Repeat one-pixel differential experiments.
%
% Paper mapping: Section IV-D-2 and Figure 9. The paper changes one randomly
% selected pixel by 1 and repeats the NPCR/UACI measurement 50 times.

setup;
root_dir = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1, input_path = ''; end
if nargin < 2 || isempty(output_dir)
    output_dir = fullfile(root_dir, 'results', 'plaintext_sensitivity');
end
if nargin < 3 || isempty(trials), trials = 50; end
if ~exist(output_dir, 'dir'), mkdir(output_dir); end

if isempty(input_path)
    plaintext = make_demo_image(128, 128);
    source = 'generated-demo-128';
else
    plaintext = to_grayscale_uint8(imread(input_path));
    source = input_path;
end
cfg = default_config();
old_state = rng; cleanup = onCleanup(@() rng(old_state)); %#ok<NASGU>
rng(cfg.experiment_seed, 'twister');

base_cipher = encrypt_4d_ndtd(plaintext, cfg);
npcr_values = zeros(1, trials);
uaci_values = zeros(1, trials);
locations = zeros(trials, 2);

for t = 1:trials
    modified = plaintext;
    row = randi(size(plaintext, 1));
    col = randi(size(plaintext, 2));
    locations(t,:) = [row, col];
    modified(row, col) = uint8(mod(double(modified(row, col)) + 1, 256));
    changed_cipher = encrypt_4d_ndtd(modified, cfg);
    [npcr_values(t), uaci_values(t)] = npcr_uaci(base_cipher, changed_cipher);
end

fig = figure('Visible','off');
yyaxis left; plot(1:trials, uaci_values, '-o'); ylabel('UACI (%)');
yyaxis right; plot(1:trials, npcr_values, '-x'); ylabel('NPCR (%)');
xlabel('Trial'); title('One-pixel plaintext sensitivity'); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure9_plaintext_sensitivity.png')); close(fig);

results = struct('source', source, 'npcr', npcr_values, 'uaci', uaci_values, ...
    'locations', locations, 'mean_npcr', mean(npcr_values), 'mean_uaci', mean(uaci_values));
save(fullfile(output_dir, 'plaintext_sensitivity.mat'), 'results');
fprintf('Mean NPCR: %.4f%%; mean UACI: %.4f%% (%d trials).\n', ...
    results.mean_npcr, results.mean_uaci, trials);
end
