function next_state = nds4_step(state, sigma, epsilon)
%NDS4_STEP Advance the four-dimensional non-degenerate discrete system.
%
% next_state = nds4_step(state, sigma, epsilon)
%
% Implements the recurrence in Section II-A, Eq. (5)-(6):
%   x(k+1) = A*x(k) + g(sigma*x(k), epsilon),
% where E is the identity matrix and every anti-controller component is
%   epsilon * sin(2*pi*x_i) / (1 + sigma*x_i^2).
%
% Inputs
%   state   - 4-by-1 real state vector [x1;x2;x3;x4].
%   sigma   - scalar anti-controller parameter sigma.
%   epsilon - scalar anti-controller parameter epsilon.
%
% Output
%   next_state - 4-by-1 state at the next discrete iteration.

state = double(state(:));
if numel(state) ~= 4 || ~isfinite(sigma) || ~isfinite(epsilon)
    error('4D-NDS state must have four finite elements and finite parameters.');
end

A = nds4_matrix();
controller = epsilon .* sin(2*pi.*state) ./ (1 + sigma.*state.^2);
next_state = A * state + controller;
end
