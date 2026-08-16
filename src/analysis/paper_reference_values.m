function ref = paper_reference_values()
%PAPER_REFERENCE_VALUES Numerical values explicitly reported by the paper.
%
% These constants are references for experiment reports; they are never used
% to fabricate or overwrite computed results.

ref = struct();
ref.lyapunov = [1.1029, 0.9655, 0.7720, 0.4469];
ref.key_space_bits = 1355;

ref.npcr = struct('Baboon', 99.6047, 'Male', 99.6147, 'Couple', 99.9109);
ref.uaci = struct('Baboon', 33.5251, 'Male', 33.4064, 'Couple', 33.4611);
ref.entropy = struct('Baboon', 7.9993, 'Peppers', 7.9993, ...
    'Couple', 7.9994, 'Boat', 7.9993);
end
