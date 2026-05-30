clear; clc;

rootDir = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(rootDir, 'src')));

suite = runExperimentSuite('full');

fprintf('\nFull experiment suite finished.\n');
fprintf('Summary CSV: %s\n', suite.summaryCsv);
fprintf('Figures:     %s\n', suite.figureDir);
