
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


%% 2. Import Data

design1name = 'Sample Curved';
design2name = 'Sample Flat';

design1 = importGeometry( ...
    fullfile(projectFolder, 'data', design1name, ...
    [design1name, '.xlsx']), ...
    fullfile(projectFolder, 'data', design1name, ...
    [design1name, ' Properties.xlsx']));

design2 = importGeometry( ...
    fullfile(projectFolder, 'data', design2name, ...
    [design2name, '.xlsx']), ...
    fullfile(projectFolder, 'data', design2name, ...
    [design2name, ' Properties.xlsx']));

material = material_properties();


%% 3. Bridge and Train Parameters

L = 1200;                   % Support span (mm)
x = design1.x;               % Positions along bridge (mm)

% Load Case 2: Base case (452 N)
% P = [91, 91, 67.5, 67.5, 67.5, 67.5];

% Load Case 2: Further Passes
P_total = 900;
P_lighter = P_total/3.629;
P = [P_lighter/2 * 1.1, P_lighter/2 * 1.1, P_lighter/2, P_lighter/2, P_lighter/2 * 1.529, P_lighter/2 * 1.529];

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


%% 7. Moving Train Analysis

[Venv, Menv] = moving_train(x, P, axleOffsets, L);

%% 8. Plot Force Envelopes

figure;

subplot(2, 1, 1);
plot(x, Venv, 'b', 'LineWidth', 1.5);
xlabel('Distance along bridge (mm)');
ylabel('Maximum |V| (N)');
title('Shear Force Envelope (SFE)');
grid on;

subplot(2, 1, 2);
plot(x, Menv, 'r', 'LineWidth', 1.5);
xlabel('Distance along bridge (mm)');
ylabel('Maximum M (N mm)');
title('Bending Moment Envelope (BME)');
grid on;

%% 9. Display Maximum Forces

fprintf('\nMOVING TRAIN RESULTS\n');

fprintf('Maximum shear force: %.2f N\n', ...
    max(Venv));

fprintf('Maximum bending moment: %.2f N mm\n', ...
    max(Menv));

% Locations of maximum values
[~, iV] = max(Venv);
[~, iM] = max(Menv);

fprintf('Maximum shear at x = %.0f mm\n', x(iV));
fprintf('Maximum moment at x = %.0f mm\n', x(iM));


%% 10. Applied Bending Stresses

% Curved bridge
[sigmaTopCurved, sigmaBottomCurved] = ...
    bending_stress(Menv, design1);

% Flat bridge
[sigmaTopFlat, sigmaBottomFlat] = ...
    bending_stress(Menv, design2);

%% 11. Display Maximum Bending Stresses

fprintf('\nCURVED BRIDGE\n');
fprintf('Maximum compression: %.3f MPa\n', ...
    max(sigmaTopCurved));
fprintf('Maximum tension: %.3f MPa\n', ...
    max(sigmaBottomCurved));

fprintf('\nFLAT BRIDGE\n');
fprintf('Maximum compression: %.3f MPa\n', ...
    max(sigmaTopFlat));
fprintf('Maximum tension: %.3f MPa\n', ...
    max(sigmaBottomFlat));

%% 12. Plot Bending Stresses

figure;

% Compression
subplot(2, 1, 1);

plot(x, sigmaTopCurved, 'b', 'LineWidth', 1.5);
hold on;
plot(x, sigmaTopFlat, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Compression Stress (MPa)');
title('Top Fibre Compression Stress');
legend('Curved', 'Flat');
grid on;

% Tension
subplot(2, 1, 2);

plot(x, sigmaBottomCurved, 'b', 'LineWidth', 1.5);
hold on;
plot(x, sigmaBottomFlat, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Tension Stress (MPa)');
title('Bottom Fibre Tension Stress');
legend('Curved', 'Flat');
grid on;


%% 13. Applied Shear Stresses

% Curved bridge
[tauCentCurved, tauGlueCurved] = ...
    shear_stress(Venv, design1);

% Flat bridge
[tauCentFlat, tauGlueFlat] = ...
    shear_stress(Venv, design2);

%% 14. Display Maximum Shear Stresses

fprintf('\nCURVED BRIDGE SHEAR STRESSES\n');
fprintf('Maximum matboard shear: %.3f MPa\n', ...
    max(tauCentCurved));
fprintf('Maximum glue shear: %.3f MPa\n', ...
    max(tauGlueCurved));

fprintf('\nFLAT BRIDGE SHEAR STRESSES\n');
fprintf('Maximum matboard shear: %.3f MPa\n', ...
    max(tauCentFlat));
fprintf('Maximum glue shear: %.3f MPa\n', ...
    max(tauGlueFlat));

%% 15. Plot Shear Stresses

figure;

% Matboard shear
subplot(2, 1, 1);

plot(x, tauCentCurved, 'b', 'LineWidth', 1.5);
hold on;
plot(x, tauCentFlat, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Shear Stress (MPa)');
title('Matboard Shear Stress at Neutral Axis');
legend('Curved', 'Flat');
grid on;

% Glue shear
subplot(2, 1, 2);

plot(x, tauGlueCurved, 'b', 'LineWidth', 1.5);
hold on;
plot(x, tauGlueFlat, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Glue Shear Stress (MPa)');
title('Glue Tab Shear Stress');
legend('Curved', 'Flat');
grid on;


%% 16. Organize Applied Stresses

% Curved bridge stresses
curvedStress.sigmaTop = sigmaTopCurved;
curvedStress.sigmaBottom = sigmaBottomCurved;
curvedStress.tauCent = tauCentCurved;
curvedStress.tauGlue = tauGlueCurved;

% Flat bridge stresses
flatStress.sigmaTop = sigmaTopFlat;
flatStress.sigmaBottom = sigmaBottomFlat;
flatStress.tauCent = tauCentFlat;
flatStress.tauGlue = tauGlueFlat;

%% 17. Calculate Material Factors of Safety

curvedFOS = failure_loads(curvedStress, material);
flatFOS = failure_loads(flatStress, material);

%% 18. Compare Results

fprintf('\n===== MATERIAL FOS COMPARISON =====\n');

fprintf('\n%-20s %-12s %-12s\n', ...
    'Failure Mode', 'Curved', 'Flat');

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Tension', curvedFOS.minTens, flatFOS.minTens);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Compression', curvedFOS.minComp, flatFOS.minComp);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Matboard Shear', curvedFOS.minShear, flatFOS.minShear);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Glue Shear', curvedFOS.minGlue, flatFOS.minGlue);

%% 19. Governing Material Failure Mode

fprintf('\nCURVED BRIDGE\n');
fprintf('Minimum FOS: %.3f\n', curvedFOS.minFOS);
fprintf('Failure mode: %s\n', curvedFOS.failureMode);

fprintf('\nFLAT BRIDGE\n');
fprintf('Minimum FOS: %.3f\n', flatFOS.minFOS);
fprintf('Failure mode: %s\n', flatFOS.failureMode);



%% 20. Plot Material Factors of Safety

figure;

% Flexural tension
subplot(2, 2, 1);
plot(x, curvedFOS.FOS_tens, 'b');
hold on;
plot(x, flatFOS.FOS_tens, 'r--');
yline(1, 'k:');
ylim([0, max([min(curvedFOS.FOS_tens), min(flatFOS.FOS_tens)]) * 3])
title('Flexural Tension FOS');
legend('Curved', 'Flat');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Flexural compression
subplot(2, 2, 2);
plot(x, curvedFOS.FOS_comp, 'b');
hold on;
plot(x, flatFOS.FOS_comp, 'r--');
yline(1, 'k:');
ylim([0, max([min(curvedFOS.FOS_comp), min(flatFOS.FOS_comp)]) * 3])
title('Flexural Compression FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Matboard shear
subplot(2, 2, 3);
plot(x, curvedFOS.FOS_shear, 'b');
hold on;
plot(x, flatFOS.FOS_shear, 'r--');
yline(1, 'k:');
title('Matboard Shear FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Glue shear
subplot(2, 2, 4);
plot(x, curvedFOS.FOS_glue, 'b');
hold on;
plot(x, flatFOS.FOS_glue, 'r--');
yline(1, 'k:');
title('Glue Shear FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

%{
TODO:
- critical buckling stress
- factors of safety
%}
