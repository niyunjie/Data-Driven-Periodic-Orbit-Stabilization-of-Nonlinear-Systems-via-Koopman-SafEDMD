clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

systems = {'van_der_pol', 'van_der_pol_mu05', 'van_der_pol_mu2', ...
           'rayleigh', 'rayleigh_mu2'};
suite = runExperimentSuite('rich', systems);
disp(suite.summary);
