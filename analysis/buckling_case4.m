
function result = buckling_case4(geometry, material, tauCent, numDiaphragms)
%BUCKLING_CASE4 Calculate web shear buckling capacity.
%
% Inputs:
%   geometry      - Bridge geometry
%   material      - Matboard properties
%   tauCent       - Applied web shear stress (MPa)
%   numDiaphragms - Total diaphragms, including both ends
%
% Output:
%   result - Shear buckling capacity and FOS

    %% 1. Plate parameters
    
    E = material.E;
    nu = material.nu;
    t = geometry.webThickness;   
    
    L = 1200;
    
    % Unsupported web height (mm)
    h = geometry.H - geometry.properties.deckHeight;
    
    % Diaphragm spacing (mm)
    a = L / (numDiaphragms - 1);
    
    %% 2. Validate parameters
    
    assert(numDiaphragms >= 2 && ...
        numDiaphragms == floor(numDiaphragms), ...
        'Number of diaphragms must be an integer >= 2.');
    
    assert(all(h > 0), ...
        'Unsupported web height must be positive.');
    
    assert(isequal(size(h), size(tauCent)), ...
        'Web height and shear stress must have matching sizes.');
    
    %% 3. Shear buckling coefficient
    
    ratio = a ./ h;
    
    kv = zeros(size(h));
    
    shortPanel = ratio < 1;
    
    kv(shortPanel) = 4 + ...
        5.34 ./ ratio(shortPanel).^2;
    
    kv(~shortPanel) = 5.34 + ...
        4 ./ ratio(~shortPanel).^2;
    
    %% 4. Critical shear buckling stress
    
    tauCr = (kv .* pi^2 .* E) ./ ...
        (12 .* (1 - nu^2)) .* (t ./ h).^2;
    
    %% 5. Factor of safety
    
    FOS = inf(size(tauCent));
    
    mask = tauCent > 1e-10;
    
    FOS(mask) = tauCr(mask) ./ tauCent(mask);
    
    %% 6. Store results
    
    result.numDiaphragms = numDiaphragms;
    result.spacing = a;
    result.tauCr = tauCr;
    result.FOS = FOS;
    result.minFOS = min(FOS);

end
