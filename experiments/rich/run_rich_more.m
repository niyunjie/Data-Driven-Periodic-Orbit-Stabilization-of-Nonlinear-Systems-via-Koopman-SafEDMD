clear; clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

systems = {'unstable_hopf_slow', 'unstable_hopf_strong', 'unstable_hopf_reverse_shear', ...
           'unstable_ellipse_flat', 'unstable_ellipse_skew', 'unstable_ellipse_skew_shear', ...
           'van_der_pol_mu05', 'rayleigh_mu2', ...
           'forced_duffing_soft', 'forced_vdp', 'forced_pendulum'};
suite = runExperimentSuite('rich', systems);
disp(suite.summary);
