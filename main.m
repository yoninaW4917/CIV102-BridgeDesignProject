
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

d1Name = 'Bridge V10.5';

d1 = importGeometry( ...
    fullfile(projectFolder, 'data', d1Name, ...
    [d1Name, '.xlsx']), ...
    fullfile(projectFolder, 'data', d1Name, ...
    [d1Name, ' Properties.xlsx']));


material = material_properties();


%% 3. Bridge and Train Parameters

L = 1200;                   % Support span (mm)
x = d1.x;               % Positions along bridge (mm)

% Load Case 2: Base case (452 N)
P = [91, 91, 67.5, 67.5, 67.5, 67.5];

% Load Case 2: Further Passes
%{
P_total = 1330;
P_lighter = P_total/3.629;
P = [P_lighter/2 * 1.1, P_lighter/2 * 1.1, P_lighter/2, P_lighter/2, P_lighter/2 * 1.529, P_lighter/2 * 1.529];
%}

%{
% Load Case 1:
P_total = 400;
P = [P_total/6, P_total/6, P_total/6, P_total/6, P_total/6, P_total/6];
%}

% Axle positions relative to first axle (mm)
axleOffsets = [0, 176, 340, 516, 680, 856];

% Centre train on bridge
trainStart = (L - axleOffsets(end)) / 2;
axleX = trainStart + axleOffsets;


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


%% 11. Display Maximum Bending Stresses

fprintf(['\n', upper(d1Name), ' AXIAL BENDING STRESSES\n']);
fprintf('Maximum compression: %.3f MPa\n', ...
    max(sigmaTopD1));
fprintf('Maximum tension: %.3f MPa\n', ...
    max(sigmaBottomD1));


%% 12. Plot Bending Stresses

figure("Name", 'Bending Stresses');

% Compression
subplot(2, 1, 1);

plot(x, sigmaTopD1, 'b', 'LineWidth', 1.5);
hold on;

xlabel('Position (mm)');
ylabel('Compression Stress (MPa)');
title('Top Fibre Compression Stress');
legend(d1Name); 
grid on;

% Tension
subplot(2, 1, 2);

plot(x, sigmaBottomD1, 'b', 'LineWidth', 1.5);
hold on;

xlabel('Position (mm)');
ylabel('Tension Stress (MPa)');
title('Bottom Fibre Tension Stress');
legend(d1Name); 
grid on;


%% 13. Applied Shear Stresses

% Design 1
[tauCentD1, tauGlueD1] = ...
    shear_stress(Venv, d1);


%% 14. Display Maximum Shear Stresses

fprintf(['\n', upper(d1Name), ' SHEAR STRESSES\n']);
fprintf('Maximum matboard shear: %.3f MPa\n', ...
    max(tauCentD1));
fprintf('Maximum glue shear: %.3f MPa\n', ...
    max(tauGlueD1));

%% 15. Plot Shear Stresses

figure("Name", 'Shear Stresses');

% Matboard shear
subplot(2, 1, 1);

plot(x, tauCentD1, 'b', 'LineWidth', 1.5);
hold on;

xlabel('Position (mm)');
ylabel('Shear Stress (MPa)');
title('Matboard Shear Stress at Neutral Axis');
legend(d1Name); 
grid on;

% Glue shear
subplot(2, 1, 2);

plot(x, tauGlueD1, 'b', 'LineWidth', 1.5);
hold on;

xlabel('Position (mm)');
ylabel('Glue Shear Stress (MPa)');
title('Glue Tab Shear Stress');
legend(d1Name); 
grid on;


%% 16. Organize Applied Stresses

% Design 1 stresses
d1Stress.sigmaTop = sigmaTopD1;
d1Stress.sigmaBottom = sigmaBottomD1;
d1Stress.tauCent = tauCentD1;
d1Stress.tauGlue = tauGlueD1;


%% 17. Calculate Material Factors of Safety

d1FOS = failure_loads(d1Stress, material);

%% 18. Compare Results

fprintf('\n===== MATERIAL FOS COMPARISON =====\n');

fprintf('\n%-20s %-12s %-12s\n', ...
    'Failure Mode', d1Name);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Tension', d1FOS.minTens);

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Compression', d1FOS.minComp); 

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Matboard Shear', d1FOS.minShear); 

fprintf('%-20s %-12.3f %-12.3f\n', ...
    'Glue Shear', d1FOS.minGlue); 

%% 19. Governing Material Failure Mode

fprintf(['\n', upper(d1Name), '\n']);
fprintf('Minimum FOS: %.3f\n', d1FOS.minFOS);
fprintf('Failure mode: %s\n', d1FOS.failureMode);


%% 20. Plot Material Factors of Safety

figure("Name", 'Bending / Shear FOS ');

% Flexural tension
subplot(2, 2, 1);
plot(x, d1FOS.FOS_tens, 'b');
hold on;
yline(1, 'w:', 'Failure Threshold');
ylim([0, max([min(d1FOS.FOS_tens)]) * 3]) 
title('Flexural Tension FOS');
legend(d1Name); 
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Flexural compression
subplot(2, 2, 2);
plot(x, d1FOS.FOS_comp, 'b');
hold on;
yline(1, 'w:');
ylim([0, max([min(d1FOS.FOS_comp)]) * 3]) 
title('Flexural Compression FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Matboard shear
subplot(2, 2, 3);
plot(x, d1FOS.FOS_shear, 'b');
hold on;
yline(1, 'w:');
title('Matboard Shear FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;

% Glue shear
subplot(2, 2, 4);
plot(x, d1FOS.FOS_glue, 'b');
hold on;
yline(1, 'w:');
title('Glue Shear FOS');
xlabel('Position (mm)');
ylabel('FOS');
grid on;


%% 21. Flexural Buckling Case 1

% Design 1
d1Buck1 = buckling_case1(sigmaTopD1, d1, material);


%% 22. Compare Buckling Results

fprintf('\n===== BUCKLING CASE 1 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Critical stress: %.3f MPa\n', d1Buck1.sigmaCr);
fprintf('Minimum FOS: %.3f\n', d1Buck1.minFOS);


%% 23. Plot Buckling Case 1 FOS

figure("Name", 'Local Buckling FOS');

subplot(2, 2, 1);

plot(x, d1Buck1.FOS, 'b', 'LineWidth', 1.5);
hold on;

yline(1, 'w:', 'Failure Threshold');

xlabel('Position (mm)');
ylabel('FOS');
title('Flexural Buckling Case 1 - Central Top Flange');

legend(d1Name);
xlim([0 1200]);

% Focus on the critical FOS values
ylim([0, 3 * max(d1Buck1.minFOS)]); 

grid on;


%% 24. Flexural Buckling Case 2

% Design 1
d1Buck2 = buckling_case2(sigmaTopD1, d1, material);


%% 25. Compare Buckling Case 2 Results

fprintf('\n===== BUCKLING CASE 2 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Critical stress: %.3f MPa\n', d1Buck2.sigmaCr);
fprintf('Minimum FOS: %.3f\n', d1Buck2.minFOS);

%% 26. Plot Buckling Case 2 FOS

subplot(2, 2, 2);

plot(x, d1Buck2.FOS, 'b', 'LineWidth', 1.5);
hold on;

yline(1, 'w:');

xlabel('Position (mm)');
ylabel('FOS');
title('Flexural Buckling Case 2 - Side Flanges');

xlim([0 1200]);

ylim([0, 3 * max(d1Buck2.minFOS)]); 

grid on;



%% 27. Flexural Buckling Case 3

% Design 1
d1Buck3 = buckling_case3(Menv, d1, material);


%% 28. Compare Buckling Case 3 Results

fprintf('\n===== BUCKLING CASE 3 =====\n');

fprintf('\n%s\n', d1Name);
fprintf('Minimum FOS: %.3f\n', d1Buck3.minFOS);


%% 29. Plot Buckling Case 3 FOS

subplot(2, 2, 3);

plot(x, d1Buck3.FOS, 'b', 'LineWidth', 1.5);
hold on;

yline(1, 'w:');

xlabel('Position (mm)');
ylabel('FOS');
title('Flexural Buckling Case 3 - Compressed Web');

xlim([0 1200]);
ylim([0, 3 * max(d1Buck3.minFOS)]); 

grid on;



%% 30. Buckling Case 4 - Nonuniform Diaphragm Optimization

% Minimum FOS excluding Case 4
otherMinD1 = min([d1FOS.minFOS, ...
    d1Buck1.minFOS, d1Buck2.minFOS, d1Buck3.minFOS]);


% Optimization settings
step = 10;         % Candidate diaphragm interval (mm)
minSpacing = 50;   % Minimum diaphragm spacing (mm)

% Optimize diaphragm positions
d1Buck4 = optimize_diaphragms( ...
    d1, material, tauCentD1, otherMinD1, ...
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


%% 32. Plot Buckling Case 4 FOS

subplot(2, 2, 4);

plot(x, d1Buck4.FOS, 'b', 'LineWidth', 1.5);
hold on;

yline(1, 'w:');

xlabel('Position (mm)');
ylabel('FOS');
title('Buckling Case 4 - Web Shear Buckling');

xlim([0 1200]);

% Focus on critical FOS values
ylim([0, 3 * max(d1Buck4.minFOS)]); 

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


%% Determine Governing Failure Modes

[overallD1, criticalD1] = min(fosD1);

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
    'Failure Mode', d1Name); 

fprintf('%s\n', repmat('-', 1, 67));

for i = 1:numel(failureModes)
    fprintf('%-37s %14.3f %14.3f\n', ...
        failureModes{i}, fosD1(i)); 
end

fprintf('%s\n', repmat('-', 1, 67));

fprintf('%-37s %14.3f %14.3f\n', ...
    'OVERALL MINIMUM FOS', overallD1); 

%% Governing Failure Modes

fprintf('\nGoverning failure mode:\n');

fprintf('  %s: %s\n', ...
    d1Name, failureModes{criticalD1});


%% Diaphragm Optimization Summary

fprintf('\nDIAPHRAGM OPTIMIZATION SUMMARY\n');

fprintf('%-25s %14s %14s\n', ...
    'Result', d1Name); 

fprintf('%-25s %14d %14d\n', ...
    'Number of diaphragms', ...
    d1Buck4.numDiaphragms); 

fprintf('%-25s %11.1f mm %11.1f mm\n', ...
    'Average spacing', ...
    d1Buck4.spacing); 

fprintf('%-25s %14.3f %14.3f\n', ...
    'Case 4 minimum FOS', ...
    d1Buck4.minFOS); 

fprintf('%-25s %14s %14s\n', ...
    'Target reached', ...
    stringYesNo(d1Buck4.converged));

if ~d1Buck4.converged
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
