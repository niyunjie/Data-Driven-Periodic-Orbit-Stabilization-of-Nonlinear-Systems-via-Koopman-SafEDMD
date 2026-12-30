clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

systems = {'unstable_hopf', 'unstable_hopf_shear', 'unstable_hopf_fast', ...
           'unstable_hopf_slow', 'unstable_hopf_strong', 'unstable_hopf_reverse_shear', ...
           'unstable_ellipse', 'unstable_ellipse_shear', 'unstable_ellipse_flat', ...
           'unstable_ellipse_skew', 'unstable_ellipse_skew_shear'};
suite = runExperimentSuite('rich', systems);
disp(suite.summary);
