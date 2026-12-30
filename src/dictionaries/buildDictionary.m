function dict = buildDictionary(Xi, sys, cand, seed)
%BUILDDICTIONARY Identity + polynomial + RBF dictionary, all zero at xi=0.

rng(seed,'twister');
dict = struct();
dict.q = sys.q;
dict.radius = sys.trainRadius;
dict.polyDegree = cand.polyDegree;
dict.exponents = monomialExponents(sys.q, cand.polyDegree);
dict.numRbf = cand.numRbf;
dict.label = cand.label;

if cand.numRbf > 0
    if sys.q == 1
        dict.centers = linspace(-sys.trainRadius, sys.trainRadius, cand.numRbf);
    else
        n = min(cand.numRbf, size(Xi, 2));
        idx = randperm(size(Xi, 2), n);
        centers = Xi(:, idx);
        if n < cand.numRbf
            centers = [centers, sampleSectionXi(sys.q, sys.trainRadius, cand.numRbf - n)]; %#ok<AGROW>
        end
        dict.centers = centers;
    end
    dict.sigma = estimateRbfSigma(dict.centers, sys.trainRadius);
else
    dict.centers = zeros(sys.q, 0);
    dict.sigma = 1;
end

dict.N = sys.q + size(dict.exponents, 1) + dict.numRbf;
dict.originRbf = rbfValues(zeros(sys.q, 1), dict.centers, dict.sigma);
end

function exps = monomialExponents(q, maxDegree)
exps = [];
if q == 1
    exps = (2:maxDegree)';
else
    for d = 2:maxDegree
        for e1 = 0:d
            e2 = d - e1;
            exps = [exps; e1, e2]; %#ok<AGROW>
        end
    end
end
end

function sigma = estimateRbfSigma(centers, radius)
if isempty(centers)
    sigma = 1;
    return;
end
if size(centers, 2) == 1
    sigma = max(radius, 1e-3);
    return;
end

D = zeros(size(centers, 2));
for i = 1:size(centers, 2)
    dif = centers - centers(:, i);
    D(:, i) = sqrt(sum(dif.^2, 1))';
end
D(D == 0) = inf;
nearest = min(D, [], 1);
sigma = 1.7 * median(nearest(isfinite(nearest)));
if ~isfinite(sigma) || sigma <= 0
    sigma = max(0.3 * radius, 1e-3);
end
sigma = max(sigma, 0.08 * radius);
end
