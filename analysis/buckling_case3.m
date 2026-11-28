
function result = buckling_case3(Menv, geometry, material)
%BUCKLING_CASE3 Flexural buckling of compressed web.
%
% Inputs:
%   Menv     - Applied bending moment envelope (N mm)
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

% Buckling coefficient for assumed web model
k = 6;

%% 2. Validate geometry

assert(all(b > 0), ...
    'Compressed web height must be positive.');

assert(all(geometry.I > 0), ...
    'Second moment of area must be positive.');

assert(isequal(size(Menv), size(b)), ...
    'Moment envelope and web geometry must match.');

%% 3. Critical buckling stress

sigmaCr = (k * pi^2 * E) / ...
    (12 * (1 - nu^2)) .* (t ./ b).^2;

%% 4. Applied maximum web compression stress

% Stress at the top of the web, below the top flange
sigmaWeb = Menv .* b ./ geometry.I;

%% 5. Factor of safety

FOS = inf(size(sigmaWeb));

mask = sigmaWeb > 1e-10;

FOS(mask) = sigmaCr(mask) ./ sigmaWeb(mask);

%% 6. Store results

result.sigmaCr = sigmaCr;
result.sigmaWeb = sigmaWeb;
result.FOS = FOS;
result.minFOS = min(FOS);

end
