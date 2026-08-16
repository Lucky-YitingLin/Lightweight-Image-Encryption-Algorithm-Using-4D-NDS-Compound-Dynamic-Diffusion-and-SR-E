function digest = sha256_bytes(data)
%SHA256_BYTES Compute a SHA-256 digest of arbitrary uint8 data.
%
% digest = sha256_bytes(data) returns a 1-by-32 uint8 vector.
%
% MATLAB uses Java's standard MessageDigest. GNU Octave uses its built-in
% hash function when available. The core cipher itself needs no toolbox.

bytes = uint8(data(:).');

if exist('OCTAVE_VERSION', 'builtin')
    hex = hash('sha256', char(bytes));
    digest = uint8(sscanf(hex, '%2x').');
    return;
end

md = java.security.MessageDigest.getInstance('SHA-256');
md.update(typecast(bytes, 'int8'));
raw = md.digest();
% Java bytes are signed; modulo 256 recovers the intended unsigned values.
digest = uint8(mod(double(raw(:).'), 256));
end
