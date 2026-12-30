clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

systems = {'forced_duffing', 'forced_duffing_hard', 'forced_duffing_soft', ...
           'forced_vdp', 'forced_pendulum'};
suite = runExperimentSuite('rich', systems);
disp(suite.summary);
