
function [sigmaTop, sigmaBottom] = bending_stress(Menv, geometry)
%BENDING_STRESS Calculate applied flexural stress magnitudes.
%
% Inputs:
%   Menv     - Bending moment envelope (N mm)
%   geometry - Imported Onshape geometry
%
% Outputs:
%   sigmaTop    - Top compression stress (MPa)
%   sigmaBottom - Bottom tension stress (MPa)
%
% Assumption:
%   ybar is measured upward from the bottom of the section.

    %% 1. Cross-sectional properties
    
    I = geometry.I;
    ybar = geometry.ybar;
    H = geometry.H;
    
    %% 2. Distances from the neutral axis
    
    yTop = H - ybar;
    yBottom = ybar;
    
    %% 3. Validate geometry
    
    assert(all(I > 0), ...
        'Moment of inertia must be positive.');
    
    assert(all(yTop >= 0 & yBottom >= 0), ...
        'Invalid centroid or height values.');
    
    assert(isequal(size(Menv), size(I)), ...
        'Moment envelope and geometry must have matching sizes.');
    
    %% 4. Calculate bending stresses
    
    sigmaTop = Menv .* yTop ./ I;
    sigmaBottom = Menv .* yBottom ./ I;

end
