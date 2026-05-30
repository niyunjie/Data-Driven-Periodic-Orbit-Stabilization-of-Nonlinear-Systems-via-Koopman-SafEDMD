clear; clc;

rootDir = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(rootDir, 'src')));

suite = runExperimentSuite('rich');

fprintf('\nRich experiment suite finished.\n');
fprintf('Summary CSV: %s\n', suite.summaryCsv);
fprintf('Figures:     %s\n', suite.figureDir);
