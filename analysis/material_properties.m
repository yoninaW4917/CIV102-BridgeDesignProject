
function material = material_properties()
%MATERIAL_PROPERTIES Material properties from CIV102 Table 2.
%
% Source: CIV102 Bridge Design Project, Section 1.7.
%
% Units:
%   Stress and Young's modulus: MPa (N/mm^2)
%   Thickness: mm

    %% Matboard properties
    
    material.t = 1.27;         % Thickness (mm)
    material.sigmaT = 30;      % Tensile strength (MPa)
    material.sigmaC = 6;       % Compressive strength (MPa)
    material.tauM = 4;         % Shear strength (MPa)
    material.E = 4000;         % Young's modulus (MPa)
    material.nu = 0.2;         % Poisson's ratio
    
    %% Contact cement properties
    
    material.tauG = 2;         % Shear strength (MPa)

end
