function result = optimize_web_reinforcement(geometry, webFOS, material, options)
%OPTIMIZE_WEB_REINFORCEMENT Rank possible full-height web patches.
%
% This is a CANDIDATE SCREENING TOOL, not a strength optimizer. Adding a
% patch changes A, ybar, I, and Q; these MUST be recomputed in Onshape (or
% by a validated parametric section model) before new FOS is claimed.
%
% Inputs:
%   geometry.x, geometry.H, geometry.properties.deckHeight
%   webFOS.shear, webFOS.flexBuck, webFOS.shearBuck : FOS vs x
%   material.t : single-layer thickness (mm)
%   options.targetFOS : desired minimum FOS for these modes
%   options.patchLength : candidate reinforcement length (mm)
%   options.step : candidate starting-position grid (mm)
%   options.areaBudget : max additional matboard area (mm^2)
%   options.maxPatches : max number of disjoint patches
%
% Result:
%   .patches : table with Start_mm, End_mm, AddedArea_mm2, RiskScore
%   .addedArea : additional sheet area (mm^2)
%   .estimatedBaseArea : approximate baseline sheet area (mm^2)
%   .estimatedTotalArea : baseline + proposed patch area (mm^2)
%   .covered : logical vector indicating candidate regions
%
% A patch adds one layer to EACH of two webs, from the bottom of the
% top deck to the web bottom, as a preliminary cutting-area estimate.


    arguments
        geometry (1,1) struct
        webFOS (1,1) struct
        material (1,1) struct
        options (1,1) struct
    end
    
    % Validate optimization settings
    assert(options.targetFOS > 0, ...
        'Target FOS must be positive.');
    
    assert(options.patchLength > 0 && options.step > 0, ...
        'Patch length and step must be positive.');
    
    assert(options.areaBudget >= 0, ...
        'Area budget cannot be negative.');
    
    assert(options.maxPatches >= 0 && ...
        mod(options.maxPatches, 1) == 0, ...
        'Maximum patches must be a nonnegative integer.');


    x = geometry.x(:);
    h = geometry.H(:) - geometry.properties.deckHeight;
    A = geometry.A(:);
    f = [webFOS.shear(:), webFOS.flexBuck(:), webFOS.shearBuck(:)];

    assert(numel(x) == numel(h) && numel(x) == size(f,1) && ...
        numel(x) == numel(A), 'FOS and geometry sizes do not match.');
    assert(all(isfinite(x)) && all(diff(x) > 0), ...
        'Positions must be finite and strictly increasing.');
    assert(all(isfinite(h) & h > 0) && all(isfinite(A) & A > 0), ...
        'Invalid section geometry.');
    assert(~any(isnan(f(:))) && all(f(:) > 0), ...
        'FOS values must be positive or Inf.');
    assert(material.t > 0, 'Material thickness must be positive.');

    % Risk is positive where one or more web failure modes miss the target.
    % This is a ranking metric ONLY, not a prediction of patch benefit.
    deficit = max(0, options.targetFOS ./ f - 1);
    risk = max(deficit, [], 2);

    % Estimate flat sheet area from section volume / one-layer thickness.
    % Omits outside-span ends, splices, diaphragms, cut waste, etc.
    baseArea = trapz(x, A) / material.t;

    starts = (x(1):options.step:(x(end)-options.patchLength))';
    if isempty(starts)
        error('Patch length exceeds the available span.');
    end
    starts = unique([starts; x(end)-options.patchLength]);

    segments = zeros(0,4);   % [start, end, area, risk score]
    chosen = false(size(starts));
    covered = false(size(x));
    usedArea = 0;

    for pass = 1:options.maxPatches
        bestIdx = 0;
        bestRatio = 0;
        bestData = [];

        for k = 1:numel(starts)
            if chosen(k), continue; end
            a = starts(k);
            b = a + options.patchLength;

            if ~isempty(segments) && ...
                    any(a < segments(:,2) & b > segments(:,1))
                continue; % No overlapping patches
            end

            mask = x >= a & x <= b;
            if nnz(mask) < 2, continue; end

            % Two webs; each patch follows the local web-height profile.
            addedArea = 2 * trapz(x(mask), h(mask));
            if usedArea + addedArea > options.areaBudget, continue; end

            % Count only deficit not already covered by another patch.
            localRisk = risk;
            localRisk(covered) = 0;
            score = trapz(x(mask), localRisk(mask));
            ratio = score / max(addedArea, eps);

            if ratio > bestRatio
                bestRatio = ratio;
                bestIdx = k;
                bestData = [a, b, addedArea, score];
            end
        end

        % Stop if no uncovered risk reduction opportunity fits the budget.
        if bestIdx == 0 || bestRatio <= 0, break; end

        segments(end+1,:) = bestData; %#ok<AGROW>
        chosen(bestIdx) = true;
        usedArea = usedArea + bestData(3);
        covered(x >= bestData(1) & x <= bestData(2)) = true;
    end

    result.patches = array2table(segments, 'VariableNames', ...
        {'Start_mm', 'End_mm', 'AddedArea_mm2', 'RiskScore'});
    result.addedArea = usedArea;
    result.estimatedBaseArea = baseArea;
    result.estimatedTotalArea = baseArea + usedArea;
    result.covered = reshape(covered, size(geometry.x));
    result.risk = reshape(risk, size(geometry.x));
    result.remainingRisk = trapz(x, risk .* double(~covered));
    result.areaBudget = options.areaBudget;
    result.targetFOS = options.targetFOS;
    result.proposedThicknessIncrement = material.t;
end
