clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

systems = {'lorenz_upo', 'rossler_upo', 'rossler_upo_c6', 'rossler_upo_c8', ...
           'rossler_upo_a15', 'halvorsen_upo', 'sprott_a_upo'};
suite = runExperimentSuite('rich', systems);
disp(suite.summary);
