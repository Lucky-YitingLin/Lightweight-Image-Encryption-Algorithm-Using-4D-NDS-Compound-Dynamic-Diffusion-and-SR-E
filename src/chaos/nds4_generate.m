function [sequence, final_state] = nds4_generate(num_samples, initial_state, sigma, epsilon, burn_in)
%NDS4_GENERATE Generate samples from the proposed 4D-NDS chaotic system.
%
% [sequence, final_state] = nds4_generate(num_samples, initial_state, ...
%     sigma, epsilon, burn_in)
%
% `sequence` is 4-by-num_samples. Samples are recorded after the requested
% transient iterations. The paper specifies the recurrence and default
% parameters but not the burn-in length; the repository-level default is
% defined in config/default_config.m.
%
% Paper mapping: Section II-A, Eq. (5)-(6).

if nargin < 5
    burn_in = 0;
end
if num_samples < 1 || num_samples ~= floor(num_samples)
    error('num_samples must be a positive integer.');
end
if burn_in < 0 || burn_in ~= floor(burn_in)
    error('burn_in must be a nonnegative integer.');
end

state = double(initial_state(:));
for k = 1:burn_in
    state = nds4_step(state, sigma, epsilon);
end

sequence = zeros(4, num_samples);
for k = 1:num_samples
    state = nds4_step(state, sigma, epsilon);
    sequence(:, k) = state;
end
final_state = state;
end
