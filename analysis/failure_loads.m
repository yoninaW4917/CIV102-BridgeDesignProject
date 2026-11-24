
function results = failure_loads(stress, material)
%FAILURE_LOADS Calculate material failure factors of safety.
%
% Inputs:
%   stress   - Structure containing applied stresses (MPa)
%   material - Material properties from CIV102 Table 2
%
% Output:
%   results  - Structure containing FOS and critical results

    %% 1. Calculate factors of safety
    
    results.FOS_tens = material.sigmaT ./ stress.sigmaBottom;
    results.FOS_comp = material.sigmaC ./ stress.sigmaTop;
    
    results.FOS_shear = material.tauM ./ stress.tauCent;
    results.FOS_glue = material.tauG ./ stress.tauGlue;
    
    %% 2. Find minimum FOS for each failure mode
    
    results.minTens = min(results.FOS_tens);
    results.minComp = min(results.FOS_comp);
    
    results.minShear = min(results.FOS_shear);
    results.minGlue = min(results.FOS_glue);
    
    %% 3. Determine governing material failure mode
    
    FOSvalues = [results.minTens, results.minComp, ...
        results.minShear, results.minGlue];
    
    modeNames = {'Tension', 'Compression', ...
        'Matboard Shear', 'Glue Shear'};
    
    [results.minFOS, index] = min(FOSvalues);
    
    results.failureMode = modeNames{index};

end
