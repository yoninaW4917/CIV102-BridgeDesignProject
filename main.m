
clear;
clc;
close all;

%% 1. Setup

% Find the project folder
projectFolder = fileparts(mfilename('fullpath'));

% Set current folder
cd(projectFolder);

% Allow access to analysis functions
addpath(fullfile(projectFolder, 'analysis'));

%% 2. Import Onshape Data
curved = importGeometry( ...
    fullfile(projectFolder, 'data', 'Sample Curved.xlsx'));

flat = importGeometry( ...
    fullfile(projectFolder, 'data', 'Sample Flat.xlsx'));


%% 3. Bridge and Train Parameters

L = 1200;                   % Support span (mm)
x = curved.x;               % Positions along bridge (mm)

% Load Case 2: Base case (452 N)
P = [91, 91, 67.5, 67.5, 67.5, 67.5];

% Axle positions relative to first axle (mm)
axleOffsets = [0, 176, 340, 516, 680, 856];

% Centre train on bridge
trainStart = (L - axleOffsets(end)) / 2;
axleX = trainStart + axleOffsets;

%% 4. Calculate Support Reactions

[RA, RB] = calculate_reactions(P, axleX, L);

fprintf('Left reaction RA: %.2f N\n', RA);
fprintf('Right reaction RB: %.2f N\n', RB);

%% 5. Calculate Shear and Bending Moment

[V, M] = shear_moment(x, P, axleX, RA);

%% 6. Plot SFD and BMD

figure;

subplot(2, 1, 1);
plot(x, V, 'b', 'LineWidth', 1.5);
yline(0, 'k');
xlabel('Distance along bridge (mm)');
ylabel('Shear Force (N)');
title('Shear Force Diagram');
grid on;

subplot(2, 1, 2);
plot(x, M, 'r', 'LineWidth', 1.5);
yline(0, 'k');
xlabel('Distance along bridge (mm)');
ylabel('Bending Moment (N mm)');
title('Bending Moment Diagram');
grid on;
