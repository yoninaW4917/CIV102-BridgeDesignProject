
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
