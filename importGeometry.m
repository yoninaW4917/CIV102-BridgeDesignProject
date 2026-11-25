
function geometry = importGeometry(dataFile, propertiesFile)
%IMPORTGEOMETRY Import bridge geometry and design parameters.
%
% Inputs:
%   dataFile       - Cross-sectional data spreadsheet
%   propertiesFile - Design properties spreadsheet
%
% Output:
%   geometry - Structure containing bridge information

%% 1. Import cross-sectional data

raw = readcell(dataFile);

% Extract numeric values at the start of each cell
toNumbers = @(column) cellfun(@(value) ...
    sscanf(char(string(value)), '%f', 1), column);

% Columns B through H
geometry.x = toNumbers(raw(2:end, 2));
geometry.A = toNumbers(raw(2:end, 3));
geometry.I = toNumbers(raw(2:end, 4));
geometry.ybar = toNumbers(raw(2:end, 5));
geometry.H = toNumbers(raw(2:end, 6));
geometry.Qglue = toNumbers(raw(2:end, 7));
geometry.Qcent = toNumbers(raw(2:end, 8));

%% 2. Import design properties

props = readcell(propertiesFile);

% Read a property using its label in column A
getProperty = @(name) props{find(strcmpi( ...
    string(props(:, 1)), name), 1), 2};

% Material and geometry properties
geometry.properties.t = ...
    getProperty("Matboard Thickness");

geometry.properties.bottomFlange = ...
    strcmpi(string(getProperty("Bottom Flange?")), "Yes");

geometry.properties.deckWidth = ...
    getProperty("Deck Width");

geometry.properties.deckHeight = ...
    getProperty("Deck Height");

geometry.properties.glueTabThickness = ...
    getProperty("Glue Tab Thickness");

geometry.properties.glueTabWidth = ...
    getProperty("Glue Tab Width");

geometry.properties.webWidth = ...
    getProperty("Web Width");

geometry.properties.webStartDepth = ...
    getProperty("Web Starting Depth");

geometry.properties.webDroops = ...
    strcmpi(string(getProperty("Web Droops?")), "Yes");

geometry.properties.bucklingWidth1 = ...
    getProperty("Buckling Case 1 Width");

geometry.properties.bucklingWidth2 = ...
    getProperty("Buckling Case 2 Width");

geometry.properties.bucklingWidth3 = ...
    getProperty("Buckling Case 3 Width");


% Arc properties only apply to curved designs
if geometry.properties.webDroops

    geometry.properties.arcStartLength = ...
        getProperty("Arc Starting Length");

    geometry.properties.arcDroopDepth = ...
        getProperty("Arc Droop Depth");

else

    geometry.properties.arcStartLength = NaN;
    geometry.properties.arcDroopDepth = NaN;

end


%% 3. Validate data

assert(all(isfinite([geometry.x, geometry.A, ...
    geometry.I, geometry.ybar, geometry.H, ...
    geometry.Qglue, geometry.Qcent]), 'all'), ...
    'Invalid cross-sectional data.');

assert(all(diff(geometry.x) > 0), ...
    'Bridge positions must be in ascending order.');

end
