function results = reproduce_key_sensitivity(output_dir)
%REPRODUCE_KEY_SENSITIVITY Compare 4D-NDS trajectories under a 1e-17 perturbation.
%
% Paper mapping: Section IV-D-1 and Figure 8. This experiment tests the raw
% chaotic system rather than the plaintext-hash perturbation.

setup;
root_dir = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1 || isempty(output_dir)
    output_dir = fullfile(root_dir, 'results', 'key_sensitivity');
end
if ~exist(output_dir, 'dir'), mkdir(output_dir); end
cfg = default_config();

state_a = cfg.initial_state;
state_b = cfg.initial_state;
state_b(1) = state_b(1) + 1e-17;
num_samples = 200;
seq_a = nds4_generate(num_samples, state_a, cfg.sigma, cfg.epsilon, 0);
seq_b = nds4_generate(num_samples, state_b, cfg.sigma, cfg.epsilon, 0);

fig = figure('Visible','off');
plot(1:num_samples, seq_a(1,:), '-', 1:num_samples, seq_b(1,:), '--');
xlabel('t'); ylabel('x_1(t)'); legend('x_1(1)=0.1', 'x_1(1)=0.1+10^{-17}');
title('4D-NDS initial-value sensitivity'); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure8_key_sensitivity.png')); close(fig);

results = struct('delta', 1e-17, 'max_abs_difference', max(abs(seq_a(1,:) - seq_b(1,:))));
save(fullfile(output_dir, 'key_sensitivity.mat'), 'results');
end
