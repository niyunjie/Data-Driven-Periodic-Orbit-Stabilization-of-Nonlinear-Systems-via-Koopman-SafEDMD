%RUN_SUPPLEMENT_ALL Run all supplemental experiments.

clc;
rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

scripts = {
    'run_supplement_dictionary_ablation'
    'run_supplement_saturation'
    'run_supplement_basin_grid'
    'run_supplement_data_sensitivity'
    'run_supplement_noise'
    };

for i = 1:numel(scripts)
    fprintf('\n============================================================\n');
    fprintf('Running %s (%d/%d)\n', scripts{i}, i, numel(scripts));
    fprintf('============================================================\n');
    run(fullfile(rootDir, 'experiments', 'supplemental', [scripts{i} '.m']));
end
