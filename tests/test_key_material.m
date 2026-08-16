function test_key_material()
%TEST_KEY_MATERIAL Check sizes and invertibility constraints of cipher material.

cfg = default_config();
plain = make_demo_image(16, 20);
plcs = derive_plcs_parameters(plain, cfg);
material = generate_key_material(size(plain,1), size(plain,2), plcs, cfg);

assert(numel(material.Kpr) == size(plain,1));
assert(numel(material.Kpc) == size(plain,2));
assert(numel(material.Kd1) == numel(plain));
assert(numel(material.Kd2) == numel(plain));
assert(isequal(size(material.Da), size(plain)));
assert(isequal(size(material.Db), size(plain)));
assert(isequal(size(material.Dc), size(plain)));
assert(isequal(size(material.Dd), size(plain)));
assert(isequal(size(material.Kc), size(plain)));
assert(all(mod(double(material.Da(:)), 2) == 1));
assert(all(mod(double(material.Dc(:)), 2) == 1));
assert(numel(plcs.digest) == 32);
assert(numel(plcs.n) == 8);
end
