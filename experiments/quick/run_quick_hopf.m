clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

suite = runExperimentSuite('quick', {'unstable_hopf'});
disp(suite.summary);
