function test_chaos_core()
%TEST_CHAOS_CORE Basic deterministic and finite-value checks for 4D-NDS.

cfg = default_config();
A = nds4_matrix();
assert(isequal(size(A), [4, 4]));
assert(max(abs(A(:) - [ ...
    -0.1667; -0.1667; -0.3667; 0; ...
     0.0333; -0.0667; -0.0667; 0.3000; ...
    -0.5667; -0.4667; -0.2667; -0.3000; ...
     0.5333; 0.6333; 0.4333; 0.1000])) < 1e-12);

x1 = nds4_step(cfg.initial_state, cfg.sigma, cfg.epsilon);
x2 = nds4_step(cfg.initial_state, cfg.sigma, cfg.epsilon);
assert(isequal(x1, x2), 'The 4D-NDS step must be deterministic.');
assert(all(isfinite(x1)) && isequal(size(x1), [4, 1]));

[s1, f1] = nds4_generate(64, cfg.initial_state, cfg.sigma, cfg.epsilon, 10);
[s2, f2] = nds4_generate(64, cfg.initial_state, cfg.sigma, cfg.epsilon, 10);
assert(isequal(s1, s2) && isequal(f1, f2));
assert(all(isfinite(s1(:))));
end
