
function result = buckling_case3(sigmaTop, geometry, material)
%BUCKLING_CASE3 Flexural buckling of compressed web.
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
t = geometry.webThickness;

% Compressed web height (mm)
b = geometry.H - geometry.properties.deckHeight ...
    - geometry.ybar;

% Buckling coefficient (assumed simply supported)
k = 4;

%% 2. Validate geometry

assert(all(b > 0), ...
    'Compressed web height must be positive.');

%% 3. Critical buckling stress

sigmaCr = (k * pi^2 * E) / ...
    (12 * (1 - nu^2)) .* (t ./ b).^2;

%% 4. Factor of safety

FOS = inf(size(sigmaTop));
mask = sigmaTop > 1e-10;

FOS(mask) = sigmaCr(mask) ./ sigmaTop(mask);

%% 5. Store results

result.sigmaCr = sigmaCr;
result.FOS = FOS;
result.minFOS = min(FOS);

end
