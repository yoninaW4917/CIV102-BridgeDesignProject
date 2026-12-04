# CIV102 Matboard Bridge Design Project

**University of Toronto · Engineering Science · Fall 2026**

MATLAB-based structural analysis and design comparison for the CIV102 Matboard Bridge Design Project. The repository evaluates simply supported, variable- or constant-depth matboard box-girder designs under a moving six-axle train, using cross-sectional properties derived from Onshape.

The workflow calculates applied shear forces and bending moments, evaluates material and plate-buckling failure modes, and compares the factors of safety (FOS) of two bridge designs. A nonuniform diaphragm optimizer uses dynamic programming to identify the fewest web panels needed to keep Case 4 shear-buckling FOS at or above the minimum FOS of the other evaluated failure modes. It considers local web height, thickness, applied shear stress, and thickness-transition locations.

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
│   └── optimize_diaphragms.m      # Nonuniform diaphragm layout optimization
├── data/
│   ├── Bridge V3/
│   │   ├── Bridge V3.xlsx
│   │   └── Bridge V3 Properties.xlsx
│   └── Bridge V4/
│       ├── Bridge V4.xlsx
│       └── Bridge V4 Properties.xlsx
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
d1Name = 'Bridge V3';
d2Name = 'Bridge V4';
```

The import statements use each design name to locate:

```text
data/<Design Name>/<Design Name>.xlsx
data/<Design Name>/<Design Name> Properties.xlsx
```

For example, to compare a new design against Bridge V3, create `data/Bridge V5/` with the matching pair of workbooks, then set `d2Name = 'Bridge V5';`.

The current `main.m` compares **two designs per run**. Although its analysis functions are reusable for future designs, comparisons of more than two designs simultaneously would require extending the controller in `main.m`.

### Choose the train loading

The latest shared `main.m` uses **Load Case 2, a later-pass loading approximation, with `P_total = 1250` N**:

```matlab
P_total = 1250;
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
| I | Web thickness of one web at each position | `geometry.webThickness` | mm |

The import function ignores the header row and reads the designated columns. Verify that exported values use the same units and reference coordinates across all designs.

### Design-properties workbook

The companion Properties workbook stores scalar configuration values, including deck width and height, glue-tab dimensions, web-to-web distance, web-to-edge distance, initial web dimensions, web droop/arc parameters where applicable, bridge length, and whether the web thickness changes.

Common fields used by the current analysis include:

```matlab
d1.properties.deckWidth
d1.properties.deckHeight
d1.properties.glueTabWidth
d1.properties.webToWebDistance
d1.properties.webToEdgeDistance
d1.properties.bucklingWidth1
d1.properties.bucklingWidth2
d1.webThickness
```

The importer should derive **Case 1 central-flange width** from `webToWebDistance` and **Case 2 side-outstand width** from `webToEdgeDistance`, provided the exported distances represent the unsupported plate dimensions (not merely centre-line distances):

```matlab
geometry.properties.bucklingWidth1 = geometry.properties.webToWebDistance;
geometry.properties.bucklingWidth2 = geometry.properties.webToEdgeDistance;
```

The compressed web width for **Buckling Case 3** is calculated at each span position:

```matlab
b3 = geometry.H - geometry.properties.deckHeight - geometry.ybar;
```

This expression assumes `ybar` is measured **upward from the bottom** and that the plate segment so defined matches the intended compressed-web model. `webThickness` is position-dependent and may change abruptly at reinforcement transitions. The exported `A`, `I`, `ybar`, `Qcent`, and `Qglue` must describe the *same physical section* as the thickness vector; do not vary thickness alone without updating other section properties if they are affected.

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

The stated glue strength requires correct application and at least **72 hours of curing**. Buckling calculations must use the correct *effective* plate thickness: the central flange can be multilayered (`deckHeight`) if the layers act compositely, while Cases 3 and 4 use the local `webThickness`. Fully bonded composite action must be justified.

## 5. Calculation workflow

### A. Applied loading: common to both designs

The train is modeled as six concentrated axle loads on a **simply supported beam**, neglecting bridge self-weight in the basic analysis.

1. `calculate_reactions.m` obtains the reactions using force and moment equilibrium.
2. `shear_moment.m` computes the **shear force diagram (SFD)** and **bending moment diagram (BMD)** for a fixed train location.
3. `moving_train.m` moves the train across the bridge in 1 mm increments, considers both locomotive orientations, excludes axles outside the span, and retains the maximum absolute shear and maximum positive bending moment at each section.

The resulting envelopes are:

$$
V_{\mathrm{env}}(x)=\max_{\mathrm{train\ positions}}|V(x)|,
\qquad
M_{\mathrm{env}}(x)=\max_{\mathrm{train\ positions}}M(x).
$$

**The SFE and BME are shared by the two designs** because the model uses the same support span and train loading. An envelope is not an SFD or BMD from one train position: its values may come from different positions of the moving train.

### B. Applied stresses: calculated separately for each design

Each design uses its own imported sectional properties.

**Bending:**

$$
\sigma_{\mathrm{top}}(x)=\frac{M_{\mathrm{env}}(x)[H(x)-\bar y(x)]}{I(x)},
\qquad
\sigma_{\mathrm{bottom}}(x)=\frac{M_{\mathrm{env}}(x)\bar y(x)}{I(x)}.
$$

These expressions assume `ybar` is measured from the bottom; under positive sagging, the top is compressed and the bottom is in tension.

**Matboard and glue shear:**

$$
\tau_{\mathrm{cent}}(x)=\frac{V_{\mathrm{env}}(x)Q_{\mathrm{cent}}(x)}{I(x)[2t_w(x)]},
\qquad
\tau_{\mathrm{glue}}(x)=\frac{V_{\mathrm{env}}(x)Q_{\mathrm{glue}}(x)}{I(x)b_{\mathrm{glue}}}.
$$

The matboard calculation uses two shear-carrying webs, each of local thickness `geometry.webThickness(x)`, so `bCent = 2 * webThickness`. The glue model uses two effective glue lines (`bGlue = 2 * glueTabWidth`). These load-sharing assumptions and the section properties must match the actual constructed cross-section.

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

The analysis checks four elastic plate-buckling mechanisms in addition to the four material-strength limits:

| Case | Region | Model parameter |
|---|---|---|
| 1 | Central top flange | Central unsupported flange width; compression coefficient `k = 4` |
| 2 | Top-flange side outstands | Side unsupported width; outstand coefficient according to assumed edge restraint |
| 3 | Compressed portion of the webs | Local compressed web height; course-model coefficient `k = 6` |
| 4 | Web shear buckling between diaphragms | Local web thickness and height; variable panel length `a` |

Cases 1–3 compare critical **compressive** buckling stress with the modeled top-fibre compression stress:

$$
\sigma_{\mathrm{cr}}=\frac{k\pi^2 E}{12(1-\nu^2)}\left(\frac{t}{b}\right)^2.
$$

For Case 1, the top deck thickness (`geometry.properties.deckHeight`) is used as the effective plate thickness **only if the bonded layers act together**. For Cases 3 and 4, the local web thickness is obtained from the position-dependent geometry spreadsheet. The selected `k` factors and edge-restraint assumptions must be checked against the construction and course model.

#### Case 4: equation used in the latest code

The current `buckling_case4.m` **and** `optimize_diaphragms.m` implement the same shear-buckling expression from the team's supplied Case 4 calculations:

$$
\boxed{\tau_{\mathrm{cr}}(x,a)=\frac{5\pi^2 E}{12(1-\nu^2)}\left[\left(\frac{t_w(x)}{h(x)}\right)^2+\left(\frac{t_w(x)}{a}\right)^2\right]}
$$

where `t_w(x) = geometry.webThickness(x)` is the thickness of one web, `h(x) = geometry.H(x) - geometry.properties.deckHeight` is the idealized unsupported web height, and `a` is the length of the panel between adjacent diaphragms. All lengths are in millimetres, and stress is returned in MPa when `E` is in MPa. The coefficient **5** is the assumed coefficient in the supplied working notes; the CIV102 project handout specifies matboard material properties but does **not** independently prescribe this Case 4 coefficient.

In MATLAB, both functions use:

```matlab
tauCr = (5 * pi^2 * E) / (12 * (1 - nu^2)) .* ...
    ((t ./ h).^2 + (t ./ a).^2);
```

The optimizer uses `tp`, `hp` for a candidate panel in place of `t`, `h`. Unlike a model that uses only a fixed coefficient times `(t/h)^2`, this equation retains diaphragm-spacing dependence through `(t/a)^2`. Its applicability to tapered, locally reinforced, imperfectly bonded matboard panels must still be verified.

### E. Nonuniform diaphragm location optimization

`optimize_diaphragms.m` uses **dynamic programming**, not a loop that repeatedly inserts evenly spaced diaphragms. Diaphragms at the two support ends are mandatory. Additional diaphragms may be placed at different positions along the support span.

**Objective:** choose the *fewest diaphragms* for which every selected panel meets the Case 4 target:

$$
\min n_{\mathrm{diaphragms}}\quad\text{subject to}\quad
\min_{x\in[x_i,x_{i+1}]}\frac{\tau_{\mathrm{cr}}(x,a_i)}{\tau_{\mathrm{applied}}(x)}
\ge FOS_{\mathrm{other,min}},\qquad a_i=x_{i+1}-x_i.
$$

If multiple qualifying arrangements use the same minimum number of diaphragms, the algorithm chooses the one with the **highest minimum Case 4 FOS**, not necessarily the least matboard area.

**Algorithm:**

1. Generate candidate diaphragm positions at a configurable spacing (`step`, default **10 mm**) and include both support ends and detected web-thickness-transition positions.
2. For every possible pair of candidate positions `(i, j)` with separation at least `minSpacing` (default **50 mm**), calculate the panel length `a = candidates(j) - candidates(i)`. Evaluate local web height, thickness, and applied shear stress at sampled positions within the entire panel.
3. Compute each candidate panel's minimum Case 4 FOS using the formula above. Store the result in `panelFOS(i,j)`; panels below `otherMinFOS` cannot be used.
4. Use dynamic programming to connect acceptable panels from the left to the right support. Record the fewest panels needed to reach each candidate location (`dp`) and the optimal preceding location (`previous`). This does **not** enumerate all full diaphragm-layout combinations.
5. Reconstruct the selected layout and recalculate the Case 4 FOS distribution to return the diaphragm positions, individual spacings, count, minimum FOS and whether the target was reached (`converged`).

For a 1,200 mm span sampled every 10 mm there are **121 regular candidate positions** and **7,260 potential start–end panels** before adding thickness transitions or enforcing construction spacing. The optimizer then selects a much smaller set of panels, with no gaps, to cover the full span. The search is optimal **within this candidate grid and the stated FOS model**, not necessarily for the physical bridge.

The current signature is:

```matlab
result = optimize_diaphragms(geometry, material, ...
    tauCent, otherMinFOS, step, minSpacing);
```

Example `main.m` calls:

```matlab
step = 10;
minSpacing = 50;

d1Buck4 = optimize_diaphragms(d1, material, tauCentD1, ...
    otherMinD1, step, minSpacing);
d2Buck4 = optimize_diaphragms(d2, material, tauCentD2, ...
    otherMinD2, step, minSpacing);
```

The optimizer outputs `positions`, `spacings`, `numDiaphragms`, `spacing` (the **mean** of the nonuniform spacings, retained for backwards compatibility), `FOS`, `tauCr`, `minFOS`, `targetFOS`, and `converged`. If the target is not achieved, the fallback two-end layout is **not** an optimized solution.

`buckling_case4.m` remains available for a **separate equal-spacing check** given a total diaphragm count; the nonuniform optimizer evaluates individual panel lengths internally and does not call `buckling_case4.m`.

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
| `buckling_case4.m` | Calculates Case 4 using the supplied coefficient-5 equation for a specified **uniform** diaphragm count. | Geometry, material, web stress, count → capacity/FOS |
| `optimize_diaphragms.m` | Evaluates candidate web panels and uses dynamic programming to select the fewest **nonuniform** diaphragms meeting the Case 4 target. | Geometry, material, web stress, other minimum FOS, optional step/minimum spacing → selected configuration |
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
d1Buck4.positions     % Optimized diaphragm positions, mm
d1Buck4.spacings      % Individual panel lengths, mm
d1Buck4.converged     % Whether Case 4 reaches the target
```

For 1 mm data beginning at `x = 0`, the MATLAB array index is `x + 1`. For other sampling grids, locate the index from `geometry.x` rather than assuming this offset.

A **higher FOS** means greater capacity relative to the selected applied loading *for that failure mode*. The bridge with the highest FOS in one mode is not necessarily the strongest overall bridge. Compare the minimum FOS across **all applicable material and buckling modes** after validating the assumptions.

Under a fixed loading pattern and linear elastic scaling, a provisional failure-load estimate is:

$$
P_{\mathrm{failure,estimate}}=P_{\mathrm{analyzed}}\,\min(FOS_{\mathrm{all\ applicable\ modes}}).
$$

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
- Buckling checks use idealized plate coefficients and edge restraints. Case 4 uses the supplied coefficient-5 formula; the handout does not validate it as a matboard-specific law. The compressed-web and diaphragm-restraint models require additional engineering justification.
- The diaphragm search uses **nonuniform** candidate positions and does **not** enforce total matboard consumption, diaphragm stiffness, diaphragm strength, or glue connection requirements. Its 50 mm minimum spacing is a configurable fabrication assumption, not a course-specified limit.
- Splice failure, local bearing at supports, cross-sectional distortion, imperfections, and other construction effects may limit real performance below the analytical prediction.
- The reported `failure_loads.m` minimum is the **material-only** minimum; a final governing result must also include the buckling checks and any additional mechanisms relevant to the selected design.

**Use the MATLAB output as engineering evidence for comparing design iterations, not as a guarantee of the physical failure load.**

## 10. Development status and verification

The latest shared `main.m` compares Bridge V3 with Bridge V4 and uses a nominal 1,250 N later-pass train approximation. The project includes four material FOS checks, four buckling checks, an overall governing-FOS summary, and nonuniform diaphragm optimization. The latest shared `buckling_case4.m` and `optimize_diaphragms.m` implement the same coefficient-5 equation directly; **no additional `case4_panel_fos.m` file is required**.

Before finalizing results, verify the actual saved `main.m` calls the nonuniform optimizer and displays **individual diaphragm spacings** rather than presenting `result.spacing` as a uniform distance. Confirm the cross-sectional spreadsheets correspond to the final fabricated design and that all assumptions about bonded layers, plate-edge restraint, diaphragm stiffness, and shear load distribution are defensible.

Future work includes calculating diaphragm matboard consumption, evaluating joints and support bearing, validating the plate-buckling approximations with physical tests, and reconciling numerical predictions against observed bridge performance.

![Release](https://img.shields.io/badge/release-v1.1.0-blue)
![Language](https://img.shields.io/badge/language-MATLAB-orange)
![Status](https://img.shields.io/badge/status-development-yellow)