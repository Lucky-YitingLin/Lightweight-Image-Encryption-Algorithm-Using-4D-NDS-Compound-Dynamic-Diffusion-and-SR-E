function save_figure_png(fig, filename)
%SAVE_FIGURE_PNG Save a MATLAB/Octave figure without optional toolboxes.
%
% Parent directories are created automatically. The helper uses `print` for
% broad MATLAB/Octave compatibility.

folder = fileparts(filename);
if ~isempty(folder) && ~exist(folder, 'dir')
    mkdir(folder);
end
set(fig, 'PaperPositionMode', 'auto');
print(fig, filename, '-dpng', '-r150');
end
