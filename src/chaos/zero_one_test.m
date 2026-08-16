function [K, diagnostics] = zero_one_test(signal, varargin)
%ZERO_ONE_TEST Gottwald-Melbourne 0-1 test for a scalar time series.
%
% [K, diagnostics] = zero_one_test(signal, 'NumC', 100, ...)
%
% Paper mapping: Section IV-A-3 and Figure 5.
%
% The paper names the Gottwald-Melbourne test and visualizes a p-q trajectory
% but does not state the finite-sample settings. This implementation uses the
% standard correlation formulation with multiple c values. The experiment
% script records its settings explicitly so the result can be reproduced.
%
% Name-value options
%   NumC       - number of c values when CValues is not supplied (100).
%   CValues    - explicit c values in (0, pi).
%   MaxLag     - maximum displacement lag (round(N/10)).
%   RandomSeed - optional RNG seed for reproducible c values.

p = inputParser;
p.addParameter('NumC', 100);
p.addParameter('CValues', []);
p.addParameter('MaxLag', []);
p.addParameter('RandomSeed', []);
p.parse(varargin{:});
opts = p.Results;

x = double(signal(:).');
N = numel(x);
if N < 30 || any(~isfinite(x))
    error('signal must contain at least 30 finite real samples.');
end
if isempty(opts.MaxLag)
    max_lag = max(3, round(N / 10));
else
    max_lag = opts.MaxLag;
end
max_lag = min(max_lag, N - 1);

if isempty(opts.CValues)
    if ~isempty(opts.RandomSeed)
        old_state = rng;
        cleanup = onCleanup(@() rng(old_state)); %#ok<NASGU>
        rng(opts.RandomSeed, 'twister');
    end
    c_values = pi/5 + (3*pi/5) .* rand(1, opts.NumC);
else
    c_values = double(opts.CValues(:).');
end

n_index = 1:N;
lags = 1:max_lag;
Kc = zeros(1, numel(c_values));
representative = struct('c', [], 'p', [], 'q', []);

for ci = 1:numel(c_values)
    c = c_values(ci);
    p_series = cumsum(x .* cos(n_index .* c));
    q_series = cumsum(x .* sin(n_index .* c));

    M = zeros(1, max_lag);
    for lag = lags
        dp = p_series(1+lag:end) - p_series(1:end-lag);
        dq = q_series(1+lag:end) - q_series(1:end-lag);
        M(lag) = mean(dp.^2 + dq.^2);
    end

    % Correlation between displacement and lag. Implemented directly to
    % avoid requiring Statistics and Machine Learning Toolbox.
    a = lags - mean(lags);
    b = M - mean(M);
    denom = sqrt(sum(a.^2) * sum(b.^2));
    if denom == 0
        Kc(ci) = NaN;
    else
        Kc(ci) = sum(a .* b) / denom;
    end

    if ci == 1
        representative.c = c;
        representative.p = p_series;
        representative.q = q_series;
    end
end

finite_values = Kc(isfinite(Kc));
if isempty(finite_values)
    K = NaN;
else
    K = median(finite_values);
end

diagnostics = struct();
diagnostics.c_values = c_values;
diagnostics.K_by_c = Kc;
diagnostics.max_lag = max_lag;
diagnostics.representative = representative;
end
