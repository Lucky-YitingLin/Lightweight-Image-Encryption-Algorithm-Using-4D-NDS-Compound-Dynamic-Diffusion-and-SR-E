function test_modular_arithmetic()
%TEST_MODULAR_ARITHMETIC Verify inverses for all odd bytes modulo 256.

for value = 1:2:255
    inv_value = mod_inverse_256(uint8(value));
    assert(mod(value * inv_value, 256) == 1, ...
        'Incorrect modular inverse for %d.', value);
end

failed = false;
try
    mod_inverse_256(uint8(2));
catch
    failed = true;
end
assert(failed, 'Even values must not have an inverse modulo 256.');
end
