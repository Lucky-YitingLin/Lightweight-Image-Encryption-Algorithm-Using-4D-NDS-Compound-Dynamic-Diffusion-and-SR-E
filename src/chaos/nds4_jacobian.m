function J = nds4_jacobian(state, sigma, epsilon)
%NDS4_JACOBIAN Analytical Jacobian of the 4D-NDS recurrence.
%
% This function is used by the QR-based Lyapunov exponent experiment. The
% paper reports the Lyapunov spectrum but does not provide the Jacobian;
% therefore this derivative is a direct analytical consequence of Eq. (6),
% not an additional encryption mechanism.

x = double(state(:));
if numel(x) ~= 4
    error('state must contain four elements.');
end

A = nds4_matrix();
den = 1 + sigma .* x.^2;
num_derivative = 2*pi.*cos(2*pi.*x).*den - sin(2*pi.*x).*(2*sigma.*x);
controller_derivative = epsilon .* num_derivative ./ (den.^2);
J = A + diag(controller_derivative);
end
