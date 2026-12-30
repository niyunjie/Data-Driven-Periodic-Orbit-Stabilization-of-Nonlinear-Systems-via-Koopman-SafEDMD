function basin = basinGrid(result, cfg, gridN, radiusScale, seed)
%BASINGRID Evaluate open/closed success on a deterministic section grid.

if nargin < 3; gridN = 31; end
if nargin < 4; radiusScale = 1.5; end
if nargin < 5; seed = cfg.seed + 12000; end

sys = result.system;
dict = result.selected.dict;
model = result.selected.model;
K = result.selected.K;
radius = sys.testRadius * radiusScale;

if sys.q == 1
    xiGrid = linspace(-radius, radius, gridN);
    [closedSuccess, closedFinal, closedEscape] = evalLine(sys, dict, model, K, cfg, xiGrid, true);
    [openSuccess, openFinal, openEscape] = evalLine(sys, dict, model, K, cfg, xiGrid, false);
    basin = struct('q', 1, 'x', xiGrid, 'y', [], 'radius', radius, ...
        'closedSuccess', closedSuccess, 'openSuccess', openSuccess, ...
        'closedFinal', closedFinal, 'openFinal', openFinal, ...
        'closedEscape', closedEscape, 'openEscape', openEscape);
else
    rng(seed,'twister');
    x = linspace(-radius, radius, gridN);
    y = linspace(-radius, radius, gridN);
    closedSuccess = false(gridN, gridN);
    openSuccess = false(gridN, gridN);
    closedEscape = false(gridN, gridN);
    openEscape = false(gridN, gridN);
    closedFinal = nan(gridN, gridN);
    openFinal = nan(gridN, gridN);

    for iy = 1:gridN
        for ix = 1:gridN
            xi0 = [x(ix); y(iy)];
            [closedSuccess(iy, ix), closedEscape(iy, ix), closedFinal(iy, ix)] = ...
                evalOne(sys, dict, model, K, cfg, xi0, true);
            [openSuccess(iy, ix), openEscape(iy, ix), openFinal(iy, ix)] = ...
                evalOne(sys, dict, model, K, cfg, xi0, false);
        end
    end
    basin = struct('q', 2, 'x', x, 'y', y, 'radius', radius, ...
        'closedSuccess', closedSuccess, 'openSuccess', openSuccess, ...
        'closedFinal', closedFinal, 'openFinal', openFinal, ...
        'closedEscape', closedEscape, 'openEscape', openEscape);
end
end

function [success, finalNorm, escaped] = evalLine(sys, dict, model, K, cfg, xiGrid, closedLoop)
success = false(size(xiGrid));
escaped = false(size(xiGrid));
finalNorm = nan(size(xiGrid));
for i = 1:numel(xiGrid)
    [success(i), escaped(i), finalNorm(i)] = evalOne(sys, dict, model, K, cfg, xiGrid(i), closedLoop);
end
end

function [success, escaped, finalNorm] = evalOne(sys, dict, model, K, cfg, xi0, closedLoop)
xi = xi0(:);
escaped = false;
success = false;
finalNorm = Inf;
for k = 1:sys.nSteps
    if closedLoop
        z = liftData(dict, xi);
        vRaw = K * z;
        v = max(min(vRaw, cfg.vClip), -cfg.vClip);
    else
        v = 0;
    end
    [eta, ok] = poincareReturn(sys, xi, v, cfg, false);
    if ~ok || norm(eta) > sys.escapeRadius || any(~isfinite(eta))
        escaped = true;
        return;
    end
    xi = eta;
end
finalNorm = norm(xi);
success = finalNorm < sys.successTol;
end
