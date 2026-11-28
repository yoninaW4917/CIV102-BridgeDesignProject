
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
% Web thickness at every position (mm)
geometry.webThickness = toNumbers(raw(2:end, 9));
% Deck thickness at every position (mm)
geometry.deckThickness = toNumbers(raw(2:end, 10));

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

% Support both old and new property names
labels = strtrim(string(props(:, 1)));

if any(strcmpi(labels, "Web Starting Width"))
    geometry.properties.webWidth = ...
        getProperty("Web Starting Width");
else
    geometry.properties.webWidth = ...
        getProperty("Web Width");
end

geometry.properties.webStartDepth = ...
    getProperty("Web Starting Depth");

geometry.properties.webDroops = ...
    strcmpi(string(getProperty("Web Droops?")), "Yes");

geometry.properties.bridgeLength = ...
    getProperty("Bridge Length");

geometry.properties.webChangesThickness = ...
    strcmpi(string(getProperty("Web Changes Thickness?")), "Yes");

geometry.properties.webToWebDistance = ...
    getProperty("Web to Web Distance");

geometry.properties.webToEdgeDistance = ...
    getProperty("Web to Edge Distance");

geometry.properties.bucklingWidth1 = ...
    geometry.properties.webToWebDistance;

geometry.properties.bucklingWidth2 = ...
    geometry.properties.webToEdgeDistance;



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
