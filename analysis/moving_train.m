function [Venv, Menv] = moving_train(x, P, axleOffsets, L)
%MOVING_TRAIN Calculate moving train force envelopes.
%
% Inputs:
%   x           - Positions along bridge (mm)
%   P           - Individual axle loads (N)
%   axleOffsets - Axle positions relative to first axle (mm)
%   L           - Support span (mm)
%
% Outputs:
%   Venv - Maximum absolute shear force at each x (N)
%   Menv - Maximum bending moment at each x (N mm)

% Initialize envelopes
Venv = zeros(size(x));
Menv = zeros(size(x));

% Move train in 1 mm increments
trainPositions = -max(axleOffsets):1:L;

% Consider locomotive on either end
for direction = 1:2

    if direction == 1
        loads = P;
    else
        loads = fliplr(P);
    end

    % Move train across bridge
    for trainStart = trainPositions

        % Calculate axle positions
        axleX = trainStart + axleOffsets;

        % Find axles currently on bridge
        onBridge = (axleX >= 0) & (axleX <= L);

        activeX = axleX(onBridge);
        activeP = loads(onBridge);

        % Skip if no axles are on bridge
        if isempty(activeX)
            continue;
        end

        % Calculate support reactions
        [RA, ~] = calculate_reactions( ...
            activeP, activeX, L);

        % Calculate SFD and BMD
        [V, M] = shear_moment( ...
            x, activeP, activeX, RA);

        % Update maximum force envelopes
        Venv = max(Venv, abs(V));
        Menv = max(Menv, M);

    end
end

end
