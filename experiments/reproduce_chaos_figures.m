function results = reproduce_chaos_figures(output_dir, full_run)
%REPRODUCE_CHAOS_FIGURES Reproduce the paper's 4D-NDS dynamical analyses.
%
% Paper mapping: Figure 1 (phase plots), Figure 3 (Lyapunov spectrum),
% Figure 4 (epsilon bifurcation), and Figure 5 (0-1 test trajectory).
%
% full_run=false uses reduced finite-sample settings for a quick check.
% The paper does not report all finite-sample parameters, so every choice is
% written into the returned `results.settings` structure.

setup;
if nargin < 1 || isempty(output_dir)
    output_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'results', 'chaos');
end
if nargin < 2, full_run = false; end
if ~exist(output_dir, 'dir'), mkdir(output_dir); end
cfg = default_config();

if full_run
    phase_n = 30000;
    le_n = 10000;
    eps_values = 0:0.005:2;
    bif_burn = 500;
    bif_keep = 150;
    zero_one_n = 10000;
else
    phase_n = 6000;
    le_n = 3000;
    eps_values = 0:0.02:2;
    bif_burn = 200;
    bif_keep = 50;
    zero_one_n = 3000;
end

% Figure 1: representative phase relations.
seq = nds4_generate(phase_n, cfg.initial_state, cfg.sigma, cfg.epsilon, cfg.burn_in);
fig = figure('Visible', 'off'); scatter(seq(1,:), seq(2,:), 2, '.');
xlabel('x_1'); ylabel('x_2'); title('4D-NDS phase projection x_1-x_2'); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure1_phase_x1_x2.png')); close(fig);
fig = figure('Visible', 'off'); scatter(seq(3,:), seq(4,:), 2, '.');
xlabel('x_3'); ylabel('x_4'); title('4D-NDS phase projection x_3-x_4'); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure1_phase_x3_x4.png')); close(fig);

% Figure 3: QR-based Lyapunov spectrum.
[le_final, le_running] = lyapunov_spectrum_4d_nds(le_n, cfg.initial_state, cfg.sigma, cfg.epsilon, cfg.burn_in);
fig = figure('Visible', 'off'); plot(1:le_n, le_running.');
xlabel('Number of iterations'); ylabel('Lyapunov exponent'); title('4D-NDS Lyapunov spectrum');
legend('LE1','LE2','LE3','LE4','Location','best'); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure3_lyapunov.png')); close(fig);

% Figure 4: fixed sigma, varied epsilon. Save a combined scatter plot of x1.
all_eps = []; all_x1 = [];
for e = eps_values
    state = cfg.initial_state;
    for k = 1:bif_burn
        state = nds4_step(state, cfg.sigma, e);
    end
    keep = zeros(1, bif_keep);
    for k = 1:bif_keep
        state = nds4_step(state, cfg.sigma, e);
        keep(k) = state(1);
    end
    all_eps = [all_eps, repmat(e, 1, bif_keep)]; %#ok<AGROW>
    all_x1 = [all_x1, keep]; %#ok<AGROW>
end
fig = figure('Visible', 'off'); scatter(all_eps, all_x1, 2, '.');
xlabel('\epsilon'); ylabel('x_1'); title('4D-NDS bifurcation scan (\sigma=1)'); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure4_bifurcation_epsilon.png')); close(fig);

% Figure 5: standard 0-1 test; plot the representative p-q trajectory.
seq01 = nds4_generate(zero_one_n, cfg.initial_state, cfg.sigma, cfg.epsilon, cfg.burn_in);
[K, zero_diag] = zero_one_test(seq01(1,:), 'NumC', 100, 'RandomSeed', cfg.experiment_seed);
fig = figure('Visible', 'off');
plot(zero_diag.representative.p, zero_diag.representative.q, '-');
xlabel('p'); ylabel('q'); title(sprintf('Gottwald-Melbourne 0-1 trajectory, K=%.4f', K)); grid on;
save_figure_png(fig, fullfile(output_dir, 'figure5_zero_one_test.png')); close(fig);

results = struct();
results.lyapunov = le_final(:).';
ref = paper_reference_values();
results.paper_lyapunov = ref.lyapunov;
results.zero_one_K = K;
results.settings = struct('full_run', full_run, 'phase_n', phase_n, 'le_n', le_n, ...
    'epsilon_values', eps_values, 'bifurcation_burn_in', bif_burn, ...
    'bifurcation_keep', bif_keep, 'zero_one_n', zero_one_n);
save(fullfile(output_dir, 'chaos_results.mat'), 'results');
fprintf('Lyapunov estimate: [%.4f %.4f %.4f %.4f]\n', results.lyapunov);
fprintf('0-1 test K: %.4f\n', K);
end
