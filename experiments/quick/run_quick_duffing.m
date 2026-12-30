clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

suite = runExperimentSuite('quick', {'forced_duffing'});
disp(suite.summary);
