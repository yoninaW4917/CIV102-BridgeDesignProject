
clear;
clc;
close all;

%% Import Onshape Data

% Read Excel
curvedData = readcell('data/Sample Curved.xlsx');
flatData = readcell('data/Sample Flat.xlsx');

% ones with unit into numeric arrays
toNumbers = @(col) str2double(regexprep( ...
    string(col), '[^0-9.-]', ''));

%% Curved 

curved.x = toNumbers(curvedData(2:end, 2));
curved.A = toNumbers(curvedData(2:end, 3));
curved.I = toNumbers(curvedData(2:end, 4));
curved.ybar = toNumbers(curvedData(2:end, 5));

%% Flat 

flat.x = toNumbers(flatData(2:end, 2));
flat.A = toNumbers(flatData(2:end, 3));
flat.I = toNumbers(flatData(2:end, 4));
flat.ybar = toNumbers(flatData(2:end, 5));
