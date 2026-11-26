
function result = optimize_diaphragms(geometry, material, ...
    tauCent, otherMinFOS, step, minSpacing)
%OPTIMIZE_DIAPHRAGMS Optimize nonuniform diaphragm locations.
%
% Uses dynamic programming to find the minimum number of
% diaphragms required so web shear buckling no longer governs.
%
% Accounts for varying web height, thickness, and shear stress.
%
% Inputs:
%   geometry    - Imported bridge geometry
%   material    - Matboard material properties
%   tauCent     - Applied web shear stress envelope (MPa)
%   otherMinFOS - Minimum FOS excluding Case 4
%   step        - Candidate location increment (mm)
%   minSpacing  - Minimum allowed diaphragm spacing (mm)
%
% Output:
%   result.positions     - Diaphragm positions (mm)
%   result.spacings      - Individual panel lengths (mm)
%   result.numDiaphragms - Total number of diaphragms
%   result.FOS           - Case 4 FOS along the bridge
%   result.tauCr         - Critical shear stress (MPa)
%   result.minFOS        - Minimum Case 4 FOS
%   result.converged     - Whether target FOS was achieved

    %% 1. Default settings

    if nargin < 5 || isempty(step)
        step = 10;
    end

    if nargin < 6 || isempty(minSpacing)
        minSpacing = 50;
    end

    %% 2. Extract geometry and material

    x = geometry.x(:);

    h = geometry.H(:) - geometry.properties.deckHeight;
    t = geometry.webThickness(:);
    tau = abs(tauCent(:));

    E = material.E;
    nu = material.nu;

    %% 3. Validate inputs

    assert(numel(x) == numel(h) && ...
        numel(x) == numel(t) && ...
        numel(x) == numel(tau), ...
        'Geometry and stress arrays must match.');

    assert(all(isfinite(x)) && all(diff(x) > 0), ...
        'Bridge positions must be finite and increasing.');

    assert(all(isfinite(h)) && all(h > 0), ...
        'Web height must be positive.');

    assert(all(isfinite(t)) && all(t > 0), ...
        'Web thickness must be positive.');

    assert(all(isfinite(tau)) && all(tau >= 0), ...
        'Applied shear stresses must be valid.');

    assert(isfinite(otherMinFOS) && otherMinFOS > 0, ...
        'Target FOS must be positive and finite.');

    assert(isfinite(step) && step > 0 && ...
        isfinite(minSpacing) && minSpacing > 0, ...
        'Step and minimum spacing must be positive.');

    %% 4. Generate candidate diaphragm positions

    % Regularly spaced candidate locations
    candidates = x(1):step:x(end);

    % Detect changes in web thickness
    thicknessChanges = find(abs(diff(t)) > 1e-9);

    % Include both sides of each thickness transition
    transitionX = [ ...
        x(thicknessChanges); ...
        x(thicknessChanges + 1)];

    % Include supports and thickness transitions
    candidates = unique([ ...
        candidates(:); ...
        transitionX(:); ...
        x(1); ...
        x(end)]);

    N = numel(candidates);

    %% 5. Evaluate every possible web panel

    % panelFOS(i,j) stores the minimum shear buckling
    % FOS for the panel between candidates i and j.
    panelFOS = -inf(N, N);

    for i = 1:N-1

        for j = i+1:N

            % Panel length
            a = candidates(j) - candidates(i);

            if a < minSpacing
                continue;
            end

            % Include all geometry points within the panel,
            % plus the endpoints if they are off-grid.
            xp = unique([ ...
                candidates(i); ...
                x(x > candidates(i) & x < candidates(j)); ...
                candidates(j)]);

            % Interpolate local properties
            hp = interp1(x, h, xp, 'linear');
            tp = interp1(x, t, xp, 'linear');
            taup = interp1(x, tau, xp, 'linear');

            % Shear buckling coefficient
            ratio = a ./ hp;
            kv = zeros(size(ratio));

            shortPanel = ratio < 1;

            kv(shortPanel) = 4 + ...
                5.34 ./ ratio(shortPanel).^2;

            kv(~shortPanel) = 5.34 + ...
                4 ./ ratio(~shortPanel).^2;

            % Critical shear buckling stress
            tauCr = (kv .* pi^2 .* E) ./ ...
                (12 .* (1 - nu^2)) .* (tp ./ hp).^2;

            % Factor of safety
            FOS = inf(size(taup));

            loaded = taup > 1e-10;

            FOS(loaded) = tauCr(loaded) ./ taup(loaded);

            % Weakest location within this panel
            panelFOS(i, j) = min(FOS);

        end

    end

    %% 6. Dynamic programming

    % Minimum number of panels to reach each candidate
    dp = inf(N, 1);

    % Best minimum FOS among equal-count solutions
    bestMargin = -inf(N, 1);

    % Previous diaphragm position
    previous = zeros(N, 1);

    % Left support is the starting point
    dp(1) = 0;
    bestMargin(1) = inf;

    for j = 2:N

        for i = 1:j-1

            % Skip unreachable starting positions
            if isinf(dp(i))
                continue;
            end

            % Skip panels that do not meet the target
            if panelFOS(i, j) < otherMinFOS
                continue;
            end

            % Candidate number of panels
            newCount = dp(i) + 1;

            % Minimum FOS of the complete candidate path
            newMargin = min(bestMargin(i), panelFOS(i, j));

            % Minimize count first, maximize FOS second
            if newCount < dp(j) || ...
                    (newCount == dp(j) && ...
                     newMargin > bestMargin(j))

                dp(j) = newCount;
                bestMargin(j) = newMargin;
                previous(j) = i;

            end

        end

    end

    %% 7. Reconstruct selected diaphragm positions

    converged = isfinite(dp(end));

    if converged

        indices = N;

        while indices(1) ~= 1
            indices = [previous(indices(1)); indices];
        end

        positions = candidates(indices);

    else

        % No feasible solution under the current constraints.
        % Return a two-end-diaphragm baseline.
        positions = [x(1); x(end)];

    end

    %% 8. Calculate Case 4 FOS for selected layout

    % At interior diaphragm positions, retain the lower
    % FOS from the two adjacent panels.
    FOS = inf(size(x));
    tauCr = inf(size(x));

    for k = 1:numel(positions)-1

        a = positions(k+1) - positions(k);

        mask = x >= positions(k) & ...
               x <= positions(k+1);

        hp = h(mask);
        tp = t(mask);
        taup = tau(mask);

        ratio = a ./ hp;
        kv = zeros(size(ratio));

        shortPanel = ratio < 1;

        kv(shortPanel) = 4 + ...
            5.34 ./ ratio(shortPanel).^2;

        kv(~shortPanel) = 5.34 + ...
            4 ./ ratio(~shortPanel).^2;

        tauCrPanel = (kv .* pi^2 .* E) ./ ...
            (12 .* (1 - nu^2)) .* (tp ./ hp).^2;

        FOSPanel = inf(size(taup));
        loaded = taup > 1e-10;

        FOSPanel(loaded) = ...
            tauCrPanel(loaded) ./ taup(loaded);

        FOS(mask) = min(FOS(mask), FOSPanel);
        tauCr(mask) = min(tauCr(mask), tauCrPanel);

    end

    %% 9. Store results

    result.positions = positions(:)';
    result.spacings = diff(result.positions);

    result.numDiaphragms = numel(result.positions);

    % Mean spacing for compatibility with existing main.m
    result.spacing = mean(result.spacings);

    result.FOS = reshape(FOS, size(tauCent));
    result.tauCr = reshape(tauCr, size(tauCent));

    result.minFOS = min(FOS);
    result.targetFOS = otherMinFOS;

    % Convergence requires an actual feasible layout
    result.converged = converged && ...
        result.minFOS >= otherMinFOS - 1e-9;

end
