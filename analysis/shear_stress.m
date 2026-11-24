
function [tauCent, tauGlue] = shear_stress(Venv, geometry)
%SHEAR_STRESS Calculate applied shear stress magnitudes.
%
% Inputs:
%   Venv     - Absolute shear force envelope (N)
%   geometry - Imported Onshape geometry
%
% Outputs:
%   tauCent - Matboard shear stress at neutral axis (MPa)
%   tauGlue - Average glue shear stress (MPa)

    %% 1. Cross-sectional properties
    
    I = geometry.I;
    Qcent = geometry.Qcent;
    Qglue = geometry.Qglue;
    
    %% 2. Effective shear widths
    
    % Combined width of webs at neutral axis
    bCent = geometry.properties.webWidth;
    
    % Two glue tabs, each with the specified width
    nGlueTabs = 2;
    bGlue = nGlueTabs * geometry.properties.glueTabWidth;
    
    %% 3. Validate inputs
    
    assert(all(I > 0), ...
        'Moment of inertia must be positive.');
    
    assert(bCent > 0 && bGlue > 0, ...
        'Effective shear widths must be positive.');
    
    assert(isequal(size(Venv), size(I)), ...
        'Shear envelope and geometry must match.');
    
    %% 4. Matboard shear stress
    
    tauCent = Venv .* abs(Qcent) ./ (I .* bCent);
    
    %% 5. Glue shear stress
    
    tauGlue = Venv .* abs(Qglue) ./ (I .* bGlue);

end
