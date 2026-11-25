# CIV102 Matboard Bridge Design Project

**University of Toronto · Engineering Science · Fall 2026**

MATLAB-based structural analysis and design comparison for the CIV102 Matboard Bridge Design Project. The repository evaluates simply supported, variable- or constant-depth matboard box-girder designs under a moving six-axle train, using cross-sectional properties derived from Onshape.

The workflow calculates applied shear forces and bending moments, evaluates material and plate-buckling failure modes, and compares the factors of safety (FOS) of two bridge designs. A preliminary diaphragm-selection routine increases the number of equally spaced diaphragms until web shear buckling is no longer the governing calculated failure mode.

## 1. Project references

- **CAD and source geometry:** [Onshape bridge model](https://cad.onshape.com/documents/0daf76a9f9043b692edf8544/w/13c4e636f1c9e91269df3ff3/e/1ddf1551e127f2d169518f93)
- **Course reference:** *CIV102 Matboard Bridge Design Project*, Fall 2026, Revision 2 (November 10, 2026), particularly Sections 1.6–1.7, 2.4, and 3.1–3.3.

The Excel geometry files provide sectional properties obtained from the team's Onshape work. All quantities used in the MATLAB analysis should be checked against the final physical bridge geometry.

## 2. Repository organization

```text
CIV102-BridgeDesignProject/
├── main.m                         # Analysis entry point and comparison plots
├── importGeometry.m               # Read design-specific Excel data
├── analysis/
│   ├── material_properties.m      # Shared matboard and adhesive properties
│   ├── calculate_reactions.m      # Simply supported reaction forces
│   ├── shear_moment.m             # SFD and BMD for one train position
│   ├── moving_train.m             # Moving-load shear and moment envelopes
│   ├── bending_stress.m           # Top and bottom longitudinal stresses
│   ├── shear_stress.m             # Web and glue shear stresses
│   ├── failure_loads.m            # Four material-strength FOS checks
│   ├── buckling_case1.m           # Central top-flange buckling
│   ├── buckling_case2.m           # Top-flange outstand buckling
│   ├── buckling_case3.m           # Compressed web buckling
│   ├── buckling_case4.m           # Web shear buckling for a diaphragm count
│   └── optimize_diaphragms.m      # Iterative equal-spacing diaphragm selection
├── data/
│   ├── Bridge V1/
│   │   ├── Bridge V1.xlsx
│   │   └── Bridge V1 Properties.xlsx
│   └── Sample Flat/
│       ├── Sample Flat.xlsx
│       └── Sample Flat Properties.xlsx
└── README.md
```

Each design has its **own folder** containing exactly two input workbooks: a position-dependent geometry dataset and a design-properties workbook. Other design folders may be added using the same convention.

## 3. Requirements and setup

1. Open the repository in **MATLAB**. The implementation uses standard functions such as `readcell`, `interp1`, and plotting utilities; no additional toolbox is intended for the described workflow.
2. Keep `main.m` and `importGeometry.m` at the repository root. Keep the calculation functions in `analysis/` and the design workbooks in `data/<Design Name>/`.
3. Confirm that the filenames and folder names match the design names exactly, including spaces and capitalization.
4. Run **`main.m`** using MATLAB's **Run** command or enter `run('main.m')` from the repository folder.

`main.m` determines its own location, changes MATLAB's current folder to the repository root, and adds `analysis/` to the MATLAB path. It then imports the two selected designs and performs the calculations.

### Select the two designs to compare

In Section 2 of `main.m`, edit:

```matlab
d1Name = 'Bridge V1';
d2Name = 'Sample Flat';
```

The import statements use each design name to locate:

```text
data/<Design Name>/<Design Name>.xlsx
data/<Design Name>/<Design Name> Properties.xlsx
```

For example, to compare a new version against the current bridge, create `data/Bridge V2/` with the corresponding files, then set `d2Name = 'Bridge V2';`.

The current `main.m` compares **two designs per run**. Although its analysis functions are reusable for future designs, comparisons of more than two designs simultaneously would require extending the controller in `main.m`.

### Choose the train loading

The uploaded `main.m` currently uses **Load Case 2, a later-pass loading approximation, with `P_total = 900` N**:

```matlab
P_total = 900;
P_lighter = P_total / 3.629;
P = [P_lighter/2 * 1.1, P_lighter/2 * 1.1, ...
     P_lighter/2, P_lighter/2, ...
     P_lighter/2 * 1.529, P_lighter/2 * 1.529];
```

The six axle offsets in the current model are:

```matlab
axleOffsets = [0, 176, 340, 516, 680, 856]; % mm
```

The code also retains a commented **452 N base-case** loading vector:

```matlab
% P = [91, 91, 67.5, 67.5, 67.5, 67.5];
```

To analyze that base case, replace or comment out the later-pass loading definition and activate the 452 N vector. Check the chosen load distribution against the applicable CIV102 test stage; the precise later-pass loading protocol is not fully specified in the project handout.

## 4. Input data and conventions

### Sectional data workbook

The geometry workbook contains a row for each sampled position along the analytical **1,200 mm support span**, ordinarily at **1 mm increments**:

| Column | Property | MATLAB field | Unit |
|---|---|---|---|
| B | Position | `geometry.x` | mm |
| C | Cross-sectional area | `geometry.A` | mm² |
| D | Second moment of area | `geometry.I` | mm⁴ |
| E | Centroidal-axis coordinate | `geometry.ybar` | mm |
| F | Total section height | `geometry.H` | mm |
| G | First moment of area at glue connection | `geometry.Qglue` | mm³ |
| H | First moment of area at neutral axis | `geometry.Qcent` | mm³ |

The import function ignores the header row and reads the designated columns. Verify that exported values use the same units and reference coordinates across all designs.

### Design-properties workbook

The companion Properties workbook stores parameters that do not require a separate value for every bridge position. These include matboard and deck dimensions, web and glue-tab dimensions, whether the web droops, arc parameters where applicable, and the unsupported widths for top-flange buckling Cases 1 and 2.

Common fields are accessible through `geometry.properties`, for example:

```matlab
d1.properties.deckWidth
d1.properties.deckHeight
d1.properties.webWidth
d1.properties.glueTabWidth
d1.properties.bucklingWidth1
d1.properties.bucklingWidth2
```

For the compressed web in **Buckling Case 3**, the modeled width is calculated from the position-dependent geometry rather than stored separately:

```matlab
b3 = geometry.H - geometry.properties.deckHeight - geometry.ybar;
```

This expression assumes `ybar` is measured **upward from the bottom** and that the resulting distance correctly describes the unsupported compressed portion of the web. It must be checked against the cross-section.

### Shared material properties

`material_properties.m` defines values from **CIV102 Section 1.7, Table 2**:

| Property | Field | Value |
|---|---|---:|
| Matboard thickness | `material.t` | 1.27 mm |
| Tensile strength | `material.sigmaT` | 30 MPa |
| Compressive strength | `material.sigmaC` | 6 MPa |
| Matboard shear strength | `material.tauM` | 4 MPa |
| Young's modulus | `material.E` | 4,000 MPa |
| Poisson's ratio | `material.nu` | 0.2 |
| Contact cement shear strength | `material.tauG` | Up to 2 MPa |

The stated glue strength requires correct application and at least **72 hours of curing**. Geometric thicknesses used in buckling checks must also reflect the effective physical plate construction, which may differ from the nominal single-sheet matboard thickness.

## 5. Calculation workflow

### A. Applied loading: common to both designs

The train is modeled as six concentrated axle loads on a **simply supported beam**, neglecting bridge self-weight in the basic analysis.

1. `calculate_reactions.m` obtains the reactions using force and moment equilibrium.
2. `shear_moment.m` computes the **shear force diagram (SFD)** and **bending moment diagram (BMD)** for a fixed train location.
3. `moving_train.m` moves the train across the bridge in 1 mm increments, considers both locomotive orientations, excludes axles outside the span, and retains the maximum absolute shear and maximum positive bending moment at each section.

The resulting envelopes are:

\[
V_{\mathrm{env}}(x)=\max_{\mathrm{train\ positions}}|V(x)|,
\qquad
M_{\mathrm{env}}(x)=\max_{\mathrm{train\ positions}}M(x).
\]

**The SFE and BME are shared by the two designs** because the model uses the same support span and train loading. An envelope is not an SFD or BMD from one train position: its values may come from different positions of the moving train.

### B. Applied stresses: calculated separately for each design

Each design uses its own imported sectional properties.

**Bending:**

\[
\sigma_{\mathrm{top}}(x)=\frac{M_{\mathrm{env}}(x)[H(x)-\bar y(x)]}{I(x)},
\qquad
\sigma_{\mathrm{bottom}}(x)=\frac{M_{\mathrm{env}}(x)\bar y(x)}{I(x)}.
\]

These expressions assume `ybar` is measured from the bottom; under positive sagging, the top is compressed and the bottom is in tension.

**Matboard and glue shear:**

\[
\tau_{\mathrm{cent}}(x)=\frac{V_{\mathrm{env}}(x)Q_{\mathrm{cent}}(x)}{I(x)b_{\mathrm{cent}}},
\qquad
\tau_{\mathrm{glue}}(x)=\frac{V_{\mathrm{env}}(x)Q_{\mathrm{glue}}(x)}{I(x)b_{\mathrm{glue}}}.
\]

The effective widths depend on the actual web and glue-joint load paths. The initial glue model assumes two effective glue lines; validate this assumption for new designs.

### C. Material factors of safety

`failure_loads.m` compares the applied stress magnitudes against the specified material strengths:

| Mode | Formula |
|---|---|
| Flexural tension | `material.sigmaT / sigmaBottom` |
| Flexural compression | `material.sigmaC / sigmaTop` |
| Matboard shear | `material.tauM / tauCent` |
| Glue shear | `material.tauG / tauGlue` |

All divisions are performed **element by element** along the span. The function returns FOS vectors, the minimum FOS for each mode, and the governing *material-strength* failure mode. Near-zero demand locations can have infinite FOS and should not be used to set automatic plot scales.

### D. Thin-plate buckling factors of safety

The four additional failure checks are:

| Case | Region | Main geometric quantity |
|---|---|---|
| 1 | Central top flange | Unsupported central-flange width |
| 2 | Top-flange outstands | Unsupported side-flange width |
| 3 | Compressed portion of web | Varying compressed web height |
| 4 | Web shear buckling | Web height and diaphragm spacing |

Cases 1–3 compare critical **compressive** plate-buckling stress against top-fibre compression demand. Case 4 compares critical **shear** buckling stress against web shear demand.

The current implementation uses classical elastic plate-buckling approximations:

\[
\sigma_{\mathrm{cr}}=\frac{k\pi^2E}{12(1-\nu^2)}\left(\frac{t}{b}\right)^2,
\qquad
\tau_{\mathrm{cr}}=\frac{k_v\pi^2E}{12(1-\nu^2)}\left(\frac{t}{h}\right)^2.
\]

The assumed coefficients and supported/free-edge conditions must be checked against the actual cross-section and course material. In particular, the Case 3 web is under a bending-stress gradient rather than uniform compression. These checks are simplified design estimates, not a complete plate or connection analysis.

### E. Diaphragm selection for Case 4

The current selection algorithm assumes **at least two diaphragms**, one at each end of the analytical span, with all diaphragms equally spaced:

\[
a=\frac{1200}{n-1},\qquad n\geq2.
\]

`optimize_diaphragms.m`:

1. Starts with `numDiaphragms = 2` (spacing = 1,200 mm).
2. Calls `buckling_case4.m` to calculate the minimum web shear-buckling FOS.
3. Compares Case 4 against the **smallest FOS from all other included failure checks**.
4. Increments the diaphragm count if shear buckling still governs.
5. Stops when Case 4 no longer governs, or when the configured search limit is reached.

The returned `converged` flag indicates whether this criterion was met. When `converged` is false, the returned count is **not** a validated optimal arrangement.

This is an **equal-spacing screening method**, not a complete diaphragm optimization. It does not yet verify diaphragm attachment strength, material budget, buckling restraint effectiveness, or construction feasibility. In particular, it should not be used to claim that actual diaphragms will provide the idealized restraint without validation.

## 6. MATLAB function reference

| Function | Purpose | Principal inputs → outputs |
|---|---|---|
| `importGeometry.m` | Loads one design's position-dependent geometry and scalar design parameters from the two workbooks. | Data file, properties file → `geometry` |
| `material_properties.m` | Defines the common material properties from the CIV102 handout. | None → `material` |
| `calculate_reactions.m` | Calculates left and right reactions from static equilibrium. | Axle loads, axle positions, span → `RA`, `RB` |
| `shear_moment.m` | Calculates SFD and BMD for one axle configuration. | Section positions, loads, axle positions, `RA` → `V`, `M` |
| `moving_train.m` | Scans moving train positions and locomotive orientations to generate the load envelopes. | Section positions, axle loads, offsets, span → `Venv`, `Menv` |
| `bending_stress.m` | Calculates top compression and bottom tension stress magnitudes using each design's geometry. | `Menv`, geometry → `sigmaTop`, `sigmaBottom` |
| `shear_stress.m` | Calculates matboard shear at the neutral axis and average glue-tab shear. | `Venv`, geometry → `tauCent`, `tauGlue` |
| `failure_loads.m` | Computes four material-strength FOS vectors, their minima, and the governing material failure mode. | Stress structure, material → results structure |
| `buckling_case1.m` | Estimates elastic buckling of the internal top-flange plate. | Top stress, geometry, material → capacity/FOS |
| `buckling_case2.m` | Estimates elastic buckling of top-flange outstands. | Top stress, geometry, material → capacity/FOS |
| `buckling_case3.m` | Estimates flexural buckling in the compressed web portion with variable depth. | Top stress, geometry, material → capacity/FOS |
| `buckling_case4.m` | Estimates web shear buckling for a specified total diaphragm count. | Geometry, material, web stress, count → capacity/FOS |
| `optimize_diaphragms.m` | Increases equally spaced diaphragm count until Case 4 ceases to govern or the search limit is reached. | Geometry, material, web stress, other minimum FOS → selected configuration |
| `main.m` | Orchestrates imports, loading, per-design analysis, results printing, and plots. | Selected designs and loading parameters → MATLAB workspace/figures |

## 7. Understanding the comparison results

The comparison is performed in two stages:

**Shared loading:** The moving train produces the same `Venv` and `Menv` for both designs under the simplified beam model.

**Design-dependent resistance:** Each design's imported `I`, `ybar`, `H`, `Qcent`, `Qglue`, and dimensional properties determine its applied stresses, buckling capacities, and factors of safety.

The current naming convention in `main.m` is:

```matlab
d1Name                     % Name of Design 1
d2Name                     % Name of Design 2
d1, d2                     % Imported geometry structures
sigmaTopD1, sigmaTopD2     % Top compression stress arrays
tauCentD1, tauCentD2       % Web shear stress arrays
d1FOS, d2FOS               % Material failure FOS structures
d1Buck1, d2Buck1           % Case 1 buckling results
% ... d1Buck2 through d1Buck4, and corresponding d2 variables
```

For example, after running `main.m`:

```matlab
d1.I(601)              % Second moment of area at x = 600 mm
d1.Qcent(601)          % First moment of area at neutral axis, x = 600 mm
sigmaTopD1(601)       % Top compression stress at x = 600 mm
d1FOS.FOS_comp(601)   % Compression material FOS at x = 600 mm
d1FOS.minFOS          % Governing material-strength FOS
d1Buck4.minFOS        % Selected layout's Case 4 shear-buckling FOS
```

For 1 mm data beginning at `x = 0`, the MATLAB array index is `x + 1`. For other sampling grids, locate the index from `geometry.x` rather than assuming this offset.

A **higher FOS** means greater capacity relative to the selected applied loading *for that failure mode*. The bridge with the highest FOS in one mode is not necessarily the strongest overall bridge. Compare the minimum FOS across **all applicable material and buckling modes** after validating the assumptions.

Under a fixed loading pattern and linear elastic scaling, a provisional failure-load estimate is:

\[
P_{\mathrm{failure,estimate}}=P_{\mathrm{analyzed}}\,\min(FOS_{\mathrm{all\ applicable\ modes}}).
\]

This extrapolation must be revised if train weight distribution changes with loading stage, or if an unmodeled failure mode controls.

## 8. Adding or modifying designs

1. Modify or create the design in the linked **Onshape** model.
2. Export its **sectional data** and **design properties** into two Excel workbooks matching the established schema.
3. Create `data/<New Design Name>/` and save the files as `<New Design Name>.xlsx` and `<New Design Name> Properties.xlsx`.
4. Update `d1Name` and/or `d2Name` in `main.m` to compare the desired pair.
5. Confirm the two designs have matching sampling positions and that all required properties use the same coordinate and unit conventions.
6. Run `main.m`; review printed values, stress/FOS plots, and any warnings or failed validations.
7. Check predicted critical locations and failure modes against the CAD geometry and practical construction constraints before selecting a design.

For designs of the **same general box-girder topology**, the analysis functions should not need to change. Different web arrangements, glue joints, plate restraints, or support conditions may require changes to the formulas or inputs rather than merely replacing Excel files.

## 9. Model assumptions and limitations

- Simply supported analytical span of **1,200 mm**; six-axle point-load train; self-weight omitted from the introductory force analysis.
- Moving-load envelopes are **numerical approximations** evaluated at discrete train positions and bridge sections.
- Positive bending places the modeled top fibre in compression and bottom fibre in tension; `ybar` is assumed measured upward from the bottom.
- Applied shear and glue stresses rely on the correct `Q` values, effective material widths, and assumed connection load-sharing.
- Plate-buckling checks use idealized coefficients and edge restraints. The compressed-web model and diaphragm-restraint model require additional engineering justification.
- The diaphragm search assumes equal spacing and does **not** enforce matboard consumption, diaphragm strength, or glue connection requirements.
- Splice failure, local bearing at supports, cross-sectional distortion, imperfections, and other construction effects may limit real performance below the analytical prediction.
- The reported `failure_loads.m` minimum is the **material-only** minimum; a final governing result must also include the buckling checks and any additional mechanisms relevant to the selected design.

**Use the MATLAB output as engineering evidence for comparing design iterations, not as a guarantee of the physical failure load.**

## 10. Development status

The uploaded `main.m` establishes the geometry import, loading analysis, applied stresses, and material-FOS comparison. The subsequent Buckling Cases 1–4 and diaphragm-selection workflow are documented here according to the functions developed for the project; verify that those files and their calls have been saved in the repository before running the full eight-mode analysis.

Future work includes validating all buckling assumptions, checking the diaphragm material budget and connection strength, integrating an overall governing FOS/failure-load summary, and reconciling the predictions with physical bridge-test results.
