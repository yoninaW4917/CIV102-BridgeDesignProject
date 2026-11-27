
function result = buckling_case2(sigmaTop, geometry, material)
%BUCKLING_CASE2 Side flange flexural buckling.
%
% Assumptions:
%   - One longitudinal edge supported
%   - Opposite longitudinal edge free
%   - Long plate approximation, k = 0.43
%
% Inputs:
%   sigmaTop - Applied top compression stress (MPa)
%   geometry - Imported bridge geometry
%   material - Matboard material properties
%
% Output:
%   result - Buckling capacity and FOS

    %% 1. Plate parameters
    
    E = material.E;
    nu = material.nu;
    t = geometry.properties.deckHeight;
    
    % Unsupported side flange width
    b = geometry.properties.bucklingWidth2;
    
    % Buckling coefficient
    k = 0.425;
    
    %% 2. Critical buckling stress
    
    sigmaCr = (k * pi^2 * E) / ...
        (12 * (1 - nu^2)) .* (t ./ b).^2;
    
    %% 3. Factor of safety
    
    FOS = inf(size(sigmaTop));
    
    % Avoid division by near-zero stresses
    mask = sigmaTop > 1e-10;
    
    FOS(mask) = sigmaCr ./ sigmaTop(mask);
    
    %% 4. Store results
    
    result.sigmaCr = sigmaCr;
    result.FOS = FOS;
    result.minFOS = min(FOS);

end
