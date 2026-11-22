function [RA, RB] = calculate_reactions(P, axleX, L)
%CALCULATE_REACTIONS Calculate simply supported reactions.
% sum of load times axle pos over length
%
% Inputs:
%   P     - Axle loads (N)
%   axleX - Axle positions (mm)
%   L     - Support span (mm)
%
% Outputs:
%   RA - Left support reaction (N)
%   RB - Right support reaction (N)

    % Sum of moments about the left support
    RB = sum(P .* axleX) / L;
    
    % Sum of vertical forces
    RA = sum(P) - RB;

end
