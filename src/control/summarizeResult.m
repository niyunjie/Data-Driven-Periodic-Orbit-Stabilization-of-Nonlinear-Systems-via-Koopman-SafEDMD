function summary = summarizeResult(sys, best, closed, open)
%SUMMARIZERESULT Compact row for CSV/table output.

summary = struct();
summary.system = string(sys.name);
summary.category = string(sys.category);
summary.label = string(sys.label);
summary.dictionary = string(best.candidate.label);
summary.N = best.dict.N;
summary.gainScale = best.gainScale;
summary.valXiRmse = best.validation.xiRmse;
summary.valLiftRelRmse = best.validation.relativeLiftRmse;
summary.closedSuccess = closed.successRate;
summary.openSuccess = open.successRate;
summary.closedEscape = closed.escapeRate;
summary.openEscape = open.escapeRate;
summary.closedMedianFinal = closed.medianFinalNorm;
summary.openMedianFinal = open.medianFinalNorm;
summary.saturation = closed.saturationRate;
summary.rhoAK = best.theory.rhoAK;
summary.schur = double(best.theory.isSchur);
summary.smallGainMargin = best.theory.smallGainMargin;
summary.cbarK = best.theory.cbarK;
summary.epsRho = best.theory.epsRho;
summary.targetDefect = sys.targetDefect;
summary.diagnosticStatus = best.theory.status;
summary.probeCount = best.theory.probeCount;
summary.invalidProbes = best.theory.invalidProbes;
summary.maxInputBound = best.theory.maxInputBound;
end
