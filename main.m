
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

d1Name = 'Bridge V10.1';
d2Name = 'Bridge V10.3';

d1 = importGeometry( ...
    fullfile(projectFolder, 'data', d1Name, ...
    [d1Name, '.xlsx']), ...
    fullfile(projectFolder, 'data', d1Name, ...
    [d1Name, ' Properties.xlsx']));

d2 = importGeometry( ...
    fullfile(projectFolder, 'data', d2Name, ...
    [d2Name, '.xlsx']), ...
    fullfile(projectFolder, 'data', d2Name, ...
    [d2Name, ' Properties.xlsx']));

material = material_properties();


%% 3. Bridge and Train Parameters

L = 1200;                   % Support span (mm)
x = d1.x;               % Positions along bridge (mm)

% Load Case 2: Base case (452 N)
% P = [91, 91, 67.5, 67.5, 67.5, 67.5];

% Load Case 2: Further Passes
P_total = 1350;
P_lighter = P_total/3.629;
P = [P_lighter/2 * 1.1, P_lighter/2 * 1.1, P_lighter/2, P_lighter/2, P_lighter/2 * 1.529, P_lighter/2 * 1.529];

% Axle positions relative to first axle (mm)
axleOffsets = [0, 176, 340, 516, 680, 856];

% Centre train on bridge
trainStart = (L - axleOffsets(end)) / 2;
axleX = trainStart + axleOffsets;

%% Outdated Code for Single Centered Train Evaluation

% %% 4. Calculate Support Reactions
% 
% [RA, RB] = calculate_reactions(P, axleX, L);
% 
% fprintf('Left reaction RA: %.2f N\n', RA);
% fprintf('Right reaction RB: %.2f N\n', RB);
% 
% %% 5. Calculate Shear and Bending Moment
% 
% [V, M] = shear_moment(x, P, axleX, RA);
% 
% %% 6. Plot SFD and BMD
% 
% figure("Name", "Centered SFD / BMD");
% 
% subplot(2, 1, 1);
% plot(x, V, 'b', 'LineWidth', 1.5);
% yline(0, 'k');
% xlabel('Distance along bridge (mm)');
% ylabel('Shear Force (N)');
% title('Shear Force Diagram');
% grid on;
% 
% subplot(2, 1, 2);
% plot(x, M, 'r', 'LineWidth', 1.5);
% yline(0, 'k');
% xlabel('Distance along bridge (mm)');
% ylabel('Bending Moment (N mm)');
% title('Bending Moment Diagram');
% grid on;

%% 7. Moving Train Analysis

[Venv, Menv] = moving_train(x, P, axleOffsets, L);

%% 8. Plot Force Envelopes

figure("Name", "SFD / BMD Envelopes");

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

% Design 1
[sigmaTopD1, sigmaBottomD1] = ...
    bending_stress(Menv, d1);

% Design 2
[sigmaTopD2, sigmaBottomD2] = ...
    bending_stress(Menv, d2);

%% 11. Display Maximum Bending Stresses

fprintf(['\n', upper(d1Name), ' AXIAL BENDING STRESSES\n']);
fprintf('Maximum compression: %.3f MPa\n', ...
    max(sigmaTopD1));
fprintf('Maximum tension: %.3f MPa\n', ...
    max(sigmaBottomD1));

fprintf(['\n', upper(d2Name), ' AXIAL BENDING STRESSES\n']);
fprintf('Maximum compression: %.3f MPa\n', ...
    max(sigmaTopD2));
fprintf('Maximum tension: %.3f MPa\n', ...
    max(sigmaBottomD2));

%% 12. Plot Bending Stresses

figure("Name", 'Bending Stresses');

% Compression
subplot(2, 1, 1);

plot(x, sigmaTopD1, 'b', 'LineWidth', 1.5);
hold on;
plot(x, sigmaTopD2, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Compression Stress (MPa)');
title('Top Fibre Compression Stress');
legend(d1Name, d2Name);
grid on;

% Tension
subplot(2, 1, 2);

plot(x, sigmaBottomD1, 'b', 'LineWidth', 1.5);
hold on;
plot(x, sigmaBottomD2, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Tension Stress (MPa)');
title('Bottom Fibre Tension Stress');
legend(d1Name, d2Name);
grid on;


%% 13. Applied Shear Stresses

% Design 1
[tauCentD1, tauGlueD1] = ...
    shear_stress(Venv, d1);

% Design 2
[tauCentD2, tauGlueD2] = ...
    shear_stress(Venv, d2);

%% 14. Display Maximum Shear Stresses

fprintf(['\n', upper(d1Name), ' SHEAR STRESSES\n']);
fprintf('Maximum matboard shear: %.3f MPa\n', ...
    max(tauCentD1));
fprintf('Maximum glue shear: %.3f MPa\n', ...
    max(tauGlueD1));

fprintf(['\n', upper(d2Name), ' SHEAR STRESSES\n']);
fprintf('Maximum matboard shear: %.3f MPa\n', ...
    max(tauCentD2));
fprintf('Maximum glue shear: %.3f MPa\n', ...
    max(tauGlueD2));

%% 15. Plot Shear Stresses

figure("Name", 'Shear Stresses');

% Matboard shear
subplot(2, 1, 1);

plot(x, tauCentD1, 'b', 'LineWidth', 1.5);
hold on;
plot(x, tauCentD2, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Shear Stress (MPa)');
title('Matboard Shear Stress at Neutral Axis');
legend(d1Name, d2Name);
grid on;

% Glue shear
subplot(2, 1, 2);

plot(x, tauGlueD1, 'b', 'LineWidth', 1.5);
hold on;
plot(x, tauGlueD2, 'r--', 'LineWidth', 1.5);

xlabel('Position (mm)');
ylabel('Glue Shear Stress (MPa)');
title('Glue Tab Shear Stress');
legend(d1Name, d2Name);
grid on;


%% 16. Organize Applied Stresses

% Design 1 stresses
d1Stress.sigmaTop = sigmaTopD1;
d1Stress.sigmaBottom = sigmaBottomD1;
d1Stress.tauCent = tauCentD1;
d1Stress.tauGlue = tauGlueD1;

% Design 2 stresses
d2Stress.sigmaTop = sigmaTopD2;
d2Stress.sigmaBottom = sigmaBottomD2;
d2Stress.tauCent = tauCentD2;
d2Stress.tauGlue = tauGlueD2;

%% 17. Calculate Material Factors of Safety

d1FOS = failure_loads(d1Stress, material);
d2FOS = failure_loads(d2Stress, material);

%% 18. Compare Results

fprintf('\n===== MATERIAL FOS COMPARISON =====\n');

fprintf('\n%-20s %-12s %-12s\n', ...
    'Failure Mode', d1Name, d2Name);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Tension', d1FOS.minTens, d2FOS.minTens);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Compression', d1FOS.minComp, d2FOS.minComp);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Matboard Shear', d1FOS.minShear, d2FOS.minShear);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Glue Shear', d1FOS.minGlue, d2FOS.minGlue);

%% 19. Governing Material Failure Mode

fprintf(['\n', upper(d1Name), '\n']);
fprintf('Minimum FOS: %.3f\n', d1FOS.minFOS);
fprintf('Failure mode: %s\n', d1FOS.failureMode);

fprintf(['\n', upper(d2Name), '\n']);
fprintf('Minimum FOS: %.3f\n', d2FOS.minFOS);
fprintf('Failure mode: %s\n', d2FOS.failureMode);



%% 20. Plot Material Factors of Safety

figure("Name", 'Bending / Shear FOS ');

% Flexural tension
subplot(2, 2, 1);
plot(x, d1FOS.FOS_tens, 'b');
hold on;
plot(x, d2FOS.FOS_tens, 'r--');
yline(1, 'w:', 'Failure Threshold');
ylim([0.5, max([min(d1FOS.FOS_tens), min(d2FOS.FOS_tens)]) * 1.5])
title('Flexural Tension FOS');
legend(d1Name, d2Name);
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Flexural compression
subplot(2, 2, 2);
plot(x, d1FOS.FOS_comp, 'b');
hold on;
plot(x, d2FOS.FOS_comp, 'r--');
yline(1, 'w:');
ylim([0.9, max([min(d1FOS.FOS_comp), min(d2FOS.FOS_comp)]) * 1.1])
xlim([0, 1200])
title('Flexural Compression FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Matboard shear
subplot(2, 2, 3);
plot(x, d1FOS.FOS_shear, 'b');
hold on;
plot(x, d2FOS.FOS_shear, 'r--');
yline(1, 'w:');
title('Matboard Shear FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Glue shear
subplot(2, 2, 4);
plot(x, d1FOS.FOS_glue, 'b');
hold on;
plot(x, d2FOS.FOS_glue, 'r--');
yline(1, 'w:');
title('Glue Shear FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;


%% 21. Flexural Buckling Case 1

% Design 1
d1Buck1 = buckling_case1(sigmaTopD1, d1, material);

% Design 2
d2Buck1 = buckling_case1(sigmaTopD2, d2, material);

%% 22. Compare Buckling Results

fprintf('\n===== BUCKLING CASE 1 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Critical stress: %.3f MPa\n', d1Buck1.sigmaCr);
fprintf('Minimum FOS: %.3f\n', d1Buck1.minFOS);

fprintf('\n%s\n', d2Name);
fprintf('Critical stress: %.3f MPa\n', d2Buck1.sigmaCr);
fprintf('Minimum FOS: %.3f\n', d2Buck1.minFOS);

%% 23. Plot Buckling Case 1 FOS

figure("Name", 'Local Buckling FOS');

subplot(2, 2, 1);

plot(x, d1Buck1.FOS, 'b', 'LineWidth', 1.5);
hold on;
plot(x, d2Buck1.FOS, 'r--', 'LineWidth', 1.5);

yline(1, 'w:', 'Failure Threshold');

xlabel('Position (mm)');
ylabel('FOS');
title('Flexural Buckling Case 1 - Central Top Flange');

legend(d1Name, d2Name);
xlim([0 1200]);

% Focus on the critical FOS values
ylim([0, 3 * max(d1Buck1.minFOS, d2Buck1.minFOS)]);

grid on;


%% 24. Flexural Buckling Case 2

% Design 1
d1Buck2 = buckling_case2(sigmaTopD1, d1, material);

% Design 2
d2Buck2 = buckling_case2(sigmaTopD2, d2, material);

%% 25. Compare Buckling Case 2 Results

fprintf('\n===== BUCKLING CASE 2 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Critical stress: %.3f MPa\n', d1Buck2.sigmaCr);
fprintf('Minimum FOS: %.3f\n', d1Buck2.minFOS);

fprintf('\n%s\n', d2Name);
fprintf('Critical stress: %.3f MPa\n', d2Buck2.sigmaCr);
fprintf('Minimum FOS: %.3f\n', d2Buck2.minFOS);

%% 26. Plot Buckling Case 2 FOS

subplot(2, 2, 2);

plot(x, d1Buck2.FOS, 'b', 'LineWidth', 1.5);
hold on;

plot(x, d2Buck2.FOS, 'r--', 'LineWidth', 1.5);

yline(1, 'w:');

xlabel('Position (mm)');
ylabel('FOS');
title('Flexural Buckling Case 2 - Side Flanges');

xlim([0 1200]);

ylim([0, 3 * max(d1Buck2.minFOS, d2Buck2.minFOS)]);

grid on;



%% 27. Flexural Buckling Case 3

% Design 1
d1Buck3 = buckling_case3(sigmaTopD1, d1, material);

% Design 2
d2Buck3 = buckling_case3(sigmaTopD2, d2, material);

%% 28. Compare Buckling Case 3 Results

fprintf('\n===== BUCKLING CASE 3 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Minimum FOS: %.3f\n', d1Buck3.minFOS);

fprintf('\n%s\n', d2Name);
fprintf('Minimum FOS: %.3f\n', d2Buck3.minFOS);

%% 29. Plot Buckling Case 3 FOS

subplot(2, 2, 3);

plot(x, d1Buck3.FOS, 'b', 'LineWidth', 1.5);
hold on;

plot(x, d2Buck3.FOS, 'r--', 'LineWidth', 1.5);

yline(1, 'w:');

xlabel('Position (mm)');
ylabel('FOS');
title('Flexural Buckling Case 3 - Compressed Web');

xlim([0 1200]);
ylim([0, 3 * max(d1Buck3.minFOS, d2Buck3.minFOS)]);

grid on;



%% 30. Buckling Case 4 - Nonuniform Diaphragm Optimization

% Minimum FOS excluding Case 4
% otherMinD1 = min([d1FOS.minFOS, ...
%     d1Buck1.minFOS, d1Buck2.minFOS, d1Buck3.minFOS]);
% 
% otherMinD2 = min([d2FOS.minFOS, ...
%     d2Buck1.minFOS, d2Buck2.minFOS, d2Buck3.minFOS]);

otherMinD1 = 1;
otherMinD2 = 1;

% Optimization settings
step = 10;         % Candidate diaphragm interval (mm)
minSpacing = 50;   % Minimum diaphragm spacing (mm)

% Optimize diaphragm positions
d1Buck4 = optimize_diaphragms( ...
    d1, material, tauCentD1, otherMinD1, ...
    step, minSpacing);

d2Buck4 = optimize_diaphragms( ...
    d2, material, tauCentD2, otherMinD2, ...
    step, minSpacing);

%% 31. Display Buckling Case 4 Results

fprintf('\n===== BUCKLING CASE 4 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Diaphragms: %d\n', d1Buck4.numDiaphragms);
fprintf('Positions (mm): ');
fprintf('%.0f ', d1Buck4.positions);
fprintf('\nSpacings (mm): ');
fprintf('%.0f ', d1Buck4.spacings);
fprintf('\nMinimum FOS: %.3f\n', d1Buck4.minFOS);
fprintf('Target reached: %s\n', ...
    stringYesNo(d1Buck4.converged));

fprintf('\n%s\n', d2Name);
fprintf('Diaphragms: %d\n', d2Buck4.numDiaphragms);
fprintf('Positions (mm): ');
fprintf('%.0f ', d2Buck4.positions);
fprintf('\nSpacings (mm): ');
fprintf('%.0f ', d2Buck4.spacings);
fprintf('\nMinimum FOS: %.3f\n', d2Buck4.minFOS);
fprintf('Target reached: %s\n', ...
    stringYesNo(d2Buck4.converged));


%% 32. Plot Buckling Case 4 FOS

subplot(2, 2, 4);

plot(x, d1Buck4.FOS, 'b', 'LineWidth', 1.5);
hold on;

plot(x, d2Buck4.FOS, 'r--', 'LineWidth', 1.5);

yline(1, 'w:');

xlabel('Position (mm)');
ylabel('FOS');
title('Buckling Case 4 - Web Shear Buckling');

xlim([0 1200]);

% Focus on critical FOS values
ylim([0, 3 * max(d1Buck4.minFOS, d2Buck4.minFOS)]);

grid on;

%% Plot Optimized Diaphragm Layouts

figure("Name", "Diaphragm Layout Comparison");

subplot(2, 1, 1);
stem(d1Buck4.positions, ...
    ones(size(d1Buck4.positions)), ...
    'filled', 'LineWidth', 1.5);

title([d1Name, ' - Diaphragm Locations']);
xlabel('Position (mm)');
ylabel('Diaphragms');
xlim([0 L]);
ylim([0 1.5]);
yticks([]);
grid on;

subplot(2, 1, 2);
stem(d2Buck4.positions, ...
    ones(size(d2Buck4.positions)), ...
    'filled', 'LineWidth', 1.5);

title([d2Name, ' - Diaphragm Locations']);
xlabel('Position (mm)');
ylabel('Diaphragms');
xlim([0 L]);
ylim([0 1.5]);
yticks([]);
grid on;



%% 33. Results Summary

% Failure modes: material failures and all four buckling cases
failureModes = { ...
    'Flexural Tension';
    'Flexural Compression';
    'Matboard Shear';
    'Glue Shear';
    'Buckling 1 - Central Top Flange';
    'Buckling 2 - Side Flange';
    'Buckling 3 - Compressed Web';
    'Buckling 4 - Web Shear'};

% Design 1: Minimum FOS for each failure mode
fosD1 = [d1FOS.minTens; d1FOS.minComp; ...
    d1FOS.minShear; d1FOS.minGlue; ...
    d1Buck1.minFOS; d1Buck2.minFOS; ...
    d1Buck3.minFOS; d1Buck4.minFOS];

% Design 2: Minimum FOS for each failure mode
fosD2 = [d2FOS.minTens; d2FOS.minComp; ...
    d2FOS.minShear; d2FOS.minGlue; ...
    d2Buck1.minFOS; d2Buck2.minFOS; ...
    d2Buck3.minFOS; d2Buck4.minFOS];

%% Determine Governing Failure Modes

[overallD1, criticalD1] = min(fosD1);
[overallD2, criticalD2] = min(fosD2);

% Maximum force locations
[~, iV] = max(Venv);
[~, iM] = max(Menv);

%% Print Results

fprintf('\n============================================================\n');
fprintf('                   CIV102 BRIDGE ANALYSIS\n');
fprintf('============================================================\n');

fprintf('Train weight: %.1f N | Support span: %.0f mm\n', ...
    sum(P), L);

fprintf('Maximum absolute shear: %.2f N at x = %.0f mm\n', ...
    max(Venv), x(iV));

fprintf('Maximum bending moment: %.2f N mm at x = %.0f mm\n', ...
    max(Menv), x(iM));

%% Failure Mode Comparison Table

fprintf('\n%-37s %14s %14s\n', ...
    'Failure Mode', d1Name, d2Name);

fprintf('%s\n', repmat('-', 1, 67));

for i = 1:numel(failureModes)
    fprintf('%-37s %14.3f %14.3f\n', ...
        failureModes{i}, fosD1(i), fosD2(i));
end

fprintf('%s\n', repmat('-', 1, 67));

fprintf('%-37s %14.3f %14.3f\n', ...
    'OVERALL MINIMUM FOS', overallD1, overallD2);

%% Governing Failure Modes

fprintf('\nGoverning failure mode:\n');

fprintf('  %s: %s\n', ...
    d1Name, failureModes{criticalD1});

fprintf('  %s: %s\n', ...
    d2Name, failureModes{criticalD2});


%% Diaphragm Optimization Summary

fprintf('\nDIAPHRAGM OPTIMIZATION SUMMARY\n');

fprintf('%-25s %14s %14s\n', ...
    'Result', d1Name, d2Name);

fprintf('%-25s %14d %14d\n', ...
    'Number of diaphragms', ...
    d1Buck4.numDiaphragms, ...
    d2Buck4.numDiaphragms);

fprintf('%-25s %11.1f mm %11.1f mm\n', ...
    'Average spacing', ...
    d1Buck4.spacing, d2Buck4.spacing);

fprintf('%-25s %14.3f %14.3f\n', ...
    'Case 4 minimum FOS', ...
    d1Buck4.minFOS, d2Buck4.minFOS);

fprintf('%-25s %14s %14s\n', ...
    'Target reached', ...
    stringYesNo(d1Buck4.converged), ...
    stringYesNo(d2Buck4.converged));

if ~d1Buck4.converged || ~d2Buck4.converged
    fprintf('\nWARNING: At least one design did not reach its target.\n');
end

%% Helper Function

function result = stringYesNo(flag)
    if flag
        result = 'Yes';
    else
        result = 'No';
    end
end







% Allow access to analysis functions
addpath(fullfile(projectFolder, 'analysis'));

% Allow access to optimization functions
addpath(fullfile(projectFolder, 'optimization'));

%% Web Reinforcement Screening
% This proposes patch locations. It does NOT update FOS or geometry.

% Configure material allocation and candidate patch length.
webOptions.targetFOS = 2.0;
webOptions.patchLength = 100;    % mm, adjustable
webOptions.step = 10;           % mm
webOptions.areaBudget = 50000;  % mm^2 of additional sheet; provisional
webOptions.maxPatches = 8;

% Web-related FOS vectors that already exist in main.m
webFOS_D1.shear = d1FOS.FOS_shear;
webFOS_D1.flexBuck = d1Buck3.FOS;
webFOS_D1.shearBuck = d1Buck4.FOS;

webFOS_D2.shear = d2FOS.FOS_shear;
webFOS_D2.flexBuck = d2Buck3.FOS;
webFOS_D2.shearBuck = d2Buck4.FOS;

reinforceD1 = optimize_web_reinforcement(d1, webFOS_D1, material, webOptions);
reinforceD2 = optimize_web_reinforcement(d2, webFOS_D2, material, webOptions);

fprintf('\n===== WEB REINFORCEMENT CANDIDATES =====\n');
fprintf('\n%s\n', d1Name);
disp(reinforceD1.patches);
fprintf('Additional sheet area: %.0f mm^2\n', reinforceD1.addedArea);
fprintf('Estimated original section sheet area: %.0f mm^2\n', ...
    reinforceD1.estimatedBaseArea);

fprintf('\n%s\n', d2Name);
disp(reinforceD2.patches);
fprintf('Additional sheet area: %.0f mm^2\n', reinforceD2.addedArea);
fprintf('Estimated original section sheet area: %.0f mm^2\n', ...
    reinforceD2.estimatedBaseArea);

% Show candidate patches over the original web-related risk score.
figure('Name', 'Reinforcement candidate regions');
subplot(2,1,1);
plot(d1.x, reinforceD1.risk, 'LineWidth', 1.5); hold on;
for k = 1:height(reinforceD1.patches)
    p = reinforceD1.patches;
    xline(p.Start_mm(k), '--');
    xline(p.End_mm(k), '--');
end
title([d1Name, ' - Web Risk and Patch Boundaries']);
ylabel('Web risk score'); grid on;

subplot(2,1,2);
plot(d2.x, reinforceD2.risk, 'LineWidth', 1.5); hold on;
for k = 1:height(reinforceD2.patches)
    p = reinforceD2.patches;
    xline(p.Start_mm(k), '--');
    xline(p.End_mm(k), '--');
end
title([d2Name, ' - Web Risk and Patch Boundaries']);
xlabel('Position (mm)'); ylabel('Web risk score'); grid on;

% NEXT: Model proposed patches in Onshape, export updated sectional
% A, ybar, I, Qcent, Qglue, and webThickness, then rerun all FOS checks.
