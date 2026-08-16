function [final_exponents, running_exponents] = lyapunov_spectrum_4d_nds(num_iterations, initial_state, sigma, epsilon, burn_in)
%LYAPUNOV_SPECTRUM_4D_NDS Estimate the four Lyapunov exponents by QR iteration.
%
% Paper mapping: Section IV-A-1 and Figure 3.
%
% The paper reports approximately [1.1029, 0.9655, 0.7720, 0.4469]. Exact
% finite-run values depend on transient length, iteration count, numerical
% precision, and the Lyapunov implementation. This routine therefore returns
% both the running estimates and the final estimate for transparent checks.

if nargin < 5
    burn_in = 0;
end
state = double(initial_state(:));
for k = 1:burn_in
    state = nds4_step(state, sigma, epsilon);
end

Q = eye(4);
log_sum = zeros(4, 1);
running_exponents = zeros(4, num_iterations);

for k = 1:num_iterations
    J = nds4_jacobian(state, sigma, epsilon);
    [Q, R] = qr(J * Q, 0);
    diagonal = abs(diag(R));
    diagonal(diagonal < realmin) = realmin;
    log_sum = log_sum + log(diagonal);
    running_exponents(:, k) = log_sum ./ k;
    state = nds4_step(state, sigma, epsilon);
end

final_exponents = running_exponents(:, end);
end
