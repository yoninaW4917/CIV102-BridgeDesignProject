function [V, M] = shear_moment(x, P, axleX, RA)
%SHEAR_MOMENT Calculate shear force and bending moment.
%
% Inputs:
%   x     - Positions along bridge (mm)
%   P     - Axle loads (N)
%   axleX - Axle positions (mm)
%   RA    - Left support reaction (N)
%
% Outputs:
%   V - Shear force diagram (N)
%   M - Bending moment diagram (N mm)

% Initialize shear force and bending moment
V = RA * ones(size(x));
M = RA * x;
    
    % Apply each axle load
    for i = 1:length(P)
    
        % Shear force decreases after each load
        V = V - P(i) * (x >= axleX(i));
    
        % Bending moment contribution (only to its right
        M = M - P(i) .* max(x - axleX(i), 0);
    
    end

end
