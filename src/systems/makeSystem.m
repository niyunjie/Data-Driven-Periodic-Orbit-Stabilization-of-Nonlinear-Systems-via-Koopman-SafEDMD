function sys = makeSystem(name, cfg)
%MAKESYSTEM Define nonlinear systems and their target Poincare sections.

switch lower(name)
    case 'unstable_hopf'
        sys = makeUnstableHopf(cfg, 'unstable_hopf', 'Unstable Hopf-type radial orbit', ...
            struct('alpha', 0.08, 'r0', 1.0, 'rOuter', 2.0, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', 0.0), 0.04, 0.22, 0.18);
    case 'unstable_hopf_shear'
        sys = makeUnstableHopf(cfg, 'unstable_hopf_shear', 'Unstable Hopf orbit with angular shear', ...
            struct('alpha', 0.09, 'r0', 1.0, 'rOuter', 2.0, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', 0.45), 0.045, 0.20, 0.16);
    case 'unstable_hopf_fast'
        sys = makeUnstableHopf(cfg, 'unstable_hopf_fast', 'Faster unstable Hopf orbit', ...
            struct('alpha', 0.15, 'r0', 1.0, 'rOuter', 1.85, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', 0.15), 0.065, 0.18, 0.14);
    case 'unstable_hopf_slow'
        sys = makeUnstableHopf(cfg, 'unstable_hopf_slow', 'Weakly unstable Hopf orbit', ...
            struct('alpha', 0.045, 'r0', 1.0, 'rOuter', 2.1, 'omega', 0.85, ...
            'inputGain', 1.0, 'shear', -0.10), 0.035, 0.24, 0.18);
    case 'unstable_hopf_strong'
        sys = makeUnstableHopf(cfg, 'unstable_hopf_strong', 'Strongly unstable Hopf orbit', ...
            struct('alpha', 0.22, 'r0', 1.0, 'rOuter', 1.75, 'omega', 1.15, ...
            'inputGain', 1.0, 'shear', 0.20), 0.090, 0.15, 0.11);
    case 'unstable_hopf_reverse_shear'
        sys = makeUnstableHopf(cfg, 'unstable_hopf_reverse_shear', 'Reverse-shear unstable Hopf orbit', ...
            struct('alpha', 0.11, 'r0', 1.0, 'rOuter', 1.95, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', -0.55), 0.055, 0.20, 0.15);
    case 'unstable_ellipse'
        sys = makeUnstableEllipse(cfg, 'unstable_ellipse', 'Unstable elliptical periodic orbit', ...
            struct('alpha', 0.08, 'r0', 1.0, 'rOuter', 2.0, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', 0.0, 'a', 1.45, 'b', 0.72), 0.045, 0.26, 0.20);
    case 'unstable_ellipse_shear'
        sys = makeUnstableEllipse(cfg, 'unstable_ellipse_shear', 'Sheared unstable elliptical orbit', ...
            struct('alpha', 0.10, 'r0', 1.0, 'rOuter', 1.95, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', 0.35, 'a', 1.35, 'b', 0.65), 0.055, 0.22, 0.17);
    case 'unstable_ellipse_flat'
        sys = makeUnstableEllipse(cfg, 'unstable_ellipse_flat', 'Flat unstable elliptical orbit', ...
            struct('alpha', 0.09, 'r0', 1.0, 'rOuter', 1.9, 'omega', 0.95, ...
            'inputGain', 1.0, 'shear', 0.15, 'a', 1.85, 'b', 0.48), 0.060, 0.20, 0.15);
    case 'unstable_ellipse_skew'
        sys = makeUnstableEllipse(cfg, 'unstable_ellipse_skew', 'Skewed unstable elliptical orbit', ...
            struct('alpha', 0.08, 'r0', 1.0, 'rOuter', 2.0, 'omega', 1.0, ...
            'inputGain', 1.0, 'shear', 0.10, 'a', 1.35, 'b', 0.70, 'skew', 0.35), 0.050, 0.22, 0.16);
    case 'unstable_ellipse_skew_shear'
        sys = makeUnstableEllipse(cfg, 'unstable_ellipse_skew_shear', 'Skewed sheared unstable ellipse', ...
            struct('alpha', 0.12, 'r0', 1.0, 'rOuter', 1.85, 'omega', 1.05, ...
            'inputGain', 1.0, 'shear', -0.40, 'a', 1.25, 'b', 0.62, 'skew', -0.30), 0.070, 0.18, 0.13);
    case 'van_der_pol'
        sys = makeVanDerPol(cfg, 'van_der_pol', 'Van der Pol oscillator', 1.0, 0.18, 0.45, 0.34);
    case 'van_der_pol_mu05'
        sys = makeVanDerPol(cfg, 'van_der_pol_mu05', 'Weak Van der Pol oscillator', 0.5, 0.14, 0.48, 0.36);
    case 'van_der_pol_mu2'
        sys = makeVanDerPol(cfg, 'van_der_pol_mu2', 'Relaxation Van der Pol oscillator', 2.0, 0.22, 0.38, 0.28);
    case 'rayleigh'
        sys = makeRayleigh(cfg, 'rayleigh', 'Rayleigh oscillator', 1.0, 0.16, 0.36, 0.26);
    case 'rayleigh_mu2'
        sys = makeRayleigh(cfg, 'rayleigh_mu2', 'Relaxation Rayleigh oscillator', 2.0, 0.18, 0.34, 0.25);
    case 'forced_duffing'
        sys = makeForcedDuffing(cfg, 'forced_duffing', 'Forced Duffing oscillator', ...
            struct('delta', 0.20, 'alpha', 1.0, 'beta', 0.10, ...
            'force', 0.80, 'omega', 1.0, 'inputGain', 1.0), 0.10, 0.30, 0.22);
    case 'forced_duffing_hard'
        sys = makeForcedDuffing(cfg, 'forced_duffing_hard', 'Hard forced Duffing oscillator', ...
            struct('delta', 0.14, 'alpha', 1.0, 'beta', 0.22, ...
            'force', 1.00, 'omega', 1.0, 'inputGain', 1.0), 0.12, 0.24, 0.18);
    case 'forced_duffing_soft'
        sys = makeForcedDuffing(cfg, 'forced_duffing_soft', 'Soft forced Duffing oscillator', ...
            struct('delta', 0.22, 'alpha', 1.0, 'beta', -0.08, ...
            'force', 0.55, 'omega', 0.9, 'inputGain', 1.0), 0.055, 0.18, 0.12);
    case 'forced_vdp'
        sys = makeForcedVdp(cfg, 'forced_vdp', 'Forced Van der Pol response', ...
            struct('mu', 0.8, 'force', 0.35, 'omega', 1.1, 'inputGain', 1.0), ...
            0.025, 0.14, 0.10);
    case 'forced_pendulum'
        sys = makeForcedPendulum(cfg, 'forced_pendulum', 'Damped forced pendulum response', ...
            struct('damping', 0.32, 'force', 0.55, 'omega', 1.0, 'inputGain', 1.0), ...
            0.08, 0.22, 0.16);
    case 'lorenz_upo'
        sys = makeLorenzUpo(cfg, 'lorenz_upo', 'Lorenz chaotic attractor UPO', ...
            struct('sigma', 10, 'rho', 28, 'beta', 8/3, 'inputGain', 1.0), ...
            [1; 1; 20], 2.0, 0.10, 0.04);
    case 'rossler_upo'
        sys = makeRosslerUpo(cfg, 'rossler_upo', 'Rossler chaotic attractor UPO', ...
            struct('a', 0.2, 'b', 0.2, 'c', 5.7, 'inputGain', 1.0), ...
            [1; 0; 0], 0.45, 0.30, 0.15);
    case 'rossler_upo_c6'
        sys = makeRosslerUpo(cfg, 'rossler_upo_c6', 'Rossler UPO, c = 6.0', ...
            struct('a', 0.2, 'b', 0.2, 'c', 6.0, 'inputGain', 1.0), ...
            [1; 0; 0], 0.42, 0.26, 0.13);
    case 'rossler_upo_c8'
        sys = makeRosslerUpo(cfg, 'rossler_upo_c8', 'Rossler UPO, c = 8.0', ...
            struct('a', 0.2, 'b', 0.2, 'c', 8.0, 'inputGain', 1.0), ...
            [1; 0; 0], 0.38, 0.22, 0.11);
    case 'rossler_upo_a15'
        sys = makeRosslerUpo(cfg, 'rossler_upo_a15', 'Rossler UPO, a = 0.15', ...
            struct('a', 0.15, 'b', 0.2, 'c', 5.7, 'inputGain', 1.0), ...
            [1; 0; 0], 0.40, 0.24, 0.12);
    case 'thomas_upo'
        sys = makeThomasUpo(cfg, 'thomas_upo', 'Thomas cyclic attractor UPO', ...
            struct('b', 0.208186, 'inputGain', 1.0), ...
            [1.2; 0.1; -0.4], 0.16, 0.16, 0.08);
    case 'halvorsen_upo'
        sys = makeHalvorsenUpo(cfg, 'halvorsen_upo', 'Halvorsen attractor UPO', ...
            struct('a', 1.4, 'inputGain', 1.0), ...
            [1; 0; 0], 0.08, 0.08, 0.035);
    case 'sprott_a_upo'
        sys = makeSprottAUpo(cfg, 'sprott_a_upo', 'Sprott A attractor UPO', ...
            struct('inputGain', 1.0), ...
            [0.1; 0.2; 0.3], 0.045, 0.045, 0.015);
    otherwise
        error('Unknown system: %s', name);
end
sys.targetDefect = checkReturnTarget(sys, cfg);
end

function sys = makeUnstableHopf(cfg, name, label, params, inputScale, trainRadius, testRadius)
sys = baseSystem(name, label, 'unstable_cycles', 1, 2);
sys.p = [params.r0; 0];
sys.inputScale = inputScale;
sys.returnMode = 'event';
sys.period = 2*pi/params.omega;
sys.tMax = 1.5 * sys.period;
sys.eventDirection = 1;
sys.ode = @(t, x, u) unstableHopfOde(t, x, u, params);
sys.xiToState = @(xi) [params.r0 + xi(1); 0];
sys.stateToXi = @(x) x(1) - params.r0;
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 0.75;
sys.successTol = 0.018;
sys.nTrainPerControl = chooseByMode(cfg, 520, 4200);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 900; end
sys.nVal = chooseByMode(cfg, 180, 1600);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 260; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 500);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 30);
sys.lqrQState = 80;
sys.lqrQFeature = 0.04;
sys.lqrR = 0.65;
end

function sys = makeUnstableEllipse(cfg, name, label, params, inputScale, trainRadius, testRadius)
sys = baseSystem(name, label, 'unstable_cycles', 1, 2);
S = ellipseTransform(params);
sys.p = S * [params.r0; 0];
sys.inputScale = inputScale;
sys.returnMode = 'event';
sys.period = 2*pi/params.omega;
sys.tMax = 1.5 * sys.period;
sys.eventDirection = 1;
sys.ode = @(t, x, u) unstableEllipseOde(t, x, u, params);
sys.xiToState = @(xi) [sys.p(1) + xi(1); 0];
sys.stateToXi = @(x) x(1) - sys.p(1);
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 0.9;
sys.successTol = 0.022;
sys.nTrainPerControl = chooseByMode(cfg, 520, 4200);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 880; end
sys.nVal = chooseByMode(cfg, 180, 1600);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 250; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 500);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 30);
sys.lqrQState = 85;
sys.lqrQFeature = 0.04;
sys.lqrR = 0.70;
end

function sys = makeVanDerPol(cfg, name, label, mu, inputScale, trainRadius, testRadius)
params = struct('mu', mu, 'inputGain', 1.0);
ode = @(t, x, u) vanDerPolOde(t, x, u, params);
p = findPlanarPoincareFixedPoint(ode, [2.0; 0], -1, 25, cfg);

sys = baseSystem(name, label, 'classical_oscillators', 1, 2);
sys.p = p(:);
sys.inputScale = inputScale;
sys.returnMode = 'event';
sys.period = NaN;
sys.tMax = 25;
sys.eventDirection = -1;
sys.ode = ode;
sys.xiToState = @(xi) [p(1) + xi(1); 0];
sys.stateToXi = @(x) x(1) - p(1);
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 1.8;
sys.successTol = 0.04;
sys.nTrainPerControl = chooseByMode(cfg, 260, 2800);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 520; end
sys.nVal = chooseByMode(cfg, 140, 1000);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 220; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 350);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 26);
sys.lqrQState = 45;
sys.lqrQFeature = 0.03;
sys.lqrR = 0.85;
end

function sys = makeRayleigh(cfg, name, label, mu, inputScale, trainRadius, testRadius)
params = struct('mu', mu, 'inputGain', 1.0);
ode = @(t, x, u) rayleighOde(t, x, u, params);
p = findPlanarPoincareFixedPoint(ode, [2.0; 0], -1, 30, cfg);

sys = baseSystem(name, label, 'classical_oscillators', 1, 2);
sys.p = p(:);
sys.inputScale = inputScale;
sys.returnMode = 'event';
sys.period = NaN;
sys.tMax = 30;
sys.eventDirection = -1;
sys.ode = ode;
sys.xiToState = @(xi) [p(1) + xi(1); 0];
sys.stateToXi = @(x) x(1) - p(1);
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 1.8;
sys.successTol = 0.04;
sys.nTrainPerControl = chooseByMode(cfg, 260, 2600);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 500; end
sys.nVal = chooseByMode(cfg, 140, 900);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 210; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 340);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 26);
sys.lqrQState = 45;
sys.lqrQFeature = 0.03;
sys.lqrR = 0.85;
end

function sys = makeForcedDuffing(cfg, name, label, params, inputScale, trainRadius, testRadius)
period = 2*pi/params.omega;
ode = @(t, x, u) forcedDuffingOde(t, x, u, params);
p = findStroboscopicFixedPoint(ode, [0.8; 0; 0], period, cfg);

sys = baseSystem(name, label, 'forced_response', 2, 3);
sys.p = [p(1); p(2); 0];
sys.inputScale = inputScale;
sys.returnMode = 'fixed';
sys.period = period;
sys.tMax = period;
sys.eventDirection = 0;
sys.ode = ode;
sys.xiToState = @(xi) [p(1) + xi(1); p(2) + xi(2); 0];
sys.stateToXi = @(x) [x(1) - p(1); x(2) - p(2)];
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 1.4;
sys.successTol = 0.045;
sys.nTrainPerControl = chooseByMode(cfg, 240, 2600);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 460; end
sys.nVal = chooseByMode(cfg, 130, 900);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 210; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 320);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 26);
sys.lqrQState = 70;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.75;
end

function sys = makeForcedVdp(cfg, name, label, params, inputScale, trainRadius, testRadius)
period = 2*pi/params.omega;
ode = @(t, x, u) forcedVdpOde(t, x, u, params);
% The period-one solution is repelling. Forward transients do not locate it.
p = forcedVdpPeriodicPoint(ode, period, cfg);

sys = baseSystem(name, label, 'forced_response', 2, 3);
sys.p = [p(1); p(2); 0];
sys.inputScale = inputScale;
sys.returnMode = 'fixed';
sys.period = period;
sys.tMax = period;
sys.eventDirection = 0;
sys.ode = ode;
sys.xiToState = @(xi) [p(1) + xi(1); p(2) + xi(2); 0];
sys.stateToXi = @(x) [x(1) - p(1); x(2) - p(2)];
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 2.2;
sys.successTol = 0.045;
sys.nTrainPerControl = chooseByMode(cfg, 230, 2400);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 440; end
sys.nVal = chooseByMode(cfg, 130, 850);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 200; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 300);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 24);
sys.lqrQState = 70;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.80;
end

function sys = makeForcedPendulum(cfg, name, label, params, inputScale, trainRadius, testRadius)
period = 2*pi/params.omega;
ode = @(t, x, u) forcedPendulumOde(t, x, u, params);
p = findStroboscopicFixedPoint(ode, [0.8; 0; 0], period, cfg);

sys = baseSystem(name, label, 'forced_response', 2, 3);
sys.p = [p(1); p(2); 0];
sys.inputScale = inputScale;
sys.returnMode = 'fixed';
sys.period = period;
sys.tMax = period;
sys.eventDirection = 0;
sys.ode = ode;
sys.xiToState = @(xi) [p(1) + xi(1); p(2) + xi(2); 0];
sys.stateToXi = @(x) [x(1) - p(1); x(2) - p(2)];
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = 1.5;
sys.successTol = 0.045;
sys.nTrainPerControl = chooseByMode(cfg, 230, 2400);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = 440; end
sys.nVal = chooseByMode(cfg, 130, 850);
if strcmpi(cfg.mode, 'rich'); sys.nVal = 200; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, 300);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, 24);
sys.lqrQState = 70;
sys.lqrQFeature = 0.02;
sys.lqrR = 0.80;
end

function sys = makeLorenzUpo(cfg, name, label, params, xInit, inputScale, trainRadius, testRadius)
ode = @(t, x, u) lorenzOde(t, x, u, params);
sys = makeSectionUpoSystem(cfg, name, label, ode, xInit, inputScale, ...
    trainRadius, testRadius, 8.0, 0.018, 12, 260, 12, 560, 220, 260, 18, 120, 1.15);
sys.lqrQState = 120;
end

function sys = makeRosslerUpo(cfg, name, label, params, xInit, inputScale, trainRadius, testRadius)
ode = @(t, x, u) rosslerOde(t, x, u, params);
sys = makeSectionUpoSystem(cfg, name, label, ode, xInit, inputScale, ...
    trainRadius, testRadius, 5.0, 0.06, 10, 220, 25, 520, 210, 240, 18, 100, 1.05);
end

function sys = makeThomasUpo(cfg, name, label, params, xInit, inputScale, trainRadius, testRadius)
ode = @(t, x, u) thomasOde(t, x, u, params);
sys = makeSectionUpoSystem(cfg, name, label, ode, xInit, inputScale, ...
    trainRadius, testRadius, 3.5, 0.045, 14, 260, 35, 520, 210, 240, 18, 100, 1.05);
end

function sys = makeHalvorsenUpo(cfg, name, label, params, xInit, inputScale, trainRadius, testRadius)
ode = @(t, x, u) halvorsenOde(t, x, u, params);
sys = makeSectionUpoSystem(cfg, name, label, ode, xInit, inputScale, ...
    trainRadius, testRadius, 6.0, 0.06, 14, 260, 30, 520, 210, 240, 18, 100, 1.05);
end

function sys = makeSprottAUpo(cfg, name, label, params, xInit, inputScale, trainRadius, testRadius)
ode = @(t, x, u) sprottAOde(t, x, u, params);
sys = makeSectionUpoSystem(cfg, name, label, ode, xInit, inputScale, ...
    trainRadius, testRadius, 4.0, 0.05, 14, 260, 30, 520, 210, 240, 18, 100, 1.05);
end

function sys = makeSectionUpoSystem(cfg, name, label, ode, xInit, inputScale, ...
    trainRadius, testRadius, escapeRadius, successTol, maxReturnCount, nCross, ...
    tMax, richTrain, richVal, richTrials, richSteps, qState, lqrR)
section = canonicalXSection();
target = discoverUpoOnSection(ode, xInit, section, 1, maxReturnCount, nCross, cfg);

sys = baseSystem(name, label, 'chaotic_upo', 2, 3);
sys.p = target.point;
sys.inputScale = inputScale;
sys.returnMode = 'section';
sys.returnCount = target.returnCount;
sys.period = target.period;
sys.tMax = tMax;
sys.eventDirection = 1;
sys.ode = ode;
sys.section = section;
sys.section.point = target.point;
sys.section.basis = section.basis;
sys.xiToState = @(xi) target.point + section.basis * xi(:);
sys.stateToXi = @(x) section.basis' * (x(:) - target.point);
sys.trainRadius = trainRadius;
sys.testRadius = testRadius;
sys.escapeRadius = escapeRadius;
sys.successTol = successTol;
sys.nTrainPerControl = chooseByMode(cfg, 330, 2200);
if strcmpi(cfg.mode, 'rich'); sys.nTrainPerControl = richTrain; end
sys.nVal = chooseByMode(cfg, 150, 750);
if strcmpi(cfg.mode, 'rich'); sys.nVal = richVal; end
sys.nTrials = chooseByMode(cfg, cfg.nTrialsDefault, richTrials);
sys.nSteps = chooseByMode(cfg, cfg.nStepsDefault, richSteps);
sys.lqrQState = qState;
sys.lqrQFeature = 0.02;
sys.lqrR = lqrR;
sys.chaosInit = xInit;
sys.target = target;
end

function sys = baseSystem(name, label, category, q, n)
sys = struct();
sys.name = name;
sys.label = label;
sys.category = category;
sys.q = q;
sys.n = n;
sys.inputDim = 1;
end

function dx = unstableHopfOde(~, x, u, p)
r = norm(x);
if r < 1e-10
    er = [1; 0];
else
    er = x(:) / r;
end
radial = p.alpha * r * (r - p.r0) * (p.rOuter - r) + p.inputGain * u;
omega = p.omega + p.shear * (r - p.r0);
dx = omega * [-x(2); x(1)] + radial * er;
end

function dx = unstableEllipseOde(~, x, u, p)
S = ellipseTransform(p);
y = S \ x(:);
r = norm(y);
if r < 1e-10
    er = [1; 0];
else
    er = y / r;
end
radial = p.alpha * r * (r - p.r0) * (p.rOuter - r) + p.inputGain * u;
omega = p.omega + p.shear * (r - p.r0);
dy = omega * [-y(2); y(1)] + radial * er;
dx = S * dy;
end

function S = ellipseTransform(p)
skew = 0;
if isfield(p, 'skew')
    skew = p.skew;
end
S = [p.a, skew; 0, p.b];
end

function dx = vanDerPolOde(~, x, u, p)
dx = [x(2); p.mu * (1 - x(1)^2) * x(2) - x(1) + p.inputGain * u];
end

function dx = rayleighOde(~, x, u, p)
dx = [x(2); -x(1) + p.mu * (1 - x(2)^2) * x(2) + p.inputGain * u];
end

function dx = forcedDuffingOde(~, x, u, p)
dx = [x(2); ...
      -p.delta * x(2) - p.alpha * x(1) - p.beta * x(1)^3 + p.force * cos(x(3)) + p.inputGain * u; ...
      p.omega];
end

function dx = forcedVdpOde(~, x, u, p)
dx = [x(2); ...
      p.mu * (1 - x(1)^2) * x(2) - x(1) + p.force * cos(x(3)) + p.inputGain * u; ...
      p.omega];
end

function dx = forcedPendulumOde(~, x, u, p)
dx = [x(2); ...
      -p.damping * x(2) - sin(x(1)) + p.force * cos(x(3)) + p.inputGain * u; ...
      p.omega];
end

function dx = lorenzOde(~, x, u, p)
dx = [p.sigma * (x(2) - x(1)); ...
      x(1) * (p.rho - x(3)) - x(2) + p.inputGain * u; ...
      x(1) * x(2) - p.beta * x(3)];
end

function dx = rosslerOde(~, x, u, p)
dx = [-x(2) - x(3); ...
      x(1) + p.a * x(2) + p.inputGain * u; ...
      p.b + x(3) * (x(1) - p.c)];
end

function dx = thomasOde(~, x, u, p)
dx = [sin(x(2)) - p.b * x(1); ...
      sin(x(3)) - p.b * x(2) + p.inputGain * u; ...
      sin(x(1)) - p.b * x(3)];
end

function dx = halvorsenOde(~, x, u, p)
dx = [-p.a * x(1) - 4 * x(2) - 4 * x(3) - x(2)^2; ...
      -p.a * x(2) - 4 * x(3) - 4 * x(1) - x(3)^2 + p.inputGain * u; ...
      -p.a * x(3) - 4 * x(1) - 4 * x(2) - x(1)^2];
end

function dx = sprottAOde(~, x, u, p)
dx = [x(2); ...
      -x(1) + x(2) * x(3) + p.inputGain * u; ...
      1 - x(2)^2];
end

function section = canonicalXSection()
section = struct();
section.normal = [1; 0; 0];
section.point = [0; 0; 0];
section.basis = [0 0; 1 0; 0 1];
end

function target = discoverUpoOnSection(ode, xInit, section, direction, maxReturnCount, nCross, cfg)
crossings = collectSectionCrossings(ode, xInit, section, direction, nCross, cfg);
coords = section.basis' * (crossings - section.point);

closeCandidates = repmat(struct('dist', Inf, 'i', 1, 'm', 1), maxReturnCount, 1);
for m = 1:maxReturnCount
    for i = 1:(size(coords, 2) - m)
        d = norm(coords(:, i + m) - coords(:, i));
        if d < closeCandidates(m).dist
            closeCandidates(m) = struct('dist', d, 'i', i, 'm', m);
        end
    end
end

bestTarget = struct('score', Inf, 's', coords(:, 1), 'residual', Inf, ...
    'period', NaN, 'returnCount', 1, 'closeDistance', Inf, 'ok', false);
for m = 1:maxReturnCount
    s0 = coords(:, closeCandidates(m).i);
    [sTry, residualTry, periodTry, okTry] = refineSectionPeriodicPoint(ode, s0, section, direction, m, cfg);
    if ~okTry || ~isfinite(residualTry)
        continue;
    end
    score = residualTry + 1e-3 * m;
    if residualTry < 1e-7
        score = 1e-3 * m;
    end
    if score < bestTarget.score
        bestTarget = struct('score', score, 's', sTry, 'residual', residualTry, ...
            'period', periodTry, 'returnCount', m, ...
            'closeDistance', closeCandidates(m).dist, 'ok', okTry);
    end
    % Every later candidate has score >= 1e-3*(m+1).
    if bestTarget.score <= 1e-3*(m+1), break; end
end

if ~bestTarget.ok
    error('cycle:NoPeriodicPoint','No converged periodic point on this section.');
end
target = struct();
target.point = section.point + section.basis * bestTarget.s;
target.returnCount = bestTarget.returnCount;
target.period = bestTarget.period;
target.residual = bestTarget.residual;
target.initialCloseReturnDistance = bestTarget.closeDistance;
target.shootingConverged = bestTarget.ok;
end

function crossings = collectSectionCrossings(ode, xInit, section, direction, nCross, cfg)
opts = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol);
[~, X] = ode45(@(t, x) ode(t, x, 0), [0, 60], xInit(:), opts);
x = X(end, :)';

crossings = zeros(3, nCross);
count = 0;
for attempt = 1:(10*nCross)
    if count == nCross, break; end
    f0 = ode(0, x, 0);
    xStart = x + 1e-7 * f0 / max(norm(f0), 1e-12);
    optsEvent = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol, ...
        'Events', @(t, y) localSectionEvent(t, y, section.normal, section.point, direction));
    [~, X, TE, XE] = ode45(@(t, y) ode(t, y, 0), [0, 30], xStart, optsEvent);
    if isempty(TE)
        x = X(end, :)';
    else
        x = XE(end, :)';
        count = count + 1;
        crossings(:, count) = x;
    end
end
if count < nCross
    error('cycle:NoCrossings','Only %d of %d section crossings found.',count,nCross);
end
end

function [s, residual, period, ok] = refineSectionPeriodicPoint(ode, s0, section, direction, returnCount, cfg)
s = s0(:);
ok = false;
period = NaN;

if exist('fsolve', 'file') == 2
    try
        opts = optimoptions('fsolve', 'Display', 'off', ...
            'FunctionTolerance', 1e-10, 'StepTolerance', 1e-10, ...
            'MaxIterations', 80, 'MaxFunctionEvaluations', 400);
        [sFs, ~, exitflag] = fsolve(@(ss) sectionResidualVector(ode, ss, section, direction, returnCount, cfg), s, opts);
        [sNextFs, residualFs, periodFs, mapOkFs] = sectionReturnMap(ode, sFs, section, direction, returnCount, cfg);
        if exitflag > 0 && mapOkFs && norm(sNextFs - sFs(:)) < 1e-7
            s = sFs(:);
            residual = residualFs;
            period = periodFs;
            ok = true;
            return;
        end
    catch
    end
end

for iter = 1:18
    [sNext, residual, period, mapOk] = sectionReturnMap(ode, s, section, direction, returnCount, cfg);
    if ~mapOk
        return;
    end
    r = sNext - s;
    if norm(r) < 1e-8
        ok = true;
        return;
    end

    J = zeros(2);
    h = 1e-5 * max(1, norm(s));
    for j = 1:2
        e = zeros(2, 1);
        e(j) = 1;
        [sp, ~, ~, okp] = sectionReturnMap(ode, s + h * e, section, direction, returnCount, cfg);
        if ~okp
            return;
        end
        J(:, j) = ((sp - (s + h * e)) - r) / h;
    end

    if rcond(J) < 1e-10
        delta = -pinv(J) * r;
    else
        delta = -J \ r;
    end

    baseNorm = norm(r);
    accepted = false;
    for ls = 0:8
        cand = s + (0.5^ls) * delta;
        [candNext, ~, candPeriod, candOk] = sectionReturnMap(ode, cand, section, direction, returnCount, cfg);
        if candOk && norm(candNext - cand) < baseNorm
            s = cand;
            period = candPeriod;
            accepted = true;
            break;
        end
    end
    if ~accepted
        return;
    end
end
[sNext, residual, period, mapOk] = sectionReturnMap(ode, s, section, direction, returnCount, cfg);
ok = mapOk && norm(sNext - s) < 1e-5;
end

function r = sectionResidualVector(ode, s, section, direction, returnCount, cfg)
[sNext, ~, ~, ok] = sectionReturnMap(ode, s(:), section, direction, returnCount, cfg);
if ok
    r = sNext - s(:);
else
    r = [1e3; 1e3];
end
end

function [sNext, residual, period, ok] = sectionReturnMap(ode, s, section, direction, returnCount, cfg)
x = section.point + section.basis * s(:);
period = 0;
ok = true;
for k = 1:returnCount
    f0 = ode(0, x, 0);
    xStart = x + 1e-7 * f0 / max(norm(f0), 1e-12);
    optsEvent = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol, ...
        'Events', @(t, y) localSectionEvent(t, y, section.normal, section.point, direction));
    [~, X, TE, XE] = ode45(@(t, y) ode(t, y, 0), [0, 30], xStart, optsEvent);
    if isempty(TE)
        ok = false;
        x = X(end, :)';
        break;
    end
    period = period + TE(end);
    x = XE(end, :)';
end
sNext = section.basis' * (x - section.point);
residual = norm(sNext - s(:));
end

function [value, isterminal, direction] = localSectionEvent(~, x, normal, point, eventDirection)
value = normal(:)' * (x(:) - point(:));
isterminal = 1;
direction = eventDirection;
end

function p = findPlanarPoincareFixedPoint(ode, x0, direction, tMax, cfg)
x = x0(:);
for k = 1:55
    [xNext, ok] = integratePlanarEvent(ode, x, 0, direction, tMax, cfg);
    if ~ok
        break;
    end
    x = [xNext(1); 0];
end
p = [x(1); 0];
end

function p = findStroboscopicFixedPoint(ode, x0, period, cfg)
x = x0(:);
opts = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol);
for k = 1:120
    [t, X] = ode45(@(t, y) ode(t, y, 0), [0, period], x, opts);
    assert(t(end)==period,'cycle:PartialPeriod','Integration stopped before one period.');
    x = X(end, :)';
    x(3) = 0;
end
p = x;
end

function p = forcedVdpPeriodicPoint(ode, period, cfg)
% Backward iteration supplies a seed for this particular forced oscillator.
% Refine it against the forward map with the same tolerances as training.
opts = odeset('RelTol',1e-11,'AbsTol',1e-13);
p = zeros(3,1);
for k = 1:22
    [t,X] = ode45(@(t,x) ode(t,x,0),[0,-period],p,opts);
    assert(t(end)==-period,'cycle:PartialPeriod','Backward shooting failed.');
    p = [X(end,1:2)';0];
end
opts = odeset('RelTol',cfg.odeRelTol,'AbsTol',cfg.odeAbsTol);
for k = 1:8
    r = defect(p);
    if norm(r)<1e-11, return; end
    J = zeros(2);
    for i = 1:2
        h = zeros(3,1); h(i) = 1e-5;
        J(:,i) = (defect(p+h)-defect(p-h))/(2*h(i));
    end
    assert(rcond(J)>1e-12,'cycle:SingularShooting','Singular shooting Jacobian.');
    p(1:2) = p(1:2) - J\r;
end
assert(norm(defect(p))<1e-9,'cycle:NoPeriodicPoint','Period-one shooting did not converge.');

    function residual = defect(x)
        [ts,Y] = ode45(@(t,z) ode(t,z,0),[0,period],x,opts);
        assert(ts(end)==period,'cycle:PartialPeriod','Forward shooting failed.');
        residual = Y(end,1:2)'-x(1:2);
    end
end
