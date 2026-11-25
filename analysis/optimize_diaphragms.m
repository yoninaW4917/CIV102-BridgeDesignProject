
function result = optimize_diaphragms(geometry, material, ...
    tauCent, otherMinFOS)
%OPTIMIZE_DIAPHRAGMS Find minimum diaphragm count
% so shear buckling no longer governs.
%
% Inputs:
%   geometry    - Bridge geometry
%   material    - Matboard properties
%   tauCent     - Applied web shear stress (MPa)
%   otherMinFOS - Minimum FOS of all other failure modes
%
% Output:
%   result - Selected diaphragm configuration

%% 1. Initialize parameters

numDiaphragms = 2;
maxDiaphragms = 30;

%% 2. Increase diaphragm count

while numDiaphragms <= maxDiaphragms

    % Calculate shear buckling FOS
    result = buckling_case4( ...
        geometry, material, tauCent, numDiaphragms);

    % Stop when Case 4 no longer governs
    if result.minFOS >= otherMinFOS
        result.converged = true;
        return;
    end

    % Add one diaphragm
    numDiaphragms = numDiaphragms + 1;

end

% Target not reached within the limit
result.converged = false;

end
