function candidates = dictionaryCandidates(sys, cfg)
%DICTIONARYCANDIDATES Candidate lifted dictionaries for model selection.

candidates = struct('label', {}, 'polyDegree', {}, 'numRbf', {});

if sys.q == 1
    candidates(1) = struct('label', 'linear', 'polyDegree', 1, 'numRbf', 0);
    candidates(2) = struct('label', 'poly3', 'polyDegree', 3, 'numRbf', 0);
    candidates(3) = struct('label', 'poly5', 'polyDegree', 5, 'numRbf', 0);
    candidates(4) = struct('label', 'poly5_rbf15', 'polyDegree', 5, 'numRbf', 15);
    candidates(5) = struct('label', 'poly7_rbf25', 'polyDegree', 7, 'numRbf', 25);
    if cfg.richDictionaries
        candidates(6) = struct('label', 'poly9_rbf45', 'polyDegree', 9, 'numRbf', 45);
    end
else
    candidates(1) = struct('label', 'linear', 'polyDegree', 1, 'numRbf', 0);
    candidates(2) = struct('label', 'poly2', 'polyDegree', 2, 'numRbf', 0);
    candidates(3) = struct('label', 'poly3', 'polyDegree', 3, 'numRbf', 0);
    candidates(4) = struct('label', 'poly3_rbf24', 'polyDegree', 3, 'numRbf', 24);
    candidates(5) = struct('label', 'poly4_rbf36', 'polyDegree', 4, 'numRbf', 36);
    if cfg.richDictionaries
        candidates(6) = struct('label', 'poly5_rbf64', 'polyDegree', 5, 'numRbf', 64);
    end
end
end
