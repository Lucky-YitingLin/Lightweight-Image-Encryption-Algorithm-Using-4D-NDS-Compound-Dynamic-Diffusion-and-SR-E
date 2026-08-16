function root_dir = setup()
%SETUP Add the 4D-NDTD reproduction folders to the MATLAB search path.
%
% root_dir = setup()
%
% Run this once after opening MATLAB in a fresh clone. The function uses only
% repository-relative paths; it does not modify MATLAB's persistent path.

root_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(root_dir, 'config'));
addpath(genpath(fullfile(root_dir, 'src')));
addpath(fullfile(root_dir, 'examples'));
addpath(fullfile(root_dir, 'experiments'));
addpath(fullfile(root_dir, 'tests'));
end
