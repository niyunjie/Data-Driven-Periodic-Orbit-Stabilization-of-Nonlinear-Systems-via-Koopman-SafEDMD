function noisy = addDatasetNoise(data, sys, level, seed, applyValidation)
%ADDDATASETNOISE Add Gaussian measurement noise to section snapshots.

if nargin < 5
    applyValidation = false;
end
rng(seed,'twister');
noisy = data;
sigmaTrain = level * max(sys.trainRadius, eps);
sigmaVal = level * max(sys.testRadius, eps);

noisy.trainXi = data.trainXi + sigmaTrain * randn(size(data.trainXi));
noisy.trainEta = data.trainEta + sigmaTrain * randn(size(data.trainEta));

if applyValidation
    noisy.valXi = data.valXi + sigmaVal * randn(size(data.valXi));
    noisy.valEta = data.valEta + sigmaVal * randn(size(data.valEta));
end
end
