function defect = checkReturnTarget(sys, cfg)
%CHECKRETURNTARGET Numerical consistency check at the training tolerances.
% The threshold is a numerical acceptance rule, not a bound on ODE error.
[eta, ok] = poincareReturn(sys, zeros(sys.q,1), 0, cfg, false);
defect = norm(eta);
tolerance = min(1e-3*sys.testRadius, ...
    10*(cfg.odeAbsTol + cfg.odeRelTol*max(1, norm(sys.p))));
if ~ok || ~isfinite(defect) || defect > tolerance
    error('cycle:InvalidTarget', ...
        '%s: zero-input return defect %.4g exceeds tolerance %.4g or the return failed.', ...
        sys.name, defect, tolerance);
end
end
