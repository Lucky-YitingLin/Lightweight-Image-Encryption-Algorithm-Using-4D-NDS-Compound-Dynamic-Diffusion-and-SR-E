function summary = run_all_experiments(full_chaos)
%RUN_ALL_EXPERIMENTS Unified entry point for the bundled reproduction workflow.
%
% By default this uses generated images so a fresh clone runs without external
% datasets. For paper test images, pass their paths to the individual scripts.

setup;
if nargin < 1, full_chaos = false; end
root_dir = fileparts(fileparts(mfilename('fullpath')));
out = fullfile(root_dir, 'results');

summary = struct();
summary.chaos = reproduce_chaos_figures(fullfile(out, 'chaos'), full_chaos);
summary.metrics = reproduce_security_metrics('', fullfile(out, 'security_metrics'));
summary.sensitivity = reproduce_plaintext_sensitivity('', fullfile(out, 'plaintext_sensitivity'), 10);
summary.key_sensitivity = reproduce_key_sensitivity(fullfile(out, 'key_sensitivity'));
summary.robustness = reproduce_robustness('', fullfile(out, 'robustness'));
summary.benchmark = benchmark_encryption(128, 2, fullfile(out, 'benchmark'));
save(fullfile(out, 'all_experiments_summary.mat'), 'summary');
end
