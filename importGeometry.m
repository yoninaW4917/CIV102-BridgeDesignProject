
function geometry = importGeometry(filename)
% Load properties from Onshape Excel.
%
% MATLAB index = x+1
%
% Input:
%   filename - Path to Excel file
%
% Output:
%   geometry - Structure containing:
%       x    - Position along bridge (mm)
%       A    - Cross-sectional area (mm^2)
%       I    - Second moment of area (mm^4)
%       ybar - Centroidal axis coordinate (mm)

raw = readcell(filename); 

% Columns B through E important
% Remove unit strings

% column = raw(2:end, 2); % row 2 to last row, column 2
% textData = string(column);
% cleanData = regexprep(textData, '[^0-9.-]', '');
% x = str2double(cleanData);

x = str2double(regexprep( ...
    string(raw(2:end, 2)), '[^0-9.-]', ''));

A = str2double(regexprep( ...
    string(raw(2:end, 3)), '[^0-9.-]', ''));

I = str2double(regexprep( ...
    string(raw(2:end, 4)), '[^0-9.-]', ''));

ybar = str2double(regexprep( ...
    string(raw(2:end, 5)), '[^0-9.-]', ''));

% Store all the data in one structure
geometry.x = x;
geometry.A = A;
geometry.I = I;
geometry.ybar = ybar;

% Check that the imported values are valid
assert(all(isfinite([x, A, I, ybar]), 'all'), ...
    'Excel file contains missing or invalid data.');

assert(all(diff(x) > 0), ...
    'Bridge positions must be in ascending order.');
end
