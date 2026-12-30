clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

summary = rebuildOutputSummary('rich', rootDir);
disp(summary);
