import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/flow_testing_models.dart';

/// Combined 3D Virtual Lab Room & Testing Bench.
///
/// Features low-poly 3D rendered pipe specimen, active testing fixtures,
/// live animation for all 5 tests, and floating real-time sensor graphs.
class FlowTesting3dRoom extends StatefulWidget {
  final UserPipeInput input;
  final TestType activeTest;
  final TestRunState testState;
  final double animationProgress; // 0.0 to 1.0
  final TestResultItem? testResult;
  final bool isDark;
  final ValueChanged<UserPipeInput>? onInputChanged;

  const FlowTesting3dRoom({
    super.key,
    required this.input,
    required this.activeTest,
    required this.testState,
    required this.animationProgress,
    this.testResult,
    required this.isDark,
    this.onInputChanged,
  });

  @override
  State<FlowTesting3dRoom> createState() => _FlowTesting3dRoomState();
}

class _FlowTesting3dRoomState extends State<FlowTesting3dRoom> {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF0A0F1D) : const Color(0xFF0F172A),
          border: Border.all(
            color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFF334155),
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            // 3D Canvas (RepaintBoundary keeps frame rendering lightweight on mobile/low-end laptops)
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _VirtualLabRoomPainter(
                    input: widget.input,
                    activeTest: widget.activeTest,
                    testState: widget.testState,
                    progress: widget.animationProgress,
                    isDark: widget.isDark,
                  ),
                ),
              ),
            ),

            // Top Status Overlay (Compact to eliminate blank space at top of Test Bench)
            Positioned(
              top: 6,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.videocam_rounded, size: 14, color: Color(0xFF38BDF8)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '3D VIRTUAL TEST BENCH • ${widget.activeTest.title.toUpperCase()}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.6,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Active Test State Badge
                  _buildStateBadge(),
                ],
              ),
            ),

            // FEATURE 2: 3D View Mode Control Toolbar (Above 3D Pipe)
            Positioned(
              top: 36,
              left: 12,
              child: _build3dViewModeBar(),
            ),

            // Bottom Floating Real-Time Graph HUD
            Positioned(
              bottom: 12,
              right: 14,
              child: _buildLiveGraphHud(),
            ),

            // Specimen 3D Dimension Badge (Bottom Left)
            Positioned(
              bottom: 12,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.70),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.input.material.code} DN ${widget.input.dnSize} (${widget.input.materialType})',
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'OD: ${widget.input.outerDiameter.toStringAsFixed(1)} mm • Wall: ${widget.input.wallThickness.toStringAsFixed(1)} mm • Series: ${widget.input.pipeSeries}',
                      style: const TextStyle(color: Colors.white70, fontSize: 9),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build3dViewModeBar() {
    final bool isCutaway = widget.input.showCutaway && !widget.input.showExplodedView;
    final bool isExploded = widget.input.showExplodedView;
    final bool isNormal = !widget.input.showCutaway && !widget.input.showExplodedView;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Normal View Button
          InkWell(
            onTap: () {
              widget.onInputChanged?.call(widget.input.copyWith(
                showCutaway: false,
                showExplodedView: false,
              ));
            },
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isNormal ? const Color(0xFF0284C7) : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Normal View',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: isNormal ? Colors.white : Colors.white70,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Cutaway View Button
          InkWell(
            onTap: () {
              widget.onInputChanged?.call(widget.input.copyWith(
                showCutaway: true,
                showExplodedView: false,
              ));
            },
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isCutaway ? const Color(0xFF38BDF8) : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.content_cut_rounded, size: 11, color: isCutaway ? Colors.black87 : const Color(0xFF38BDF8)),
                  const SizedBox(width: 4),
                  Text(
                    'Cutaway View',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isCutaway ? Colors.black87 : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Exploded View Button
          InkWell(
            onTap: () {
              widget.onInputChanged?.call(widget.input.copyWith(
                showExplodedView: true,
                showCutaway: false,
              ));
            },
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isExploded ? const Color(0xFF10B981) : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.view_in_ar_rounded, size: 11, color: isExploded ? Colors.black87 : const Color(0xFF10B981)),
                  const SizedBox(width: 4),
                  Text(
                    'Exploded View',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isExploded ? Colors.black87 : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (isExploded && widget.input.material == PipeMaterial.pp) ...[
            const SizedBox(width: 8),
            Container(width: 1, height: 14, color: Colors.white24),
            const SizedBox(width: 8),
            const Text('Explode Dist:', style: TextStyle(fontSize: 8.5, color: Colors.grey)),
            SizedBox(
              width: 80,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
                  trackHeight: 2,
                  activeTrackColor: const Color(0xFF10B981),
                ),
                child: Slider(
                  value: widget.input.explodeDistancePct,
                  min: 0.0,
                  max: 100.0,
                  onChanged: (val) {
                    widget.onInputChanged?.call(widget.input.copyWith(explodeDistancePct: val));
                  },
                ),
              ),
            ),
            Text(
              '${widget.input.explodeDistancePct.toInt()}%',
              style: const TextStyle(fontSize: 8.5, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: () {
                widget.onInputChanged?.call(widget.input.copyWith(
                  showCutaway: false,
                  showExplodedView: false,
                ));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: const Text('Back to Normal', style: TextStyle(fontSize: 8, color: Colors.white)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStateBadge() {
    Color bg = const Color(0xFF334155);
    Color fg = Colors.white70;
    String label = 'IDLE • READY';

    if (widget.testState == TestRunState.running) {
      bg = const Color(0xFF0284C7);
      fg = Colors.white;
      label = 'RUNNING (${(widget.animationProgress * 100).toInt()}%)';
    } else if (widget.testState == TestRunState.passed) {
      bg = const Color(0xFF15803D);
      fg = Colors.white;
      label = 'PASS • VERIFIED';
    } else if (widget.testState == TestRunState.failed) {
      bg = const Color(0xFFB91C1C);
      fg = Colors.white;
      label = 'FAIL • CRITICAL';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildLiveGraphHud() {
    final points = widget.testResult?.timeSeriesGraphPoints ?? [];
    if (points.isEmpty) return const SizedBox.shrink();

    return Container(
      width: 220,
      height: 105,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                switch (widget.activeTest) {
                  TestType.hydrostatic => 'LIVE PRESSURE (bar)',
                  TestType.tensile => 'TENSILE LOAD (kN)',
                  TestType.impact => 'IMPACT FORCE (kN)',
                  TestType.vicatOit => 'DSC HEAT FLOW (mW)',
                  TestType.densityMfrRing => 'COMPRESSIVE FORCE (N)',
                  TestType.flowHydraulics => 'DISCHARGE FLOW (l/s)',
                  TestType.jointLeak => 'JOINT SEAL (bar)',
                  TestType.acoustic => 'SOUND PRESSURE (dB(A))',
                  TestType.installationMistake => 'CATENARY SAG (mm)',
                  TestType.chemicalHotWater => 'TEMP RETENTION (%)',
                  TestType.dualBenchCompare => 'DUAL PRESSURE (bar)',
                },
                style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 8.5, fontWeight: FontWeight.bold),
              ),
              Text(
                '${widget.testResult?.measuredNumericValue.toStringAsFixed(widget.activeTest == TestType.hydrostatic ? 2 : 1) ?? '0.00'} ${widget.testResult?.unit ?? ''}',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _MiniGraphPainter(
                points: points,
                progress: widget.testState == TestRunState.running ? widget.animationProgress : 1.0,
                color: widget.testResult?.isPass ?? true ? const Color(0xFF38BDF8) : const Color(0xFFEF4444),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter rendering the combined 3D Virtual Lab Room & Testing Bench
class _VirtualLabRoomPainter extends CustomPainter {
  final UserPipeInput input;
  final TestType activeTest;
  final TestRunState testState;
  final double progress;
  final bool isDark;

  _VirtualLabRoomPainter({
    required this.input,
    required this.activeTest,
    required this.testState,
    required this.progress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Background Documentation Wall & Floor Perspective
    _drawLabRoomPerspective(canvas, w, h);

    // 2. Live Telemetry & Graph Monitors on Back Wall (Replacing empty boxes)
    _drawLiveGraphWallMonitors(canvas, w, h);

    // 3. Heavy Steel Hydraulic Test Bench Table
    _drawHeavyTestBench(canvas, w, h);

    // 4. Test-Specific 3D Apparatus & Animations
    switch (activeTest) {
      case TestType.hydrostatic:
        _drawHydrostaticApparatus(canvas, w, h);
        break;
      case TestType.tensile:
        _drawTensileUtmApparatus(canvas, w, h);
        break;
      case TestType.impact:
        _drawImpactDropTower(canvas, w, h);
        break;
      case TestType.vicatOit:
        _drawThermalOvenBath(canvas, w, h);
        break;
      case TestType.densityMfrRing:
        _drawRingStiffnessPlates(canvas, w, h);
        break;
      case TestType.installationMistake:
        _drawInstallationBrackets(canvas, w, h);
        break;
      case TestType.chemicalHotWater:
        _drawChemicalEffluentBath(canvas, w, h);
        break;
      case TestType.dualBenchCompare:
        _drawDualBenchApparatus(canvas, w, h);
        break;
      case TestType.flowHydraulics:
      case TestType.jointLeak:
      case TestType.acoustic:
        _drawHydrostaticApparatus(canvas, w, h);
        break;
    }

    // 5. 3D Pipe Specimen Mounted on Bench
    _draw3dPipeSpecimen(canvas, w, h);
  }

  void _drawLabRoomPerspective(Canvas canvas, double w, double h) {
    // Wall Background
    final wallPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF090D16), Color(0xFF131D31)],
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.58));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.58), wallPaint);

    // Floor Perspective (Industrial Epoxy Tiled Grid)
    final floorPath = Path()
      ..moveTo(0, h * 0.58)
      ..lineTo(w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final floorPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A2338), Color(0xFF0F172A)],
      ).createShader(Rect.fromLTWH(0, h * 0.58, w, h * 0.42));
    canvas.drawPath(floorPath, floorPaint);

    // Floor Grid Lines
    final gridPaint = Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.25)
      ..strokeWidth = 1.0;

    for (int i = 0; i <= 10; i++) {
      final double xTop = (w / 10) * i;
      final double xBottom = (w / 8) * (i - 1);
      canvas.drawLine(Offset(xTop, h * 0.58), Offset(xBottom, h), gridPaint);
    }
    for (int j = 1; j <= 5; j++) {
      final double y = h * 0.58 + (h * 0.42) * (j / 5.0);
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }
  }

  void _drawLiveGraphWallMonitors(Canvas canvas, double w, double h) {
    // 3 Monitors on the back wall positioned above the test bench with zero blank space
    const double boxY = 32.0;
    final double benchTopY = h * 0.58;
    final double boxHeight = (benchTopY - boxY - 10.0).clamp(160.0, 240.0);
    final double boxWidth = (w - 32.0) / 3.0;

    final rect1 = Rect.fromLTWH(8.0, boxY, boxWidth, boxHeight);
    final rect2 = Rect.fromLTWH(8.0 + boxWidth + 8.0, boxY, boxWidth, boxHeight);
    final rect3 = Rect.fromLTWH(8.0 + (boxWidth + 8.0) * 2, boxY, boxWidth, boxHeight);

    // Compute active physical numbers for the live curves
    final double od = input.outerDiameter;
    final double t = input.wallThickness;
    final bool isH = input.material == PipeMaterial.pp && input.materialType.contains('PP-H');
    final double reqSigma = isH
        ? 6.0
        : (input.material == PipeMaterial.pp ? 4.2 : (input.material == PipeMaterial.pvc ? 10.0 : 5.4));
    // Live user applied pressure target
    final double pTargetBar = input.appliedPressureBar;
    final double stdPressureLimit = input.standardLimitPressureBar;
    final bool isBursting = input.appliedPressureBar > input.failurePointPressureBar;

    // Simulation dynamic progress factor
    final double testProg = (testState == TestRunState.running)
        ? progress
        : (testState == TestRunState.passed ? 1.0 : (testState == TestRunState.failed ? 0.7 : 0.0));

    // Dynamic Pressure & Stress for Hydrostatic Test:
    // Strictly linked: curSigma is ALWAYS computed directly from curP via formula:
    // Hoop Stress σ = P × (OD - t) / (2 × t)
    double curP = 0.0;
    if (testProg > 0) {
      if (testProg < 0.35) {
        curP = pTargetBar * (testProg / 0.35);
      } else {
        final ripple = math.sin(testProg * 35) * 0.005 * pTargetBar;
        curP = ((testState == TestRunState.failed || isBursting) && testProg > 0.6) ? 0.0 : pTargetBar + ripple;
      }
    }
    // Pure physics calculation directly from measured pressure P:
    // For OD 110 mm, t 3.4 mm and P = 2.64 bar:
    // σ = (0.264 MPa × 106.6 mm) / 6.8 mm = 4.14 MPa!
    final double curSigma = (curP * 0.1 * (od - t)) / (2.0 * t);

    // Build synchronized time-series data for both monitors:
    // Pressure P (bar) on Monitor 1 and Hoop Stress σ (MPa) on Monitor 2 are strictly linked at every point
    final List<double> pCurvePoints = [];
    final List<double> sigmaCurvePoints = [];
    const int numSteps = 40;
    for (int i = 0; i <= numSteps; i++) {
      final double tNorm = i / numSteps.toDouble();
      double pStep = 0.0;
      if (tNorm < 0.35) {
        pStep = pTargetBar * (tNorm / 0.35);
      } else {
        final double ripple = math.sin(i * 0.9) * 0.005 * pTargetBar;
        pStep = ((testState == TestRunState.failed || isBursting) && tNorm > 0.6) ? 0.0 : pTargetBar + ripple;
      }
      final double sigmaStep = (pStep * 0.1 * (od - t)) / (2.0 * t);
      pCurvePoints.add(pStep);
      sigmaCurvePoints.add(sigmaStep);
    }

    // Dynamic Load & Strain for Tensile / Deceleration
    final double areaMm2 = math.pi * t * (od - t);
    final double curLoadKn = (reqSigma * 6.0 * areaMm2 / 1000.0) * math.min(1.0, testProg * 1.2);

    // ==========================================
    // 1. MONITOR 1: DECELERATION FORCE & PRESSURE
    // Fixed scale: 20.0 (bar / kN) so Green Line stays safely inside chart
    // ==========================================
    final String mon1Title = activeTest == TestType.hydrostatic
        ? 'DECELERATION FORCE & PRESSURE'
        : 'DECELERATION FORCE (ms)';
    final String mon1Sub = activeTest == TestType.hydrostatic
        ? 'EN 921 • Cl. 10.2 Table 17 • Hydrostatic P vs t'
        : 'EN 744 / ISO 527 • Dynamic Deceleration & Impact';
    final String mon1Readout = activeTest == TestType.hydrostatic
        ? '${curP.toStringAsFixed(2)} bar'
        : (activeTest == TestType.tensile ? '${curLoadKn.toStringAsFixed(1)} kN' : '15.7 kN Peak');
    const double mon1MaxY = 20.0;
    final double mon1Target = activeTest == TestType.hydrostatic ? stdPressureLimit : 12.0;
    final String mon1Unit = activeTest == TestType.hydrostatic ? 'bar' : 'kN';

    _drawMonitorFrame(
      canvas: canvas,
      rect: rect1,
      title: mon1Title,
      subtitle: mon1Sub,
      readout: mon1Readout,
      accentColor: const Color(0xFF38BDF8),
    );
    _drawLiveCurveInMonitor(
      canvas: canvas,
      rect: rect1,
      maxY: mon1MaxY,
      currentProg: testProg,
      strokeColor: isBursting ? const Color(0xFFEF4444) : const Color(0xFF38BDF8),
      isHydrostatic: activeTest == TestType.hydrostatic,
      pTarget: mon1Target,
      xUnit: 's',
      yUnit: mon1Unit,
      customPoints: activeTest == TestType.hydrostatic ? pCurvePoints : null,
    );

    // ==========================================
    // 2. MONITOR 2: DENSITY & VICAT
    // Fixed scale: 16.0 MPa (Hydrostatic Hoop) or 160.0 °C (Vicat Softening)
    // Green Line stays strictly at 50%-62.5% height, never cut off
    // ==========================================
    final bool isHydroActive = activeTest == TestType.hydrostatic;
    final String mon2Title = 'DENSITY & VICAT';
    final String mon2Sub = isHydroActive
        ? 'σ = P×(OD-t)/(2t) • Vicat ≥ ${input.material == PipeMaterial.pvc ? "80" : "130"}°C'
        : 'ISO 1183 (Density) • ISO 306 / IS 4985 (Vicat)';
    final String mon2Readout = isHydroActive
        ? '${curSigma.toStringAsFixed(2)} MPa • 82.5°C'
        : '${input.density.toStringAsFixed(3)} g/cm³ • ${input.material == PipeMaterial.pvc ? "82.0°C" : "132.0°C"}';

    final double mon2MaxY = isHydroActive ? 16.0 : 160.0;
    final double mon2Target = isHydroActive ? reqSigma : (input.material == PipeMaterial.pvc ? 80.0 : 130.0);
    final String mon2Unit = isHydroActive ? 'MPa' : '°C';

    // Thermal simulation curve for non-hydrostatic tests
    final List<double> vicatCurvePoints = [];
    if (!isHydroActive) {
      for (int i = 0; i <= numSteps; i++) {
        final double tNorm = i / numSteps.toDouble();
        double tempVal = 23.0; // Start at room temperature
        if (tNorm <= 0.7) {
          tempVal = 23.0 + (mon2Target - 23.0 + 2.4) * (tNorm / 0.7);
        } else {
          tempVal = mon2Target + 2.4 + math.sin(i * 0.8) * 0.4;
        }
        vicatCurvePoints.add(tempVal);
      }
    }

    _drawMonitorFrame(
      canvas: canvas,
      rect: rect2,
      title: mon2Title,
      subtitle: mon2Sub,
      readout: mon2Readout,
      accentColor: const Color(0xFF10B981),
      isPrimary: true,
    );
    _drawLiveCurveInMonitor(
      canvas: canvas,
      rect: rect2,
      maxY: mon2MaxY,
      currentProg: testProg,
      strokeColor: const Color(0xFF10B981),
      isHydrostatic: isHydroActive,
      pTarget: mon2Target,
      xUnit: 's',
      yUnit: mon2Unit,
      customPoints: isHydroActive ? sigmaCurvePoints : vicatCurvePoints,
    );

    // ==========================================
    // 3. MONITOR 3: CONFORMITY AUDIT
    // Fixed scale: 120.0% so 100.0% Target Green Line is safely at 83.3% height
    // ==========================================
    final String mon3Title = 'CONFORMITY AUDIT';
    const String mon3Sub = 'BS EN 1451-1 / IS 4985 / ISO 4427';
    final String mon3Readout = testState == TestRunState.passed
        ? '100% PASS • CERTIFIED'
        : (testState == TestRunState.failed
            ? 'FAIL • NON-COMPLIANT'
            : '${(testProg * 100).toInt()}% AUDITED');
    const double mon3MaxY = 120.0;
    const double mon3Target = 100.0;
    const String mon3Unit = '%';

    // Build conformity curve points (rises cleanly from 0% to 100% with progress)
    final List<double> auditCurvePoints = [];
    for (int i = 0; i <= numSteps; i++) {
      final double tNorm = i / numSteps.toDouble();
      double auditVal = 0.0;
      if (tNorm <= 0.6) {
        auditVal = (tNorm / 0.6) * 100.0;
      } else {
        if (testState == TestRunState.failed && tNorm > 0.75) {
          auditVal = 45.0; // Dropped to fail
        } else {
          auditVal = 100.0; // Full 100% compliance plateau
        }
      }
      auditCurvePoints.add(auditVal);
    }

    _drawMonitorFrame(
      canvas: canvas,
      rect: rect3,
      title: mon3Title,
      subtitle: mon3Sub,
      readout: mon3Readout,
      accentColor: const Color(0xFFF59E0B),
    );
    _drawLiveCurveInMonitor(
      canvas: canvas,
      rect: rect3,
      maxY: mon3MaxY,
      currentProg: testProg,
      strokeColor: testState == TestRunState.failed ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
      isHydrostatic: false,
      pTarget: mon3Target,
      xUnit: 's',
      yUnit: mon3Unit,
      customPoints: auditCurvePoints,
    );
  }

  void _drawMonitorFrame({
    required Canvas canvas,
    required Rect rect,
    required String title,
    required String subtitle,
    required String readout,
    required Color accentColor,
    bool isPrimary = false,
  }) {
    // Monitor Outer Bezel (Aluminum / Glass Laboratory Telemetry Frame)
    final bgPaint = Paint()..color = const Color(0xFF0B1322);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), bgPaint);

    final borderPaint = Paint()
      ..color = isPrimary ? accentColor : const Color(0xFF1E293B)
      ..strokeWidth = isPrimary ? 1.5 : 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), borderPaint);

    // Header bar
    final headerRect = Rect.fromLTWH(rect.left, rect.top, rect.width, 36);
    final headerPaint = Paint()..color = const Color(0xFF111C2E);
    canvas.drawRRect(
      RRect.fromRectAndCorners(headerRect, topLeft: const Radius.circular(6), topRight: const Radius.circular(6)),
      headerPaint,
    );

    // Title & Subtitle text via TextPainter
    _drawCanvasText(
      canvas,
      title,
      Offset(rect.left + 10, rect.top + 6),
      fontSize: 8.5,
      color: Colors.white,
      isBold: true,
    );
    _drawCanvasText(
      canvas,
      subtitle,
      Offset(rect.left + 10, rect.top + 19),
      fontSize: 7.5,
      color: const Color(0xFF94A3B8),
    );

    // Digital Telemetry Readout Pill (Top Right)
    final pillRect = Rect.fromLTWH(rect.right - 92, rect.top + 7, 84, 20);
    final pillBg = Paint()..color = accentColor.withValues(alpha: 0.15);
    canvas.drawRRect(RRect.fromRectAndRadius(pillRect, const Radius.circular(4)), pillBg);

    _drawCanvasText(
      canvas,
      readout,
      Offset(rect.right - 88, rect.top + 10),
      fontSize: 8.5,
      color: accentColor,
      isBold: true,
    );
  }

  void _drawLiveCurveInMonitor({
    required Canvas canvas,
    required Rect rect,
    required double maxY,
    required double currentProg,
    required Color strokeColor,
    required bool isHydrostatic,
    required double pTarget,
    required String xUnit,
    required String yUnit,
    bool isThermalStability = false,
    List<double>? customPoints,
  }) {
    final double plotL = rect.left + 30;
    final double plotR = rect.right - 10;
    final double plotT = rect.top + 40;
    final double plotB = rect.bottom - 22;
    final double plotW = plotR - plotL;
    final double plotH = plotB - plotT;

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1.0;

    for (int g = 0; g <= 4; g++) {
      final double y = plotT + plotH * (g / 4.0);
      canvas.drawLine(Offset(plotL, y), Offset(plotR, y), gridPaint);
      final double val = maxY * (1.0 - g / 4.0);
      final String valStr = val >= 10 ? val.toStringAsFixed(0) : val.toStringAsFixed(1);
      _drawCanvasText(canvas, valStr, Offset(plotL - 26, y - 4), fontSize: 7, color: const Color(0xFF94A3B8));
    }
    for (int g = 0; g <= 5; g++) {
      final double x = plotL + plotW * (g / 5.0);
      canvas.drawLine(Offset(x, plotT), Offset(x, plotB), gridPaint);
    }

    // Axes
    final axisPaint = Paint()
      ..color = const Color(0xFF475569)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(plotL, plotT), Offset(plotL, plotB), axisPaint);
    canvas.drawLine(Offset(plotL, plotB), Offset(plotR, plotB), axisPaint);

    // Y-Axis Unit Tag (Top-left of chart)
    _drawCanvasText(canvas, '[$yUnit]', Offset(plotL - 26, plotT - 13), fontSize: 7.5, color: const Color(0xFF38BDF8), isBold: true);

    // X-Axis Labels & Unit
    _drawCanvasText(canvas, '0$xUnit', Offset(plotL, plotB + 5), fontSize: 7, color: const Color(0xFF94A3B8));
    _drawCanvasText(canvas, '5$xUnit', Offset(plotL + plotW * 0.5 - 6, plotB + 5), fontSize: 7, color: const Color(0xFF94A3B8));
    _drawCanvasText(canvas, '10$xUnit', Offset(plotR - 18, plotB + 5), fontSize: 7, color: const Color(0xFF94A3B8));
    _drawCanvasText(canvas, 'TIME ($xUnit)', Offset(plotL + plotW * 0.5 - 16, plotB + 14), fontSize: 6.5, color: const Color(0xFF64748B), isBold: true);

    // Target Standard Guideline Green Line (strictly clamped inside chart, never goes outside)
    final double targetY = (plotB - (pTarget / maxY) * plotH).clamp(plotT + 5.0, plotB - 5.0);
    final targetLinePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 1.4;
    for (double dx = plotL; dx < plotR - 44; dx += 6) {
      canvas.drawLine(Offset(dx, targetY), Offset(math.min(plotR - 44, dx + 3), targetY), targetLinePaint);
    }
    _drawCanvasText(
      canvas,
      'STD: ${pTarget >= 10 ? pTarget.toStringAsFixed(0) : pTarget.toStringAsFixed(1)}$yUnit',
      Offset(plotR - 42, targetY - 4),
      fontSize: 6.5,
      color: const Color(0xFF10B981),
      isBold: true,
    );

    // Build the dynamic curve
    final path = Path();
    final fillPath = Path();

    final int maxSteps = 40;
    final int activeSteps = (maxSteps * currentProg).clamp(0, maxSteps).toInt();

    if (activeSteps > 0) {
      for (int i = 0; i <= activeSteps; i++) {
        final double tNorm = i / maxSteps.toDouble();
        final double x = plotL + tNorm * plotW;
        double yVal;

        if (customPoints != null && customPoints.isNotEmpty) {
          final int idx = math.min(i, customPoints.length - 1);
          yVal = customPoints[idx];
        } else if (isThermalStability) {
          final double ripple = math.sin(i * 1.2) * 0.8;
          yVal = pTarget + (tNorm > 0 ? ripple : 0.0);
        } else if (isHydrostatic) {
          if (tNorm < 0.35) {
            yVal = pTarget * (tNorm / 0.35);
          } else {
            final double ripple = math.sin(i * 0.9) * 0.03 * pTarget;
            yVal = (testState == TestRunState.failed && tNorm > 0.6) ? 0.0 : pTarget + ripple;
          }
        } else {
          if (tNorm < 0.4) {
            yVal = pTarget * (tNorm / 0.4);
          } else {
            yVal = pTarget * 0.96;
          }
        }

        // Strictly clamped so curve never exceeds graph boundaries
        final double y = (plotB - (yVal / maxY) * plotH).clamp(plotT + 2.0, plotB);

        if (i == 0) {
          path.moveTo(x, y);
          fillPath.moveTo(x, plotB);
          fillPath.lineTo(x, y);
        } else {
          path.lineTo(x, y);
          fillPath.lineTo(x, y);
        }

        // Draw pulsing leading dot at current front
        if (i == activeSteps && currentProg > 0 && currentProg < 1.0) {
          final dotGlow = Paint()..color = strokeColor.withValues(alpha: 0.4);
          canvas.drawCircle(Offset(x, y), 5.5, dotGlow);
          final dotCore = Paint()..color = strokeColor;
          canvas.drawCircle(Offset(x, y), 3.0, dotCore);
        }
      }

      // Shaded area under curve
      final lastX = plotL + (activeSteps / maxSteps.toDouble()) * plotW;
      fillPath.lineTo(lastX, plotB);
      fillPath.close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [strokeColor.withValues(alpha: 0.22), strokeColor.withValues(alpha: 0.02)],
        ).createShader(Rect.fromLTWH(plotL, plotT, plotW, plotH));
      canvas.drawPath(fillPath, areaPaint);

      // Stroke curve
      final curvePaint = Paint()
        ..color = strokeColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, curvePaint);
    }
  }

  void _drawCanvasText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double fontSize,
    required Color color,
    bool isBold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          fontFamily: 'sans-serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, offset);
  }

  void _drawHeavyTestBench(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double benchWidth = w * 0.74;
    final double benchLeft = w * 0.13;
    final double benchHeight = h * 0.24;

    // Heavy Table Bed (Isometric block)
    final topRect = Rect.fromLTWH(benchLeft, benchTopY, benchWidth, 22);
    final topPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF334155), Color(0xFF1E293B)],
      ).createShader(topRect);
    canvas.drawRRect(RRect.fromRectAndRadius(topRect, const Radius.circular(4)), topPaint);

    // Front Skirt
    final skirtRect = Rect.fromLTWH(benchLeft, benchTopY + 22, benchWidth, benchHeight);
    final skirtPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
      ).createShader(skirtRect);
    canvas.drawRect(skirtRect, skirtPaint);

    // Bench T-Slots / Fixture Tracks
    final slotPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(benchLeft + 20, benchTopY + 8), Offset(benchLeft + benchWidth - 20, benchTopY + 8), slotPaint);
    canvas.drawLine(Offset(benchLeft + 20, benchTopY + 15), Offset(benchLeft + benchWidth - 20, benchTopY + 15), slotPaint);

    // Heavy Support Legs
    final legPaint = Paint()..color = const Color(0xFF090D16);
    canvas.drawRect(Rect.fromLTWH(benchLeft + 15, benchTopY + 22, 28, benchHeight), legPaint);
    canvas.drawRect(Rect.fromLTWH(benchLeft + benchWidth - 43, benchTopY + 22, 28, benchHeight), legPaint);
  }

  void _draw3dPipeSpecimen(Canvas canvas, double w, double h) {
    // If in Dual Bench Compare mode, delegate to side-by-side comparator
    if (activeTest == TestType.dualBenchCompare || input.dualBenchActive) {
      _drawDualBenchComparativePipes(canvas, w, h);
      return;
    }

    final double benchTopY = h * 0.58;
    // Feature 4: Visual elongation scaling by Delta L (max visual +5% to avoid breaking scene)
    final double elongationScale = 1.0 + (math.min(0.05, (input.thermalElongationMm / 32.4) * 0.05));
    final double pipeWidth = (w * 0.44) * elongationScale;
    final double pipeX = w * 0.28;
    final double pipeDiameterPx = 28.0 + (input.dnSize / 160.0) * 26.0;
    
    // Dynamic slope tilt: 0.5% to 5.0% gradient
    final double slopeAngleRad = (input.slopePercent - 1.5) * 0.015;
    final double tiltDy = pipeWidth * slopeAngleRad;

    // Dynamic support spacing catenary sag:
    final double sagDy = input.supportSpacingM > 1.2 ? math.min(28.0, (input.calculatedCatenarySagMm / 5.0) * 8.0) : 0.0;
    final double pipeY = benchTopY - pipeDiameterPx - 8.0;
    final failure = input.activeFailureMode;

    // FEATURE 2 - B) EXPLODED VIEW (Layer Peel-off)
    if (input.showExplodedView) {
      _drawExplodedViewLayers(canvas, pipeX, pipeY, pipeWidth, pipeDiameterPx, tiltDy);
      _drawFloatingBenchAlerts(canvas, pipeX, pipeY, pipeWidth, failure);
      return;
    }

    // FEATURE 2 - A) 50% CUTAWAY VIEW (Half-Cut Pipe)
    if (input.showCutaway) {
      _drawSocketAndRubberRing(canvas, pipeX, pipeY, pipeDiameterPx, tiltDy);
      _draw50PercentCutawayPipe(canvas, pipeX, pipeY, pipeWidth, pipeDiameterPx, tiltDy);
      _drawFailureGraphics(canvas, pipeX, pipeY, pipeWidth, pipeDiameterPx, tiltDy, failure);
      _drawFloatingBenchAlerts(canvas, pipeX, pipeY, pipeWidth, failure);
      return;
    }

    // NORMAL VIEW:
    // Specimen Material Base Colors
    Color pipeColorTop;
    Color pipeColorMid;
    Color pipeColorBase;

    switch (input.material) {
      case PipeMaterial.pp:
        pipeColorTop = const Color(0xFF38BDF8);
        pipeColorMid = const Color(0xFF0284C7);
        pipeColorBase = const Color(0xFF0369A1);
        break;
      case PipeMaterial.pvc:
        pipeColorTop = const Color(0xFFE2E8F0);
        pipeColorMid = const Color(0xFF94A3B8);
        pipeColorBase = const Color(0xFF64748B);
        break;
      case PipeMaterial.hdpe:
        pipeColorTop = const Color(0xFF334155);
        pipeColorMid = const Color(0xFF0F172A);
        pipeColorBase = const Color(0xFF020617);
        break;
    }

    // Chemical Attack surface discoloration / fading
    if (input.isChemicalAttack) {
      pipeColorTop = Color.lerp(pipeColorTop, const Color(0xFFFDE68A), 0.65)!;
      pipeColorMid = Color.lerp(pipeColorMid, const Color(0xFFD97706), 0.70)!;
      pipeColorBase = Color.lerp(pipeColorBase, const Color(0xFF78350F), 0.75)!;
    }

    // 1. DRAW INTEGRAL SOCKET WITH EPDM RUBBER RING
    _drawSocketAndRubberRing(canvas, pipeX, pipeY, pipeDiameterPx, tiltDy);

    // 2. MAIN 3D PIPE BODY WITH SLOPE TILT, CATENARY SAG & THERMAL BUCKLING
    final pipeRect = Rect.fromLTWH(pipeX, pipeY, pipeWidth, pipeDiameterPx);
    final pipePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [pipeColorTop, pipeColorMid, pipeColorBase],
      ).createShader(pipeRect);

    final bool isSagging = sagDy > 0 || failure == PipeFailureMode.melt || failure == PipeFailureMode.excessiveSag || (activeTest == TestType.vicatOit && testState == TestRunState.failed);
    final bool isBuckled = failure == PipeFailureMode.thermalBuckling || input.hasThermalBuckling;

    if (isBuckled) {
      // FEATURE 4: Thermal Buckling S-curve / bowed distortion
      final double buckleAmp = 18.0;
      final bucklePath = Path();
      bucklePath.moveTo(pipeX, pipeY);
      bucklePath.quadraticBezierTo(pipeX + pipeWidth * 0.5, pipeY - buckleAmp, pipeX + pipeWidth, pipeY + tiltDy);
      bucklePath.lineTo(pipeX + pipeWidth, pipeY + pipeDiameterPx + tiltDy);
      bucklePath.quadraticBezierTo(pipeX + pipeWidth * 0.5, pipeY + pipeDiameterPx - buckleAmp, pipeX, pipeY + pipeDiameterPx);
      bucklePath.close();

      final buckleShader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFFEF4444), const Color(0xFFDC2626), const Color(0xFF7F1D1D)],
      ).createShader(pipeRect);
      canvas.drawPath(bucklePath, Paint()..shader = buckleShader);

      // Red thermal stress rings around buckled section
      final stressPaint = Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.8)..strokeWidth = 2.0..style = PaintingStyle.stroke;
      canvas.drawCircle(Offset(pipeX + pipeWidth * 0.5, pipeY + pipeDiameterPx * 0.5 - buckleAmp * 0.5), 14.0, stressPaint);
    } else if (isSagging) {
      final double totalSag = math.max(sagDy, 18.0);
      final sagPath = Path();
      sagPath.moveTo(pipeX, pipeY);
      sagPath.quadraticBezierTo(pipeX + pipeWidth * 0.5, pipeY + totalSag, pipeX + pipeWidth, pipeY + tiltDy);
      sagPath.lineTo(pipeX + pipeWidth, pipeY + pipeDiameterPx + tiltDy + totalSag * 0.4);
      sagPath.quadraticBezierTo(pipeX + pipeWidth * 0.5, pipeY + pipeDiameterPx + totalSag + 8.0, pipeX, pipeY + pipeDiameterPx);
      sagPath.close();

      final sagShader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: failure == PipeFailureMode.melt
            ? [const Color(0xFFFDE047), const Color(0xFFF59E0B), const Color(0xFFB45309)]
            : [pipeColorTop, pipeColorMid, pipeColorBase],
      ).createShader(pipeRect);
      canvas.drawPath(sagPath, Paint()..shader = sagShader);
    } else {
      final bodyPath = Path()
        ..moveTo(pipeX, pipeY)
        ..lineTo(pipeX + pipeWidth, pipeY + tiltDy)
        ..lineTo(pipeX + pipeWidth, pipeY + pipeDiameterPx + tiltDy)
        ..lineTo(pipeX, pipeY + pipeDiameterPx)
        ..close();
      canvas.drawPath(bodyPath, pipePaint);
    }

    // 4. REAL WATER FLOW SIMULATION (Animated Bubbles, Turbulence, Gradient Dynamics)
    _drawRealWaterFlow(canvas, pipeX, pipeY, pipeWidth, pipeDiameterPx, tiltDy);

    // 5. PHYSICAL FAILURE ANIMATIONS (Burst, Crack, Joint Leak, Chemical Softening)
    _drawFailureGraphics(canvas, pipeX, pipeY, pipeWidth, pipeDiameterPx, tiltDy, failure);

    // 6. FLOATING HUD ALERT BANNERS
    _drawFloatingBenchAlerts(canvas, pipeX, pipeY, pipeWidth, failure);
  }

  /// FEATURE 2 - B: Exploded View (Layer Peel-off)
  void _drawExplodedViewLayers(Canvas canvas, double px, double py, double pw, double diam, double tiltDy) {
    if (input.material != PipeMaterial.pp) {
      // Single Layer / Mono-layer for PVC and HDPE - DO NOT show fake 3 layers!
      final monoRect = Rect.fromLTWH(px, py, pw, diam);
      final monoColor = input.material == PipeMaterial.pvc ? const Color(0xFF94A3B8) : const Color(0xFF1E293B);
      canvas.drawRRect(
        RRect.fromRectAndRadius(monoRect, const Radius.circular(4)),
        Paint()..color = monoColor,
      );
      _drawCanvasText(
        canvas,
        'Single Layer - No 3-Layer System (${input.material.code} Mono-wall t=${input.wallThickness.toStringAsFixed(1)} mm)',
        Offset(px + pw * 0.15, py + diam * 0.35),
        fontSize: 9.5,
        color: Colors.white,
        isBold: true,
      );
      return;
    }

    final double pct = (input.explodeDistancePct / 100.0).clamp(0.0, 1.0);
    final double offsetDy = 18.0 + pct * 28.0;
    final double layerH = diam * 0.36;

    // Dotted vertical projection guide lines connecting the separated layers
    final guidePaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    
    final leftX = px + 10;
    final rightX = px + pw - 10;
    for (double y = py - offsetDy; y <= py + diam + offsetDy; y += 4.0) {
      canvas.drawLine(Offset(leftX, y), Offset(leftX, y + 2), guidePaint);
      canvas.drawLine(Offset(rightX, y), Offset(rightX, y + 2), guidePaint);
    }

    // 1. OUTER LAYER - PP - Dark Grey Blue - "Outer PP - Protection"
    final outerY = py - offsetDy;
    final outerRect = Rect.fromLTWH(px, outerY, pw, layerH);
    final outerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF475569), Color(0xFF334155), Color(0xFF1E293B)],
      ).createShader(outerRect);
    canvas.drawRRect(RRect.fromRectAndRadius(outerRect, const Radius.circular(3)), outerPaint);
    _drawCanvasText(
      canvas,
      'Outer PP - Protection (${input.effectiveOuterLayerThicknessMm.toStringAsFixed(1)} mm)',
      Offset(px + 12, outerY - 11),
      fontSize: 8.5,
      color: const Color(0xFF38BDF8),
      isBold: true,
    );

    // 2. MIDDLE LAYER - PP-MD Heavy Mineral - Light Grey - "Middle PP-MD - Sound + Stiffness"
    final midY = py + (diam - layerH * 1.2) * 0.5;
    final midRect = Rect.fromLTWH(px, midY, pw, layerH * 1.2);
    final midPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCBD5E1), Color(0xFF94A3B8), Color(0xFF64748B)],
      ).createShader(midRect);
    canvas.drawRRect(RRect.fromRectAndRadius(midRect, const Radius.circular(3)), midPaint);

    // Dense mineral matrix speckles inside middle layer
    final grainPaint = Paint()..color = const Color(0xFF334155).withValues(alpha: 0.6);
    for (double gx = px + 8; gx < px + pw - 8; gx += 12) {
      canvas.drawCircle(Offset(gx, midY + layerH * 0.4), 1.2, grainPaint);
      canvas.drawCircle(Offset(gx + 6, midY + layerH * 0.8), 1.0, grainPaint);
    }
    _drawCanvasText(
      canvas,
      'Middle PP-MD - Sound + Stiffness (${input.effectiveMiddleLayerThicknessMm.toStringAsFixed(1)} mm)',
      Offset(px + 12, midY + layerH * 0.35),
      fontSize: 8.5,
      color: const Color(0xFF0F172A),
      isBold: true,
    );

    // 3. INNER LAYER - PP - White / Light Blue - "Inner - Abrasion Resistant + Smooth Flow"
    final innerY = py + diam + offsetDy - layerH;
    final innerRect = Rect.fromLTWH(px, innerY, pw, layerH);
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9), Color(0xFFE0F2FE)],
      ).createShader(innerRect);
    canvas.drawRRect(RRect.fromRectAndRadius(innerRect, const Radius.circular(3)), innerPaint);
    _drawCanvasText(
      canvas,
      'Inner - Abrasion Resistant + Smooth Flow (${input.effectiveInnerLayerThicknessMm.toStringAsFixed(1)} mm)',
      Offset(px + 12, innerY + layerH + 2),
      fontSize: 8.5,
      color: const Color(0xFF10B981),
      isBold: true,
    );
  }

  /// FEATURE 2 - A: 50% Cutaway View (Half-Cut Pipe)
  void _draw50PercentCutawayPipe(Canvas canvas, double px, double py, double pw, double diam, double tiltDy) {
    // 50% length-wise cut: Top half removed, bottom half forms trough
    final double troughY = py + diam * 0.5;
    final double troughH = diam * 0.5;

    // Outer trough backing
    final outerTrough = Rect.fromLTWH(px, troughY, pw, troughH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerTrough, const Radius.circular(4)),
      Paint()..color = const Color(0xFF1E293B),
    );

    // Inner smooth bore surface in light grey
    final innerBoreRect = Rect.fromLTWH(px + 2, troughY + 3, pw - 4, troughH - 5);
    final innerBorePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
      ).createShader(innerBoreRect);
    canvas.drawRRect(RRect.fromRectAndRadius(innerBoreRect, const Radius.circular(3)), innerBorePaint);

    // Flowing blue water particles (max 50 particles) + small white bubbles
    final waterPaint = Paint()..color = const Color(0xFF0284C7).withValues(alpha: 0.65);
    final waterStream = Rect.fromLTWH(px + 4, troughY + 5, pw - 8, troughH - 9);
    canvas.drawRect(waterStream, waterPaint);

    final particlePaint = Paint()..color = const Color(0xFFE0F2FE);
    final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.90);

    for (int i = 0; i < 35; i++) { // Max 50 particles
      final double partX = px + 6 + ((i * 18.0 + progress * pw) % (pw - 12));
      final double partY = troughY + 8 + (math.sin(i * 1.5 + progress * 6.28) * 3.0);
      canvas.drawCircle(Offset(partX, partY), i % 3 == 0 ? 1.8 : 1.2, particlePaint);
      if (i % 4 == 0) {
        canvas.drawCircle(Offset(partX + 3, partY - 2), 1.0, bubblePaint);
      }
    }

    // Label inside: "Smooth Inner Bore - Low Friction"
    _drawCanvasText(
      canvas,
      'Smooth Inner Bore - Low Friction',
      Offset(px + pw * 0.28, troughY - 14),
      fontSize: 9.0,
      color: const Color(0xFF38BDF8),
      isBold: true,
    );

    // Draw multi-layer wall rims on the cut edges (Outer PP, Middle PP-MD, Inner PP)
    if (input.isThreeLayer && input.material == PipeMaterial.pp) {
      final double rimT = math.max(4.0, (input.wallThickness / 6.0) * 8.0);
      // Top cut lip
      canvas.drawRect(Rect.fromLTWH(px, troughY - 1, pw, rimT * 0.25), Paint()..color = const Color(0xFF334155)); // Outer
      canvas.drawRect(Rect.fromLTWH(px, troughY - 1 + rimT * 0.25, pw, rimT * 0.50), Paint()..color = const Color(0xFF94A3B8)); // Middle PP-MD
      canvas.drawRect(Rect.fromLTWH(px, troughY - 1 + rimT * 0.75, pw, rimT * 0.25), Paint()..color = const Color(0xFFF8FAFC)); // Inner
    }
  }

  /// Draws the Integral Bell Socket mouth and embedded EPDM Rubber Sealing Ring
  void _drawSocketAndRubberRing(Canvas canvas, double px, double py, double diam, double tiltDy) {
    final double socketW = 28.0;
    final double socketX = px - socketW + 4;
    final double socketDiam = diam + 12.0;
    final double socketY = py - 6.0;

    // Angular misalignment deflection
    final double jointAngleRad = (input.jointMisalignmentDeg / 180.0) * math.pi;
    canvas.save();
    canvas.translate(px, py + diam * 0.5);
    canvas.rotate(-jointAngleRad);
    canvas.translate(-px, -(py + diam * 0.5));

    // Outer Socket Bell
    final socketRect = Rect.fromLTWH(socketX, socketY, socketW, socketDiam);
    final socketPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF475569), const Color(0xFF1E293B), const Color(0xFF0F172A)],
      ).createShader(socketRect);
    canvas.drawRRect(RRect.fromRectAndRadius(socketRect, const Radius.circular(5)), socketPaint);

    // Tapered Lead-In Chamfer
    final chamferPaint = Paint()..color = const Color(0xFF64748B);
    canvas.drawRect(Rect.fromLTWH(socketX, socketY + 2, 4, socketDiam - 4), chamferPaint);

    // Internal Seal Groove & High-Contrast Black EPDM Rubber Gasket Ring
    final double grooveX = socketX + socketW * 0.52;
    final grooveRect = Rect.fromLTWH(grooveX - 3.5, socketY + 3.0, 7.0, socketDiam - 6.0);
    final groovePaint = Paint()..color = const Color(0xFF090D16);
    canvas.drawRect(grooveRect, groovePaint);

    // EPDM Rubber Ring (Torus Cross Section)
    final rubberRingPaint = Paint()..color = const Color(0xFF1E293B);
    final rubberLipPaint = Paint()..color = const Color(0xFF020617);
    canvas.drawOval(Rect.fromLTWH(grooveX - 2.5, socketY + 4.0, 5.0, 8.0), rubberRingPaint);
    canvas.drawOval(Rect.fromLTWH(grooveX - 2.5, socketY + socketDiam - 12.0, 5.0, 8.0), rubberRingPaint);
    canvas.drawCircle(Offset(grooveX, socketY + 8.0), 2.5, rubberLipPaint);
    canvas.drawCircle(Offset(grooveX, socketY + socketDiam - 8.0), 2.5, rubberLipPaint);

    // Joint Clamping Collar
    final collarPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(socketX + 2, socketY, socketW - 4, socketDiam), const Radius.circular(4)), collarPaint);

    // Socket Callout Text
    _drawCanvasText(canvas, 'EPDM RING', Offset(socketX - 8, socketY - 14), fontSize: 7.5, color: const Color(0xFF38BDF8), isBold: true);

    canvas.restore();

    // If joint is misaligned or leaking, draw active water weeping / spray at the joint seam!
    if (input.isJointLeaking) {
      final leakX = px - 2;
      final leakY = py + diam * 0.70;
      final dripPaint = Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < 4; i++) {
        final double dropY = leakY + (progress * 24.0 + i * 8.0) % 36.0;
        canvas.drawCircle(Offset(leakX - 4 + i * 3, dropY), 2.5, dripPaint);
      }
      // Spray jet
      final sprayPath = Path()
        ..moveTo(leakX, leakY)
        ..lineTo(leakX - 16, leakY + 18)
        ..lineTo(leakX - 8, leakY + 28);
      canvas.drawPath(sprayPath, Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.75)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    }
  }

  /// Draws 3-Layer Cross-Section Cutaway showing Outer, Middle PP-MD, and Inner White Bore
  void _draw3LayerCutawayWall(Canvas canvas, double px, double py, double pw, double diam, double tiltDy) {
    final double cutX = px + pw * 0.40;
    final double cutW = pw * 0.55;
    final double cutY = py + 2.0;
    final double wallPx = math.max(6.0, (input.wallThickness / 6.0) * 12.0);

    // Layer Thickness Proportions: Outer 20%, Middle 60%, Inner 20%
    final double outerT = wallPx * 0.22;
    final double midT = wallPx * 0.56;
    final double innerT = wallPx * 0.22;

    // Cutaway Window Background
    final cutRect = Rect.fromLTWH(cutX, cutY, cutW, diam - 4.0);
    final cutBg = Paint()..color = const Color(0xFF090D16).withValues(alpha: 0.92);
    canvas.drawRRect(RRect.fromRectAndRadius(cutRect, const Radius.circular(3)), cutBg);

    // LAYER 1: OUTER PROTECTIVE LAYER (Polypropylene Copolymer, Blue/Slate)
    final outerPath = Path()
      ..moveTo(cutX, cutY)
      ..lineTo(cutX + cutW, cutY + tiltDy)
      ..lineTo(cutX + cutW, cutY + outerT + tiltDy)
      ..lineTo(cutX, cutY + outerT)
      ..close();
    final outerPaint = Paint()..color = const Color(0xFF0284C7);
    canvas.drawPath(outerPath, outerPaint);

    // LAYER 2: MIDDLE PP-MD LAYER (Heavy Mineral Sound Damping Core, Charcoal with Mineral Texture)
    final midPath = Path()
      ..moveTo(cutX, cutY + outerT)
      ..lineTo(cutX + cutW, cutY + outerT + tiltDy)
      ..lineTo(cutX + cutW, cutY + outerT + midT + tiltDy)
      ..lineTo(cutX, cutY + outerT + midT)
      ..close();
    final midPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawPath(midPath, midPaint);

    // Dense Mineral Matrix Speckles / Grain inside Middle Layer
    final mineralGrain = Paint()..color = const Color(0xFF94A3B8).withValues(alpha: 0.65)..strokeWidth = 1.0;
    for (double gx = cutX + 6; gx < cutX + cutW - 6; gx += 8.0) {
      canvas.drawCircle(Offset(gx, cutY + outerT + midT * 0.35), 1.0, mineralGrain);
      canvas.drawCircle(Offset(gx + 4, cutY + outerT + midT * 0.70), 1.2, mineralGrain);
    }

    // LAYER 3: INNER HYDRAULIC LAYER (Ultra-Smooth Bright Pearl White PP Bore)
    final innerPath = Path()
      ..moveTo(cutX, cutY + outerT + midT)
      ..lineTo(cutX + cutW, cutY + outerT + midT + tiltDy)
      ..lineTo(cutX + cutW, cutY + wallPx + tiltDy)
      ..lineTo(cutX, cutY + wallPx)
      ..close();
    final innerPaint = Paint()..color = const Color(0xFFF8FAFC);
    canvas.drawPath(innerPath, innerPaint);

    // Also draw bottom mirrored 3-layer sandwich
    final double bottomWallY = cutY + diam - 4.0 - wallPx;
    // Bottom Inner White
    canvas.drawRect(Rect.fromLTWH(cutX, bottomWallY, cutW, innerT), innerPaint);
    // Bottom Middle Mineral
    canvas.drawRect(Rect.fromLTWH(cutX, bottomWallY + innerT, cutW, midT), midPaint);
    // Bottom Outer Blue
    canvas.drawRect(Rect.fromLTWH(cutX, bottomWallY + innerT + midT, cutW, outerT), outerPaint);

    // Cross-Section Technical Caliper Bracket & HUD Label
    final bracketPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(cutX + 10, cutY - 4), Offset(cutX + 10, cutY + wallPx + 2), bracketPaint);
    canvas.drawLine(Offset(cutX + 6, cutY - 4), Offset(cutX + 14, cutY - 4), bracketPaint);
    canvas.drawLine(Offset(cutX + 6, cutY + wallPx + 2), Offset(cutX + 14, cutY + wallPx + 2), bracketPaint);

    _drawCanvasText(
      canvas,
      '3-LAYER CO-EX: Outer ${input.effectiveOuterLayerThicknessMm.toStringAsFixed(1)}mm • Middle PP-MD ${input.effectiveMiddleLayerThicknessMm.toStringAsFixed(1)}mm • Inner ${input.effectiveInnerLayerThicknessMm.toStringAsFixed(1)}mm',
      Offset(cutX + 18, cutY - 14),
      fontSize: 8.0,
      color: const Color(0xFF38BDF8),
      isBold: true,
    );
  }

  /// Draws Real Water Flow with Moving Bubbles, Turbulence Crests, and Slope Dynamics
  void _drawRealWaterFlow(Canvas canvas, double px, double py, double pw, double diam, double tiltDy) {
    final double waterX = px + (input.showCutaway ? pw * 0.40 : 10.0);
    final double waterW = input.showCutaway ? pw * 0.55 : pw - 20.0;
    final double wallPx = math.max(6.0, (input.wallThickness / 6.0) * 12.0);
    final double waterY = py + wallPx + (diam - 2 * wallPx) * 0.40;
    final double waterH = (diam - 2 * wallPx) * 0.55;

    // Fluid Body (Blue Transparent Water Stream)
    final waterRect = Rect.fromLTWH(waterX, waterY, waterW, waterH);
    final waterPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: input.isSlopeTooLow
            ? [const Color(0xFF1E3A5F).withValues(alpha: 0.85), const Color(0xFF0F172A).withValues(alpha: 0.95)]
            : [const Color(0xFF38BDF8).withValues(alpha: 0.75), const Color(0xFF0284C7).withValues(alpha: 0.85)],
      ).createShader(waterRect);

    final waterPath = Path()
      ..moveTo(waterX, waterY)
      ..lineTo(waterX + waterW, waterY + tiltDy)
      ..lineTo(waterX + waterW, waterY + waterH + tiltDy)
      ..lineTo(waterX, waterY + waterH)
      ..close();
    canvas.drawPath(waterPath, waterPaint);

    // IF SLOPE < 1%: WATER STAGNANT / SEDIMENT SETTLING
    if (input.isSlopeTooLow) {
      // Sludge / Sediment particles resting on invert
      final sludgePaint = Paint()..color = const Color(0xFF78350F).withValues(alpha: 0.85);
      for (double sx = waterX + 8; sx < waterX + waterW - 8; sx += 12.0) {
        canvas.drawOval(Rect.fromLTWH(sx, waterY + waterH - 3.5, 9.0, 3.5), sludgePaint);
      }
      _drawCanvasText(canvas, 'WATER STUCK / SLUGGISH (Slope < 1.0%)', Offset(waterX + 15, waterY + waterH * 0.2), fontSize: 7.5, color: const Color(0xFFFCA5A5), isBold: true);
      return;
    }

    // MOVING BUBBLES & ACTIVE PARTICLES
    final bubblePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final bubbleCore = Paint()..color = Colors.white.withValues(alpha: 0.45);

    final double speedFactor = input.calculatedFlowVelocityMps / 0.85;
    for (int b = 0; b < 6; b++) {
      final double bx = waterX + ((progress * speedFactor * 120.0 + b * 24.0) % waterW);
      final double by = waterY + 4.0 + (b % 3) * 3.5;
      final double r = 1.8 + (b % 2) * 1.0;
      canvas.drawCircle(Offset(bx, by), r, bubbleCore);
      canvas.drawCircle(Offset(bx, by), r, bubblePaint);
    }

    // TURBULENCE RIPPLES ON SURFACE
    final ripplePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (double rx = waterX + 15; rx < waterX + waterW - 20; rx += 30.0) {
      final double waveY = waterY + math.sin((rx + progress * 50) * 0.1) * 1.5;
      canvas.drawLine(Offset(rx, waveY), Offset(rx + 12, waveY + 0.5), ripplePaint);
    }

    // IF SLOPE > 4%: HIGH VELOCITY TURBULENCE & DRAINAGE VORTEX
    if (input.isSlopeTooSteep) {
      final vortexX = waterX + waterW - 8.0;
      final vortexY = waterY + waterH * 0.5;
      final vortexPaint = Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawArc(Rect.fromCircle(center: Offset(vortexX, vortexY), radius: 6.0), progress * math.pi * 2, math.pi * 1.5, false, vortexPaint);
      canvas.drawArc(Rect.fromCircle(center: Offset(vortexX, vortexY), radius: 10.0), -progress * math.pi * 2, math.pi * 1.2, false, vortexPaint);
      _drawCanvasText(canvas, 'VORTEX SWIRL', Offset(vortexX - 45, vortexY - 12), fontSize: 7.0, color: const Color(0xFFFDE047), isBold: true);
    }
  }

  /// Draws Failure Graphics (Burst Tear, Brittle Shatter, Yield Necking)
  void _drawFailureGraphics(Canvas canvas, double px, double py, double pw, double diam, double tiltDy, PipeFailureMode failure) {
    // 1. BURST RUPTURE AT HIGH PRESSURE
    if (failure == PipeFailureMode.burst || (activeTest == TestType.hydrostatic && testState == TestRunState.failed)) {
      final double burstMidX = px + pw * 0.50;
      final double burstMidY = py + diam * 0.48;

      final burstPath = Path()
        ..moveTo(burstMidX - 22, burstMidY - 3)
        ..lineTo(burstMidX - 10, burstMidY - 10)
        ..lineTo(burstMidX + 2, burstMidY + 6)
        ..lineTo(burstMidX + 14, burstMidY - 8)
        ..lineTo(burstMidX + 26, burstMidY + 2)
        ..lineTo(burstMidX + 12, burstMidY + 9)
        ..lineTo(burstMidX - 8, burstMidY + 7)
        ..close();
      canvas.drawPath(burstPath, Paint()..color = const Color(0xFFEF4444));

      // Pressurized Water Spray
      final sprayPaint = Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.85)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      for (int k = -3; k <= 3; k++) {
        canvas.drawLine(
          Offset(burstMidX + k * 5, burstMidY),
          Offset(burstMidX + k * 14, burstMidY - 30 - (k.abs() * 5)),
          sprayPaint,
        );
      }
    }

    // 2. BRITTLE SHATTER / CRACK AT HIGH WEIGHT
    if (failure == PipeFailureMode.crack || (activeTest == TestType.impact && testState == TestRunState.failed)) {
      final double hitX = px + pw * 0.50;
      final double hitY = py + diam * 0.40;
      final crackPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(hitX, hitY - 14), Offset(hitX + 16, hitY + 14), crackPaint);
      canvas.drawLine(Offset(hitX, hitY - 14), Offset(hitX - 18, hitY + 10), crackPaint);
      canvas.drawLine(Offset(hitX - 8, hitY), Offset(hitX - 24, hitY - 8), crackPaint);
      canvas.drawLine(Offset(hitX + 6, hitY + 2), Offset(hitX + 22, hitY + 15), crackPaint);
      canvas.drawLine(Offset(hitX, hitY), Offset(hitX + 4, hitY - 16), crackPaint);
    }
  }

  /// Floating Bench Failure & Diagnostic Alert Banners
  void _drawFloatingBenchAlerts(Canvas canvas, double px, double py, double pw, PipeFailureMode failure) {
    if (failure == PipeFailureMode.none) {
      if (input.clampIsAcousticRubber && input.hotWaterTempC >= 50.0) {
        final safeRect = Rect.fromLTWH(px + 10, py - 40, pw - 20, 32);
        canvas.drawRRect(RRect.fromRectAndRadius(safeRect, const Radius.circular(6)), Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.92));
        canvas.drawRRect(RRect.fromRectAndRadius(safeRect, const Radius.circular(6)), Paint()..color = const Color(0xFF10B981)..style = PaintingStyle.stroke..strokeWidth = 1.2);
        _drawCanvasText(canvas, 'Safe - Movement Allowed + Noise Absorbed', Offset(safeRect.left + 8, safeRect.top + 4), fontSize: 8.5, color: const Color(0xFF10B981), isBold: true);
        _drawCanvasText(canvas, 'Rubber-lined clamp accommodates ΔL = +${input.thermalElongationMm.toStringAsFixed(1)} mm expansion without buckling.', Offset(safeRect.left + 8, safeRect.top + 17), fontSize: 7.5, color: Colors.white70);
      }
      return;
    }

    String failTitle = '';
    String failSub = '';
    switch (failure) {
      case PipeFailureMode.burst:
        failTitle = 'REAL FAILURE: BURST RUPTURE DETECTED';
        failSub = 'Applied: ${input.appliedPressureBar.toStringAsFixed(1)} Bar > Burst Limit: ${input.failurePointPressureBar.toStringAsFixed(1)} Bar (Std: ${input.standardLimitPressureBar.toStringAsFixed(1)} Bar)';
        break;
      case PipeFailureMode.melt:
        failTitle = 'REAL FAILURE: THERMAL MELT / SAG';
        failSub = 'Applied: ${input.appliedTemperatureC.toStringAsFixed(0)}°C > Vicat Softening Limit: ${input.failurePointTemperatureC.toStringAsFixed(0)}°C (Std: ${input.standardLimitTemperatureC.toStringAsFixed(0)}°C)';
        break;
      case PipeFailureMode.crack:
        failTitle = 'REAL FAILURE: BRITTLE IMPACT SHATTER';
        failSub = 'Applied: ${input.appliedStrikerWeightKg.toStringAsFixed(1)} Kg > Toughness Limit: ${input.failurePointWeightKg.toStringAsFixed(1)} Kg (Std: ${input.standardLimitWeightKg.toStringAsFixed(1)} Kg)';
        break;
      case PipeFailureMode.necking:
        failTitle = 'REAL FAILURE: TENSILE YIELD SNAP';
        failSub = 'Applied: ${input.appliedPullForceN.toStringAsFixed(0)} N > Ultimate Limit: ${input.failurePointPullForceN.toStringAsFixed(0)} N';
        break;
      case PipeFailureMode.jointLeak:
        failTitle = 'REAL FAILURE: JOINT SEAL WEEPING / LEAK';
        failSub = input.isJointMisaligned
            ? 'Deflection ${input.jointMisalignmentDeg.toStringAsFixed(1)}° > 1.5° (EPDM Ring Pinched & Leaking per EN 1277)'
            : 'Applied: ${input.jointTestPressureBar.toStringAsFixed(2)} Bar > Seal Limit: 1.80 Bar (Std: 0.50 Bar)';
        break;
      case PipeFailureMode.excessiveSag:
        failTitle = 'INSTALLATION ERROR: EXCESSIVE SUPPORT SPACING SAG';
        failSub = 'Bracket Span ${input.supportSpacingM.toStringAsFixed(1)}m > 1.2m -> Catenary Deflection ${input.calculatedCatenarySagMm.toStringAsFixed(1)}mm > 5mm (Ponding Risk)';
        break;
      case PipeFailureMode.chemicalDegradation:
        failTitle = 'THERMAL / CHEMICAL DEGRADATION';
        failSub = 'Vicat Softening Limit Exceeded at ${input.hotWaterTempC.toStringAsFixed(0)}°C under ${input.chemicalType}';
        break;
      case PipeFailureMode.thermalBuckling:
        failTitle = 'Buckling Risk - No Movement Allowed';
        failSub = 'Fixed clamp blocked thermal elongation of ${input.thermalElongationMm.toStringAsFixed(1)} mm (${input.thermalElongationCm.toStringAsFixed(2)} cm) @ ${input.hotWaterTempC.toStringAsFixed(0)}°C';
        break;
      default:
        break;
    }

    final alertRect = Rect.fromLTWH(px + 10, py - 40, pw - 20, 32);
    final alertBg = Paint()..color = const Color(0xFFB91C1C).withValues(alpha: 0.92);
    canvas.drawRRect(RRect.fromRectAndRadius(alertRect, const Radius.circular(6)), alertBg);

    _drawCanvasText(canvas, failTitle, Offset(alertRect.left + 8, alertRect.top + 4), fontSize: 8.5, color: Colors.white, isBold: true);
    _drawCanvasText(canvas, failSub, Offset(alertRect.left + 8, alertRect.top + 17), fontSize: 7.5, color: const Color(0xFFFEE2E2));
  }

  /// Side-by-Side Dual Bench Comparator (Pipe A vs Pipe B tested simultaneously)
  void _drawDualBenchComparativePipes(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double pipeWidth = w * 0.38;
    final double pipeX = w * 0.30;
    const double diam = 24.0;

    // UPPER BENCH: PIPE A (3-Layer Acoustic PP-MD)
    final double pipeAY = benchTopY - 68.0;
    final rectA = Rect.fromLTWH(pipeX, pipeAY, pipeWidth, diam);
    final paintA = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF0369A1)],
      ).createShader(rectA);
    canvas.drawRRect(RRect.fromRectAndRadius(rectA, const Radius.circular(4)), paintA);

    // 3-Layer slice on Pipe A
    canvas.drawRect(Rect.fromLTWH(pipeX + 30, pipeAY + 4, pipeWidth - 40, diam - 8), Paint()..color = const Color(0xFF1E293B));
    canvas.drawRect(Rect.fromLTWH(pipeX + 30, pipeAY + 8, pipeWidth - 40, diam - 16), Paint()..color = Colors.white);

    _drawCanvasText(canvas, 'PIPE A: 3-LAYER ACOUSTIC PP-MD (DN 110 • t=3.4mm) — SUSTAINED TO 16.5 BAR', Offset(pipeX, pipeAY - 14), fontSize: 8.0, color: const Color(0xFF38BDF8), isBold: true);

    // LOWER BENCH: PIPE B (Single Layer PVC or High Filler PP)
    final double pipeBY = benchTopY - 24.0;
    final rectB = Rect.fromLTWH(pipeX, pipeBY, pipeWidth, diam);
    final paintB = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF94A3B8), Color(0xFF64748B), Color(0xFF475569)],
      ).createShader(rectB);
    canvas.drawRRect(RRect.fromRectAndRadius(rectB, const Radius.circular(4)), paintB);

    // Pipe B Burst Failure (Explodes at 7.8 Bar)
    final bool pipeBBurst = testState == TestRunState.failed || (testState == TestRunState.running && progress > 0.40) || testState == TestRunState.passed;
    if (pipeBBurst) {
      final double burstX = pipeX + pipeWidth * 0.50;
      final double burstY = pipeBY + diam * 0.50;
      final burstPath = Path()
        ..moveTo(burstX - 16, burstY - 4)
        ..lineTo(burstX - 6, burstY - 10)
        ..lineTo(burstX + 4, burstY + 6)
        ..lineTo(burstX + 14, burstY - 8)
        ..lineTo(burstX + 22, burstY + 4)
        ..lineTo(burstX + 8, burstY + 8)
        ..close();
      canvas.drawPath(burstPath, Paint()..color = const Color(0xFFEF4444));

      // Burst Water Spray
      final sprayPaint = Paint()..color = const Color(0xFF38BDF8)..strokeWidth = 2.0;
      for (int i = -3; i <= 3; i++) {
        canvas.drawLine(Offset(burstX + i * 4, burstY), Offset(burstX + i * 12, burstY - 22), sprayPaint);
      }
    }

    _drawCanvasText(
      canvas,
      pipeBBurst
          ? 'PIPE B: SINGLE-LAYER / HIGH FILLER (DN 110 • t=3.2mm) — RUPTURED FIRST @ 7.8 BAR (8.2s)'
          : 'PIPE B: SINGLE-LAYER / HIGH FILLER (DN 110 • t=3.2mm) — PRESSURIZING...',
      Offset(pipeX, pipeBY + diam + 4),
      fontSize: 8.0,
      color: pipeBBurst ? const Color(0xFFF87171) : Colors.white70,
      isBold: true,
    );

    // Comparison Verdict Header
    final cmpRect = Rect.fromLTWH(pipeX - 20, pipeAY - 46, pipeWidth + 40, 26);
    canvas.drawRRect(RRect.fromRectAndRadius(cmpRect, const Radius.circular(6)), Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.90));
    _drawCanvasText(canvas, 'DUAL-BENCH BURST TEST • 3-LAYER PP-MD DELIVERS +112% HIGHER BURST MARGIN', Offset(cmpRect.left + 8, cmpRect.top + 7), fontSize: 8.0, color: const Color(0xFF38BDF8), isBold: true);
  }

  void _drawInstallationBrackets(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double pipeWidth = w * 0.44;
    final double pipeX = w * 0.28;
    final double diam = 28.0 + (input.dnSize / 160.0) * 26.0;
    final double pipeY = benchTopY - diam - 8.0;

    // Draw installation bracket clamps at support spacing intervals
    final bracketPaint = Paint()..color = const Color(0xFF94A3B8)..strokeWidth = 3.0;
    canvas.drawLine(Offset(pipeX + 15, benchTopY), Offset(pipeX + 15, benchTopY - 45), bracketPaint);
    canvas.drawLine(Offset(pipeX + pipeWidth - 15, benchTopY), Offset(pipeX + pipeWidth - 15, benchTopY - 45), bracketPaint);

    // FEATURE 4: Rubber clamp as black ring with grey rubber inner ring around pipe
    final clampPositions = [pipeX + 15, pipeX + pipeWidth - 15];
    for (final cx in clampPositions) {
      final clampRect = Rect.fromCenter(center: Offset(cx, pipeY + diam * 0.5), width: 14.0, height: diam + 10.0);
      // Black outer steel collar ring
      canvas.drawRRect(
        RRect.fromRectAndRadius(clampRect, const Radius.circular(3)),
        Paint()..color = const Color(0xFF0F172A)..style = PaintingStyle.fill,
      );
      // Grey rubber inner ring
      final rubberRect = Rect.fromCenter(center: Offset(cx, pipeY + diam * 0.5), width: 8.0, height: diam + 4.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rubberRect, const Radius.circular(2)),
        Paint()..color = input.clampIsAcousticRubber ? const Color(0xFF64748B) : const Color(0xFF334155)..style = PaintingStyle.fill,
      );
      // Fastener bolt
      canvas.drawCircle(Offset(cx, pipeY - 7), 2.2, Paint()..color = const Color(0xFFCBD5E1));
    }

    _drawCanvasText(
      canvas,
      'SPAN: ${input.supportSpacingM.toStringAsFixed(1)}m • ${input.clampIsAcousticRubber ? "ACOUSTIC RUBBER CLAMP" : "FIXED RIGID CLAMP"}',
      Offset(pipeX + pipeWidth * 0.20, benchTopY + 4),
      fontSize: 7.5,
      color: input.supportSpacingM > 1.2 || !input.clampIsAcousticRubber ? const Color(0xFFF87171) : const Color(0xFF38BDF8),
      isBold: true,
    );
  }

  void _drawChemicalEffluentBath(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double pipeWidth = w * 0.44;
    final double pipeX = w * 0.28;

    // Thermal heater coils & chemical circulation bath
    final heaterPaint = Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.70)..strokeWidth = 2.5;
    for (double x = pipeX + 20; x < pipeX + pipeWidth - 20; x += 25) {
      canvas.drawCircle(Offset(x, benchTopY - 2), 5.0, heaterPaint);
    }
    _drawCanvasText(canvas, 'HOT EFFLUENT: ${input.hotWaterTempC.toStringAsFixed(0)}°C • ${input.chemicalType.toUpperCase()}', Offset(pipeX + 20, benchTopY + 4), fontSize: 7.5, color: const Color(0xFFFDE047), isBold: true);
  }

  void _drawDualBenchApparatus(Canvas canvas, double w, double h) {
    // Twin hydraulic manifold lines
    final double benchTopY = h * 0.58;
    final double pipeX = w * 0.30;
    final linePaint = Paint()..color = const Color(0xFF38BDF8)..strokeWidth = 2.0;
    canvas.drawLine(Offset(pipeX - 20, benchTopY - 60), Offset(pipeX - 20, benchTopY - 15), linePaint);
  }

  void _drawHydrostaticApparatus(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double pipeWidth = w * 0.44;
    final double pipeX = w * 0.28;
    final double pipeY = benchTopY - 50.0;

    // Left End Cap (Hydraulic Pressure Feed)
    final capPaint = Paint()..color = const Color(0xFF64748B);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(pipeX - 16, pipeY - 8, 18, 66), const Radius.circular(3)), capPaint);

    // Right End Cap (Blanking / Bleeder Valve)
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(pipeX + pipeWidth - 2, pipeY - 8, 18, 66), const Radius.circular(3)), capPaint);

    // High Pressure Transducer Dial Gauge on Right
    final gaugeCenter = Offset(pipeX + pipeWidth + 38, pipeY + 10);
    final gaugeBg = Paint()..color = Colors.white;
    canvas.drawCircle(gaugeCenter, 22, gaugeBg);

    final gaugeRing = Paint()
      ..color = const Color(0xFF0284C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(gaugeCenter, 22, gaugeRing);

    // Needle rotation (0 to 180 degrees)
    double needleAngle = -math.pi * 0.75;
    if (testState == TestRunState.running) {
      needleAngle += progress * math.pi * 1.5;
    } else if (testState == TestRunState.passed) {
      needleAngle = math.pi * 0.25;
    }

    final needlePaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final needleEnd = Offset(
      gaugeCenter.dx + 16 * math.cos(needleAngle),
      gaugeCenter.dy + 16 * math.sin(needleAngle),
    );
    canvas.drawLine(gaugeCenter, needleEnd, needlePaint);

    // Water Inflow Tube
    final tubePaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 3.5;
    final path = Path()
      ..moveTo(pipeX - 16, pipeY + 25)
      ..lineTo(pipeX - 45, pipeY + 25)
      ..lineTo(pipeX - 45, benchTopY + 40);
    canvas.drawPath(path, tubePaint);
  }

  void _drawTensileUtmApparatus(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double colLeft = w * 0.35;
    final double colRight = w * 0.65;

    // Twin Vertical Chrome Columns
    final colPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF94A3B8), Color(0xFFCBD5E1), Color(0xFF64748B)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(colLeft, h * 0.18, 14, benchTopY - h * 0.18), const Radius.circular(4)), colPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(colRight, h * 0.18, 14, benchTopY - h * 0.18), const Radius.circular(4)), colPaint);

    // Top Fixed Crosshead Bridge
    final bridgePaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(colLeft - 8, h * 0.16, (colRight - colLeft) + 30, 22), const Radius.circular(4)), bridgePaint);

    // Motorized Moving Crosshead
    double crossheadY = h * 0.40;
    if (testState == TestRunState.running) {
      crossheadY -= progress * 35.0; // Moves upward as tensile load increases
    }
    final crossheadPaint = Paint()..color = const Color(0xFF0284C7);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(colLeft - 4, crossheadY, (colRight - colLeft) + 22, 18), const Radius.circular(3)), crossheadPaint);
  }

  void _drawImpactDropTower(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double towerX = w * 0.50;

    // Vertical Striker Drop Rail
    final railPaint = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = 3.0;
    canvas.drawLine(Offset(towerX - 10, h * 0.12), Offset(towerX - 10, benchTopY - 45), railPaint);
    canvas.drawLine(Offset(towerX + 10, h * 0.12), Offset(towerX + 10, benchTopY - 45), railPaint);

    // Striker Carriage at height
    double carriageY = h * 0.14;
    if (testState == TestRunState.running) {
      // Free fall acceleration: y = 0.5 * g * t^2
      final double fallT = math.min(1.0, progress * 1.6);
      carriageY = h * 0.14 + (benchTopY - 55 - h * 0.14) * (fallT * fallT);
    }
    final strikerPaint = Paint()..color = const Color(0xFFEF4444);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(towerX - 16, carriageY, 32, 18), const Radius.circular(3)), strikerPaint);

    // Impact Point Indicator on Pipe
    if (testState == TestRunState.running && progress > 0.65) {
      final flashPaint = Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.85);
      canvas.drawCircle(Offset(towerX, benchTopY - 40), 10, flashPaint);
    }
  }

  void _drawThermalOvenBath(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double ovenX = w * 0.24;
    final double ovenW = w * 0.52;
    final double ovenH = 68.0;

    // Insulated Thermal Chamber
    final ovenPaint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: 0.20)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final ovenRect = Rect.fromLTWH(ovenX, benchTopY - ovenH - 8, ovenW, ovenH);
    canvas.drawRRect(RRect.fromRectAndRadius(ovenRect, const Radius.circular(6)), ovenPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(ovenRect, const Radius.circular(6)), borderPaint);
  }

  void _drawRingStiffnessPlates(Canvas canvas, double w, double h) {
    final double benchTopY = h * 0.58;
    final double plateX = w * 0.32;
    final double plateW = w * 0.36;

    // Bottom Fixed Compression Plate
    final platePaint = Paint()..color = const Color(0xFF475569);
    canvas.drawRect(Rect.fromLTWH(plateX, benchTopY - 4, plateW, 8), platePaint);

    // Top Moving Compression Plate
    double topPlateY = benchTopY - 60.0;
    if (testState == TestRunState.running) {
      topPlateY += progress * 6.0; // 3% deflection stroke
    }
    canvas.drawRect(Rect.fromLTWH(plateX, topPlateY, plateW, 8), platePaint);
  }

  @override
  bool shouldRepaint(covariant _VirtualLabRoomPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.testState != testState ||
        oldDelegate.activeTest != activeTest ||
        oldDelegate.input != input ||
        oldDelegate.isDark != isDark;
  }
}

/// Mini Graph Painter rendering live sensor data in HUD
class _MiniGraphPainter extends CustomPainter {
  final List<GraphDataPoint> points;
  final double progress;
  final Color color;

  _MiniGraphPainter({
    required this.points,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final double w = size.width;
    final double h = size.height;

    final double minX = points.first.x;
    final double maxX = points.last.x == minX ? minX + 1.0 : points.last.x;
    double maxY = points.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    if (maxY <= 0) maxY = 1.0;

    final int visibleCount = math.max(1, (points.length * progress).ceil());
    final path = Path();

    for (int i = 0; i < visibleCount; i++) {
      final p = points[i];
      final double x = ((p.x - minX) / (maxX - minX)) * w;
      final double y = h - (p.y / maxY) * (h - 4);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _MiniGraphPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.points != points || oldDelegate.color != color;
  }
}
