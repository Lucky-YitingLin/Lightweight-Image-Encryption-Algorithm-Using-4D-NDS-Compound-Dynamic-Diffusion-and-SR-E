function results = run_tests()
%RUN_TESTS Execute the repository's dependency-free regression tests.
%
% The tests intentionally use MATLAB `assert` rather than a toolbox-specific
% framework. They cover 4D-NDS determinism, modular inverses, key material,
% encryption/decryption reversibility, and the paper-style security metrics.

root_dir = setup();
test_dir = fullfile(root_dir, 'tests');
addpath(test_dir);

tests = { ...
    @test_chaos_core, ...
    @test_modular_arithmetic, ...
    @test_key_material, ...
    @test_known_vector, ...
    @test_round_trip, ...
    @test_metrics};

names = cellfun(@func2str, tests, 'UniformOutput', false);
passed = false(size(tests));
messages = cell(size(tests));

fprintf('Running %d tests...\n', numel(tests));
for k = 1:numel(tests)
    try
        tests{k}();
        passed(k) = true;
        messages{k} = 'PASS';
        fprintf('  [PASS] %s\n', names{k});
    catch ME
        messages{k} = ME.message;
        fprintf('  [FAIL] %s: %s\n', names{k}, ME.message);
    end
end

results = struct('name', names, 'passed', num2cell(passed), 'message', messages);
if ~all(passed)
    error('%d/%d tests failed.', sum(~passed), numel(passed));
end
fprintf('All tests passed.\n');
end
