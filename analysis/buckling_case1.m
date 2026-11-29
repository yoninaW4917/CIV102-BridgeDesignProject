
function result = buckling_case1(sigmaTop, geometry, material)
%BUCKLING_CASE1 Central top flange buckling.
%
% Assumptions:
%   - Plate supported along all four edges
%   - Simply supported plate buckling coefficient k = 4
%   - One matboard layer acts as the buckling plate
%
% Inputs:
%   sigmaTop - Applied compression stress (MPa)
%   geometry - Imported bridge geometry and properties
%   material - Matboard material properties
%
% Output:
%   result - Buckling capacity and factor of safety

    %% 1. Plate parameters
    
    E = material.E;
    nu = material.nu;
    t = geometry.deckThickness;
    
    b = geometry.properties.bucklingWidth1;
    
    % Buckling coefficient
    k = 4;
    
    %% 2. Critical buckling stress
    
    sigmaCr = (k * pi^2 * E) ./ ...
        (12 * (1 - nu^2)) .* (t ./ b).^2;
    
    %% 3. Factor of safety
    
    FOS = inf(size(sigmaTop));
    
    % Avoid dividing by near-zero applied stresses
    mask = sigmaTop > 1e-10;

    size(sigmaCr)
    size(sigmaTop(mask))
    
    FOS(mask) = sigmaCr(mask) ./ sigmaTop(mask);
    
    %% 4. Store results
    
    result.sigmaCr = min(sigmaCr);
    result.FOS = FOS;
    result.minFOS = min(FOS);

end
