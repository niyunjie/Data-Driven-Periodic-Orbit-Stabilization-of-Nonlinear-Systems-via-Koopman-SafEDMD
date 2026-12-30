clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

suite = runExperimentSuite('quick', {'van_der_pol'});
disp(suite.summary);
