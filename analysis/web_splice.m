function result = web_splice(geometry, material, ...
    Menv, tauCent, spliceX, targetFOS)

x = geometry.x(:);

% Locate the splice
[~, idx] = min(abs(x - spliceX));

% Local properties
t = geometry.webThickness(idx);
H = geometry.H(idx);
ybar = geometry.ybar(idx);
I = geometry.I(idx);

deckHeight = geometry.properties.deckHeight;

% Largest distance from neutral axis to web edge
c = max(ybar, H - deckHeight - ybar);

% Maximum longitudinal web bending stress
sigmaWeb = abs(Menv(idx)) * c / I;

% Approximate peak web shear stress
tauWeb = abs(tauCent(idx));

% Allowable glue shear stress
tauAllow = material.tauG / targetFOS;

% Preliminary required overlap length
overlapLength = t * hypot(sigmaWeb, tauWeb) / tauAllow;

% Approximate full-height bonded area
webHeight = H - deckHeight;
bondArea = overlapLength * webHeight;

result.spliceX = x(idx);
result.overlapLength = overlapLength;
result.bondArea = bondArea;
result.sigmaWeb = sigmaWeb;
result.tauWeb = tauWeb;
end