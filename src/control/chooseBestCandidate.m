function best = chooseBestCandidate(candidateResults)
%CHOOSEBESTCANDIDATE Pick the dictionary/controller with best quick score.

best = candidateResults{1};
for i = 2:numel(candidateResults)
    if candidateResults{i}.score > best.score
        best = candidateResults{i};
    end
end
end
