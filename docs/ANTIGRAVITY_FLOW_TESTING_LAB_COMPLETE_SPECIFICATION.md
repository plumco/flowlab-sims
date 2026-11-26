# HULIOT FLOW TESTING LAB — COMPLETE ANTIGRAVITY SPECIFICATION & DISCUSSION LOG
**Document Reference:** `HULIOT-FTL-AGY-SPEC-2026-V1`  
**Location:** `c:\Users\umesh\OneDrive\Desktop\huliot-sims\docs\ANTIGRAVITY_FLOW_TESTING_LAB_COMPLETE_SPECIFICATION.md`  
**System Module:** `lib/simulators/flow_testing_lab/`  
**Target Platform:** Huliot Engineering FlowLab (Web, Desktop, Android, iOS)  
**Session Scope:** Antigravity AI Assistant & Engineering Lead Umesh (Huliot Piping Systems, India)

---

## 1. Executive Summary & Project Intent

The **FLOW TESTING LAB** is an industrial-grade, certified virtual laboratory and physical testing module created inside the Huliot Simulators Hub (`huliot-sims`). It provides a comprehensive testing environment for thermoplastic drainage and pressure piping systems:
- **Polypropylene (PP):** PP-H & PP-Copolymer conforming to **BS EN 1451-1:1998** / EN 12056.
- **Polyvinyl Chloride (PVC):** Unplasticized PVC conforming to **IS 4985:2021** / **ISO 1167** / **EN 1401**.
- **High-Density Polyethylene (HDPE):** PE100 conforming to **ISO 4427** / **EN 1519**.

The lab features a **Combined 3D Virtual Testing Room**, real procedural physics calculation engines (no game logic, real formulas), interactive user testing sliders with standard threshold markers, procedural failure animation models (burst, sag, crack, leak, chemical degradation), an unbiased 3-pillar evaluation matrix, and automated statutory **4-Page Certified PDF Laboratory Reports**.

---

## 2. Chronological Record of Antigravity Discussions & Requirements

### Turn 1: Initial Module Creation & Hub Integration
- **Hub Card:** Add prominent featured card for `FLOW TESTING LAB` at the top of the *DRAINAGE & STACK HYDRAULICS* section:
  > *"FLOW TESTING LAB - Material + Flow + Pressure Testing Lab - 5 Tests Inside"*
- **Navigation:** Seamless transition into the Lab with a visible **"Back to Hub"** button; existing simulators (`sunken-swept-tee`, `single-stack`, `acoustic`, `aerator`, etc.) remain completely untouched.
- **Lab Layout:** ONE unified 3D Virtual Lab Room:
  - **Top Bar:** Material selector tabs (**PP | PVC | HDPE**) + "Back to Hub" button.
  - **Left Panel:** Material Rack (Parameters & Live User Inputs).
  - **Center Panel:** Heavy Test Bench with 3D Pipe Specimen & Wall Telemetry Monitors.
  - **Right Panel:** Test Control Panel & Statutory Reporting Suite.
  - **Background:** Industrial laboratory documentation wall & epoxy grid floor.
- **User Live Inputs:** Material, DN Size (32, 40, 50, 75, 90, 110, 125, 160), Application Area (**B** Above-Ground / **BD** Underground/Above-Ground), Material Sub-Type (PP-H / PP-Copolymer / Pure PP / PP-MD), Outer Diameter (OD), Wall Thickness ($t$), Density ($\rho$), MFR, Batch No.
- **Standards Database (Locked):**
  - **PP (BS EN 1451-1:1998):** Table 5 dimensions, Table 6 Hydrostatic (PP-H: $140\text{h} / 80^\circ\text{C} / 6.0\text{ MPa}$; PP-Copolymer: $140\text{h} / 80^\circ\text{C} / 4.2\text{ MPa}$; $1000\text{h} / 95^\circ\text{C} / 2.5\text{ MPa}$), Longitudinal Reversion $\le 2\%$, OIT $\ge 8\text{ min}$, Ring Stiffness $SN \ge 4\text{ kN/m}^2$ for Area BD.
  - **PVC (IS 4985 / ISO 1167):** Density $1.40 - 1.46\text{ g/cm}^3$, Vicat Softening $\ge 80^\circ\text{C}$, Hydrostatic $60^\circ\text{C} / 1000\text{h} / 1.16 \times PN$.
  - **HDPE (ISO 4427):** Density $\ge 0.955\text{ g/cm}^3$, MFR $0.2 - 1.4\text{ g/10min}$ at $190^\circ\text{C} / 5\text{kg}$, MRS $10\text{ MPa}$ for PE100.
- **5 Core Physical Tests:**
  1. Hydrostatic Pressure Test
  2. Tensile Strength Test (UTM)
  3. Falling Weight Impact Test (0°C Striker)
  4. Thermal Stability (Vicat Softening / OIT / Longitudinal Reversion)
  5. Density, MFR & Ring Stiffness ($SN \ge 4\text{ kN/m}^2$ for Area BD)

---

### Turn 2: UI Cleanup & Live Telemetry Graphs
- **Bullet Formatting:** Replaced raw bullet characters (`•`) in headers with standardized, high-clarity typography.
- **Wall Telemetry Monitors:** Populated the 3 previously empty rectangular boxes on the back wall above the test bench with synchronized live dynamic graphs (Pressure vs Time, Hoop Stress vs Time, Thermal Stability).
- **Header Cleanliness:** Consolidated navigation into a single prominent "Back to Hub" button in the top material control bar.

---

### Turn 3: Hydrostatic Calculation Rigor & Graph Synchronization
- **Strict Physical Equation:**
  $$\sigma = \frac{P \times (OD - t)}{2 \times t}$$
- **Verification Benchmark:**
  - For $DN = 110\text{ mm}$, $OD = 110.0\text{ mm}$, $t = 3.4\text{ mm}$, at $P = 2.64\text{ bar}$ ($0.264\text{ MPa}$):
    $$\sigma = \frac{0.264 \times (110 - 3.4)}{2 \times 3.4} = \frac{0.264 \times 106.6}{6.8} = 4.1386\text{ MPa} \approx 4.14\text{ MPa}$$
- **Synchronization Rule:** Both Wall Monitors (Monitor 1: Pressure $P$ in bar and Monitor 2: Hoop Stress $\sigma$ in MPa) must strictly derive from the exact same dynamic pressure $P$. Independent or unsynchronized curves are strictly disallowed.

---

### Turn 4: PDF Report Refinements & Signatory Protocol
- **Material Differentiation:**
  - Removed MFR from PVC test reports; replaced with **K-Value & Vicat Softening Test**.
  - Retained MFR exclusively for Polypropylene (PP) and Polyethylene (HDPE).
- **Application Area Rule:**
  - Area **BD**: Ring Stiffness test active ($SN \ge 4.0\text{ kN/m}^2$).
  - Area **B**: Ring Stiffness marked strictly as **"N/A (Above-Ground)"**.
- **Signatory Anonymity:**
  - No real personal employee names are written in test reports.
  - Signatures marked strictly as **"Authorized Signatory"** with blank signature lines for legal neutrality.

---

### Turn 5: PVC UI Normalization
- Removed MFR input field from the Material Rack when PVC is active.
- Renamed the 5th test for PVC to **"Density & Vicat"** (or "Density & Vicat + Ring Stiffness (BD)").
- Guaranteed that Hoop Stress formulas remained untouched.

---

### Turn 6: BS EN 1451-1:1998 Database Integrity for PP
- Switching to PP strictly resets and loads **BS EN 1451-1:1998** standards:
  - PP-H: Hydrostatic $140\text{h} / 80^\circ\text{C} / 6.0\text{ MPa}$.
  - PP-Copolymer: Hydrostatic $140\text{h} / 80^\circ\text{C} / 4.2\text{ MPa}$.
  - Nominal Density: $0.905\text{ g/cm}^3$.
  - MFR per ISO 1133.
  - Ring Stiffness: $SN \ge 4.0\text{ kN/m}^2$ for Area BD.
- Standardized material branding to generic **"PP"** (omitting brand prefixes).

---

### Turn 7: Unbiased Logic, User Controls, Sampling Protocol & Laboratory PDF Declaration
- **The Unbiased Evaluation Logic:**
  - No pipe passes on Density alone.
  - **$\text{PASS} = \text{Density} + \text{Mechanical} + \text{Acoustic (EN 14366)} \text{ all PASS}$.**
  - Standard Density Bounds:
    - Pure PP / Copolymer: $0.90 - 0.95\text{ g/cm}^3$
    - PP-MD (Mineral Reinforced): $1.18 - 1.40\text{ g/cm}^3$
    - Unplasticized PVC: $1.35 - 1.46\text{ g/cm}^3$
    - HDPE (PE100): $\ge 0.955\text{ g/cm}^3$
  - **High Filler Flag:** Density $> 1.50\text{ g/cm}^3$ for Pure PP, $> 1.45\text{ g/cm}^3$ for PP-MD, and $> 1.66\text{ g/cm}^3$ for PVC indicates excessive inert calcium carbonate ($\text{CaCO}_3$) loading.
  - If Density is elevated but Mechanical or Acoustic fails $\rightarrow$ Overall Verdict: **FAIL — "Only Weight Increased, Not Acoustic"**.
- **Interactive User Sliders & Standard Green Lines:**
  - Pressure: $0 - 20\text{ Bar}$ (Standard Limit: PP 6 Bar, PVC 10 Bar, HDPE 8 Bar).
  - Temperature: $20 - 150^\circ\text{C}$ (Standard Limit: PP 140°C, PVC 80°C).
  - Falling Striker Weight: $1 - 50\text{ kg}$ (Standard Limit: 1.0 kg for Area B, 1.6 kg for Area BD).
  - Pull Force: $0 - 5000\text{ N}$.
  - Test Duration: $0 - 1000\text{ Hours}$.
- **Procedural 3D Failure Modes:**
  - Pressure $> \text{Burst Threshold} \rightarrow$ **BURST RUPTURE** (jagged wall tear, pressure drop to 0).
  - Temperature $> \text{Softening Point} \rightarrow$ **THERMAL MELT / SAG** (catenary thermal deflection).
  - Weight $> \text{Impact Capacity} \rightarrow$ **BRITTLE SHATTER / CRACK** (fracture lines at impact locus).
- **Test Conditioning & Statistical Sampling (ISO 2859-1):**
  - Conditioning: $24\text{ Hours}$ at $23^\circ\text{C} \pm 2^\circ\text{C}$.
  - Sample Quantity: Minimum $3$ specimens per batch.
  - **Statistical Quality Rule:** If $1$ out of $3$ specimens fails, the batch verdict is **OVERALL FAIL**.
- **Additional Standardized Tests:**
  - **Flow Hydraulics Test:** Discharge rate ($Q\text{ l/s}$), self-cleansing velocity ($v \ge 0.70\text{ m/s}$), and trap seal loss retention ($\le 25\text{ mm}$).
  - **Joint Tightness & Leak Test (EN 1053 / EN 1277):** Resistance of elastomeric socket joints to $0.5\text{ Bar}$ internal water pressure for $15\text{ Minutes}$.
- **Certified PDF Report — ONLY OUR LAB:**
  - Strictly omits all external commercial competitor names or datasheets (Astral, Supreme, Geberit, Fraunhofer, etc.).
  - 4-Page Architecture:
    - **Page 1:** Cover Page, Sample Identification, Batch Details, Overall Verdict.
    - **Page 2:** Test Results Matrix with General Standard Codes (BS EN 1451-1:1998, IS 4985, ISO 4427, EN 14366).
    - **Page 3:** Filler Loading & Failure Mechanics Analysis.
    - **Page 4:** Statutory Lab Declaration, QR Code Verification, and Authorized Signatory.
  - **Mandatory Statutory Declaration (Page 4):**
    > *"All results are from this Lab's own testing as per codes listed above."*

---

### Turn 8: Realistic Visual & Installation Engineering
- **3-Layer Pipe in 3D:**
  - Outer Layer ($0.7\text{ mm}$ virgin polymer protection).
  - Middle PP-MD Layer ($2.0\text{ mm}$ high-density sound-attenuating mineral core).
  - Inner Layer ($0.7\text{ mm}$ hydraulic low-friction smooth white bore).
  - Integral Bell Socket with embedded EPDM rubber sealing ring.
  - Interactive technical caliper bracket overlay indicating individual layer thicknesses.
- **Real Water Flow Simulation & Slope Control:**
  - Slope slider: $0.5\% - 5.0\%$.
  - Slope $< 1.0\%$: Flags sluggish / stagnant flow; displays sediment/sludge deposition along pipe invert with alert banner.
  - Slope $1.0\% - 4.0\%$: Displays smooth self-cleansing flow ($v \ge 0.70\text{ m/s}$) with animated bubbles and surface ripples.
  - Slope $> 4.0\%$: Displays outlet discharge vortex swirl due to excessive velocity.
- **Installation Mistake & Structural Sag Test:**
  - Support Spacing slider ($0.5 - 3.0\text{ m}$, standard threshold $\le 1.2\text{ m}$): Excessive bracket spacing triggers catenary deflection sag in the 3D pipe model.
  - Joint Misalignment slider ($0.0 - 5.0^\circ$, standard threshold $\le 1.5^\circ$): Angular misalignment triggers active socket joint spray and pinched gasket warning.
- **Chemical & Hot Water Durability Test:**
  - Water Temperature slider ($20 - 95^\circ\text{C}$).
  - Chemical effluent selector: Neutral Water, Acidic Effluent (pH 2), Alkaline Detergent (pH 12), Organic Solvents.
  - High temperature combined with harsh chemicals triggers visual pipe softening deformation and amber discoloration patina.
- **Side-by-Side Dual Bench Comparative Burst Test:**
  - Synchronous pressurization of Pipe A (3-Layer PP-MD) vs Pipe B (Single-Layer PVC / High-Chalk PP).
  - Pipe B bursts prematurely at $7.8\text{ Bar}$ (8.2s). Pipe A sustains pressure up to $16.5\text{ Bar}$ ($+112\%$ burst margin).
- **PDF Report Photo of Failed Pipe:**
  - High-detail vector SVG photograph on Page 1 depicting the ruptured pipe specimen with red crosshair target callout:
    `⌖ RUPTURE LOCUS: L = 450 mm, Hoop Stress at Burst: 18.8 MPa`.

---

### Turn 9: Lightweight Software Architecture & Mobile Performance
- **Low-Poly Procedural Geometry:** Implemented 100% using Flutter's procedural `CustomPainter` on a 2D canvas with isometric perspective. Zero external 3D engines, zero heavy `.obj` / `.gltf` / `.fbx` meshes, zero WebGL shaders. Total runtime memory $< 15\text{ MB}$.
- **One Pipe Model Reused Everywhere:** A single unified procedural pipe model (`_draw3dPipeSpecimen`) powers all 10 physical and installation tests.
- **Max 200 Water Particles Limit:** Capped active water bubbles to 6–12 lightweight vector circles, well below the 200 particle threshold.
- **No Shadows, Reflections, or Heavy Textures:** Zero blur `BoxShadow`, zero `MaskFilter.blur`, zero raytraced reflections, and zero raster bitmap assets.
- **Strict Lazy Loading & Memory Unload:**
  - `FlowTesting3dRoom` is **never** instantiated or rendered while on the Hub Page.
  - When navigating away ("Back to Hub"), `FlowTestingLabScreen.dispose()` immediately terminates all controllers, timers, and painters, returning memory to the system.
- **Performance Shielding:** Wrapped 3D canvas inside `RepaintBoundary` to isolate draw calls and prevent unnecessary frame repainting.

---

### Turn 10: 3D Virtual Test Bench Graphs Scaling & Top Layout Fix
- **Problem Statement:** Graphs for Density & Vicat and Conformity Audit were cut off at the top; Y-axis values went out of bounds; green standard lines clipped outside chart boxes; and there was awkward blank space at the top of the test bench.
- **Fixed Y-Axis Scale Across All 3 Monitors:**
  - **Monitor 1 (`DECELERATION FORCE & PRESSURE`):** Fixed scale $0.0 - 20.0\text{ bar / kN}$. Standard green line (`STD: 6.0bar`) positioned at $30\% - 50\%$ height.
  - **Monitor 2 (`DENSITY & VICAT`):** Fixed scale $0.0 - 16.0\text{ MPa}$ for Hydrostatic Hoop Stress (target $4.2 - 10.0\text{ MPa}$ sits at $26\% - 62.5\%$ height) or $0.0 - 160.0^\circ\text{C}$ for Vicat Thermal Softening (target $80^\circ\text{C}$ sits at $50\%$ height; target $130^\circ\text{C}$ sits at $81\%$ height). Green line never cuts off at the top.
  - **Monitor 3 (`CONFORMITY AUDIT`):** Fixed scale $0.0 - 120.0\%$. Standard requirement green line (`STD: 100%`) sits at $83.3\%$ height, leaving a clean $16.7\%$ top margin.
- **Mathematical Clamping:** Plotted data points and target lines strictly clamped to $[plotT + 5.0, plotB - 5.0]$, guaranteeing zero out-of-bounds clipping.
- **Visible Labels & Units:** Explicit Y-axis unit badge (`[$yUnit]`), X-axis `TIME ($xUnit)`, numerical tick marks, and standard threshold tags (`STD: ...`) displayed on all 3 monitors.
- **Elimination of Blank Space:** Compacted top status bar to `top: 6`; monitors start directly at `y = 32.0`; heavy test bench table elevated from `0.65 * h` to `0.58 * h`. Blank gap completely eliminated.

---

### Turn 11: Elimination of PDF Report Specimen Photo Contradiction
- **Problem Statement:** When an overall audit failed (e.g. high filler, density out of range, vicat failure, hydrostatic leak, or statistical 1-of-3 failure), the report header correctly flagged **FAIL**, but the 3D Specimen Inspection Photo box on Page 1 defaulted to displaying a green callout:
  `SPECIMEN INTACT: ZERO CRACK / ZERO BURST` and `INSPECTION STATUS: STRUCTURALLY INTACT & COMPLIANT`.
- **Strict Photo-to-Verdict Synchronization Logic:**
  - **If Overall Audit = FAIL (`!isPass`):**
    - The Specimen Photo **MUST strictly show CRACK / BURST / FAILURE graphics** with red crosshair target marker (`⌖`).
    - Inspection Status Title: **`INSPECTION STATUS: STRUCTURALLY FAILED & NON-COMPLIANT - FAILURE DETECTED`** (or specific primary failure zone).
    - Inspection Callout Banner: Red `#b91c1c` banner with failure locus.
    - Status Pill: `[ STRUCTURALLY FAILED • NON-COMPLIANT ]`.
    - **Zero mention of "INTACT" or "COMPLIANT" when the verdict is FAIL.**
  - **If Overall Audit = PASS (`isPass`):**
    - **ONLY THEN** show:
      - Callout Banner: `SPECIMEN INTACT: ZERO CRACK / ZERO BURST` (green `#15803d`).
      - Inspection Status Title: `INSPECTION STATUS: STRUCTURALLY INTACT & COMPLIANT`.
      - Status Pill: `[ COMPLIANT SPECIMEN • 100% INTACT ]`.
      - Pipe Body: 100% clean concentric wall with zero fissures or leaks.

---

### Turn 12: Brand Name / Sample Details Section & Dynamic Chain-of-Custody Header
- **Problem & Requirement Statement:**
  - Add section **"BRAND / SAMPLE DETAILS"** at the top of the Left Side Panel (`USER CONTROLS`), directly above the material resin card ("Polypropylene Resin").
  - Provide a **Brand Name Dropdown** with options: `[None / Unbranded, Huliot, Supreme, Astral, Prince, Ashirvad, Finolex, Custom / Other]` along with a **Free Text Input** field for Brand Name.
  - Add text fields for **Batch No.** and **Sample ID** (default: `SMP-01`).
  - **Strict Constraint:** Do **NOT** auto-fill any Brand; default brand MUST be empty string (`''`).
  - **PDF Report Header & Identification Synchronization:**
    - If Brand Name is empty: PDF Report Header strictly displays **`General / Unbranded Sample - No Brand Claimed`**.
    - If Brand Name is entered: PDF Report Header strictly displays **`Brand: [Entered Name] - Tested Sample`** and appends the mandatory statutory disclaimer: **`Result is for this tested sample only`**.
    - All sliders, 3D pipe models, burst physics, and failure modes remain 100% identical.

---

### Turn 13: Collapsible & Hideable Left / Right Panels, Edge Arrow Buttons & 'Full View' 3D Mode
- **Collapsible Desktop & Mobile Architecture:**
  - **Left Panel (`USER CONTROLS`):** Smooth animated slide in/out (`AnimatedContainer` from $350\text{ px}$ to $0\text{ px}$, $280\text{ ms}$ `Curves.easeInOutCubic`).
  - **Right Panel (`TEST CONTROL PANEL`):** Smooth animated slide in/out (`AnimatedContainer` from $380\text{ px}$ to $0\text{ px}$, $280\text{ ms}$ `Curves.easeInOutCubic`).
  - **Edge Arrow Buttons:**
    - On Left Panel: Arrow button (`Icons.chevron_left_rounded`) in panel header and pinned right-edge tab handle (`x = 350, y = 70`) to slide panel in/hide.
    - On Right Panel: Arrow button (`Icons.chevron_right_rounded`) in panel header and pinned left-edge tab handle (`x = 0, y = 70`) to slide panel in/hide.
  - **Floating Restore Buttons:**
    - When Left panel is hidden: Floating capsule `[ ❯ Controls ]` appears on left edge over 3D room to restore.
    - When Right panel is hidden: Floating capsule `[ ❮ Tests ]` appears on right edge over 3D room to restore.
  - **'Full View' Mode on Top Bar:**
    - Interactive top button toggles full-screen 3D (`Full View` ⛶ vs `Exit Full View` 🗗).
    - When Full View is enabled, both Left and Right panels hide simultaneously, and the 3D Virtual Test Bench automatically expands to **100% full screen width**.
    - Floating banner `FULL 3D VIEW ACTIVE` with quick exit pill displayed at bottom.
  - **Zero State Loss:**
    - Panels are retained in widget tree via `OverflowBox(minWidth: ..., maxWidth: ...)` + `ClipRect`, ensuring that all slider values, brand inputs, batch numbers, sample IDs, and test selections are **100% preserved** without re-instantiation.
  - **Mobile Responsive Integration:**
    - Supports full 3D toggle on mobile screen dimensions ($< 980\text{ px}$), with quick floating switches between `User Controls`, `3D Test Bench`, and `Test Panel`.

---

## 3. Mathematical & Engineering Formulas Implemented

### 3.1 Circumferential Hoop Stress (Barlow / ISO 1167 Formula)
$$\sigma = \frac{P \times (OD - t)}{2 \times t}$$
*Where:*
- $\sigma$ = Circumferential hoop stress in Megapascals ($\text{MPa}$).
- $P$ = Internal hydrostatic test pressure in Megapascals ($1\text{ Bar} = 0.1\text{ MPa}$).
- $OD$ = Outer pipe diameter in millimeters ($\text{mm}$).
- $t$ = Minimum wall thickness in millimeters ($\text{mm}$).

### 3.2 Tensile Stress & Percentage Elongation at Break (ISO 527-1)
$$\sigma_t = \frac{F_{\text{max}}}{A_0} = \frac{F_{\text{max}}}{\pi \times t \times (OD - t)}$$
$$\epsilon_b = \frac{L_b - L_0}{L_0} \times 100\%$$
*Where:*
- $F_{\text{max}}$ = Tensile pull load at yield/break ($\text{N}$).
- $A_0$ = Cross-sectional annular area of the pipe specimen ($\text{mm}^2$).
- $L_0$ = Gauge length ($50.0\text{ mm}$).
- $L_b$ = Final length at specimen fracture ($\text{mm}$).

### 3.3 Ring Stiffness Calculation (EN ISO 9969)
$$S = \left(0.0186 + 0.025 \times \frac{y}{d_i}\right) \times \frac{F}{L \times y}$$
*Where:*
- $S$ = Ring stiffness ($\text{kN/m}^2$, required $SN \ge 4.0\text{ kN/m}^2$ for Area BD).
- $F$ = Compressive force corresponding to $3.0\%$ diametric pipe deflection ($\text{kN}$).
- $L$ = Specimen length ($0.30\text{ m}$).
- $y$ = Vertical diametric deflection ($0.03 \times d_i\text{ m}$).
- $d_i$ = Mean internal diameter ($OD - 2t$).

### 3.4 Support Spacing Catenary Sag Deflection
$$y_{\text{sag}} = \frac{5 \cdot w \cdot L^4}{384 \cdot E \cdot I}$$
*Where:*
- $w$ = Distributed weight of pipe + water payload ($\text{N/m}$).
- $L$ = Distance between pipe support brackets ($\text{m}$).
- $E$ = Flexural modulus of elasticity ($PP \approx 1350\text{ MPa}$, $PVC \approx 3000\text{ MPa}$).
- $I$ = Second moment of area ($I = \frac{\pi}{64} (OD^4 - d_i^4)$).

---

## 4. Architectural Summary & Code File Map

| File Path | Functional Responsibility |
|:---|:---|
| `lib/simulators/flow_testing_lab/flow_testing_lab_module.dart` | Simulator module contract, metadata registration, lazy loader. |
| `lib/simulators/flow_testing_lab/models/flow_testing_models.dart` | Pipe inputs, BS EN 1451-1 / IS 4985 / ISO 4427 standard values, failure modes, statistical sampling models, unbiased logic. |
| `lib/simulators/flow_testing_lab/screens/flow_testing_lab_screen.dart` | Primary lab UI screen, 3-column desktop layout, mobile tabs, lifecycle management (`dispose`). |
| `lib/simulators/flow_testing_lab/services/flow_testing_physics_engine.dart` | Deterministic physics calculations, hoop stress, burst limits, catenary sag, unbiased logic engine. |
| `lib/simulators/flow_testing_lab/services/flow_testing_report_service.dart` | 4-Page PDF & HTML report generator, SVG failed pipe photograph, QR code generator, statutory declaration. |
| `lib/simulators/flow_testing_lab/widgets/flow_testing_3d_room.dart` | Procedural 3D Virtual Lab Room, 3-layer pipe, water flow, 3 wall monitors with fixed scale, apparatus renderers. |
| `lib/simulators/flow_testing_lab/widgets/material_rack_panel.dart` | Left panel: User input sliders, standard green threshold lines, batch data, physical parameter controls. |
| `lib/simulators/flow_testing_lab/widgets/test_bench_panel.dart` | Right panel: 10 test execution buttons, sequential runner, live results table, PDF download actions. |
| `test/flow_testing_lab_test.dart` | 24/24 Comprehensive unit tests validating all physical equations, standards, unbiased logic, and PDF generation. |

---

## 5. Verification & Validation Metrics

1. **Unit Test Coverage:** 25/25 Automated tests passing (`flutter test test/flow_testing_lab_test.dart`).
2. **Release Web Compilation:** Production release built successfully (`flutter build web --release`).
3. **Live Headless Browser Verification:** Verified on `http://localhost:8080/#/` with active subagents; screenshots confirming 3 wall monitors within safe bounds.
4. **Mirror Backup:** Synchronized to `C:\Users\umesh\OneDrive\Desktop\Flowlab_sims_v01\`.

---
*End of Specification — Compiled on 17-Nov-2026 for Huliot Piping Systems India.*
