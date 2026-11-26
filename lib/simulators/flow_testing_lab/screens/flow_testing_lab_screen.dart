import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/simulator_provider.dart';
import '../models/flow_testing_models.dart';
import '../services/flow_testing_physics_engine.dart';
import '../widgets/flow_testing_3d_room.dart';
import '../widgets/material_rack_panel.dart';
import '../widgets/test_bench_panel.dart';

/// Combined 3D Virtual Lab Room Screen
class FlowTestingLabScreen extends StatefulWidget {
  const FlowTestingLabScreen({super.key});

  @override
  State<FlowTestingLabScreen> createState() => _FlowTestingLabScreenState();
}

class _FlowTestingLabScreenState extends State<FlowTestingLabScreen> with TickerProviderStateMixin {
  late UserPipeInput _currentInput;
  TestType _activeTest = TestType.hydrostatic;
  TestRunState _testState = TestRunState.idle;
  double _animationProgress = 0.0;
  final Map<TestType, TestResultItem> _results = {};

  late AnimationController _animController;
  late TabController _mobileTabController;
  Timer? _sequenceTimer;

  // Collapsible Panels & Full 3D View State
  bool _showLeftPanel = true;
  bool _showRightPanel = true;
  bool _mobileFull3DView = false;

  bool get _isFullView => !_showLeftPanel && !_showRightPanel;

  void _toggleFullView() {
    setState(() {
      if (_isFullView || _mobileFull3DView) {
        _showLeftPanel = true;
        _showRightPanel = true;
        _mobileFull3DView = false;
      } else {
        _showLeftPanel = false;
        _showRightPanel = false;
        _mobileFull3DView = true;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Default matching user prompt example: PP-Copolymer, DN 110, Density 0.905, MFR-A
    _currentInput = UserPipeInput.defaultPPCopolymer();
    _mobileTabController = TabController(length: 3, vsync: this, initialIndex: 1);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..addListener(() {
        setState(() {
          _animationProgress = _animController.value;
        });
      });
  }

  @override
  void dispose() {
    _sequenceTimer?.cancel();
    _animController.dispose();
    _mobileTabController.dispose();
    super.dispose();
  }

  void _switchMaterial(PipeMaterial mat) {
    if (_testState == TestRunState.running) return;
    setState(() {
      _results.clear();
      _testState = TestRunState.idle;
      _animationProgress = 0.0;
      switch (mat) {
        case PipeMaterial.pp:
          _currentInput = UserPipeInput.defaultPPCopolymer();
          break;
        case PipeMaterial.pvc:
          _currentInput = UserPipeInput.defaultPVC();
          break;
        case PipeMaterial.hdpe:
          _currentInput = UserPipeInput.defaultHDPE();
          break;
      }
    });
  }

  Future<void> _runSingleTest(TestType test) async {
    if (_testState == TestRunState.running) return;

    setState(() {
      _activeTest = test;
      _testState = TestRunState.running;
      _animationProgress = 0.0;
    });

    _animController.reset();
    await _animController.forward();

    // Calculate real physics result
    TestResultItem result;
    switch (test) {
      case TestType.hydrostatic:
        result = FlowTestingPhysicsEngine.executeHydrostaticTest(_currentInput);
        break;
      case TestType.tensile:
        result = FlowTestingPhysicsEngine.executeTensileTest(_currentInput);
        break;
      case TestType.impact:
        result = FlowTestingPhysicsEngine.executeImpactTest(_currentInput);
        break;
      case TestType.vicatOit:
        result = FlowTestingPhysicsEngine.executeThermalTest(_currentInput);
        break;
      case TestType.densityMfrRing:
        result = FlowTestingPhysicsEngine.executeDensityMfrAndRingStiffness(_currentInput);
        break;
      case TestType.flowHydraulics:
        result = FlowTestingPhysicsEngine.executeFlowHydraulicsTest(_currentInput);
        break;
      case TestType.jointLeak:
        result = FlowTestingPhysicsEngine.executeJointLeakTest(_currentInput);
        break;
      case TestType.acoustic:
        result = FlowTestingPhysicsEngine.executeAcousticTest(_currentInput);
        break;
      case TestType.installationMistake:
        result = FlowTestingPhysicsEngine.executeInstallationMistakeTest(_currentInput);
        break;
      case TestType.chemicalHotWater:
        result = FlowTestingPhysicsEngine.executeChemicalHotWaterTest(_currentInput);
        break;
      case TestType.dualBenchCompare:
        result = FlowTestingPhysicsEngine.executeDualBenchCompareTest(_currentInput);
        break;
    }

    if (mounted) {
      setState(() {
        _results[test] = result;
        _testState = result.isPass ? TestRunState.passed : TestRunState.failed;
      });
    }
  }

  Future<void> _runAllTestsSequentially() async {
    if (_testState == TestRunState.running) return;

    for (final test in TestType.values) {
      await _runSingleTest(test);
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SimulatorProvider prov = Provider.of<SimulatorProvider>(context);
    final bool isDark = prov.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF090D16) : const Color(0xFFF1F5F9),
      body: Column(
        children: [
          // Top Lab Control Bar: PP | PVC | HDPE + Back to Hub
          _buildTopLabBar(prov, isDark),

          // Main 3-Column Layout: Left Material Rack | Center 3D Room | Right Test Panel
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isDesktop = constraints.maxWidth >= 980;

                if (!isDesktop) {
                  if (_mobileFull3DView) {
                    // Mobile Full 3D View (No tabs - full room)
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: FlowTesting3dRoom(
                              input: _currentInput,
                              activeTest: _activeTest,
                              testState: _testState,
                              animationProgress: _animationProgress,
                              testResult: _results[_activeTest],
                              isDark: isDark,
                              onInputChanged: (newIn) => setState(() => _currentInput = newIn),
                            ),
                          ),
                        ),
                        // Floating button left for Controls
                        Positioned(
                          left: 10,
                          top: 10,
                          child: _buildFloatingRestoreButton(
                            isLeft: true,
                            label: 'Controls',
                            badgeIcon: Icons.tune_rounded,
                            arrowIcon: Icons.chevron_right_rounded,
                            tooltip: 'Open User Controls Panel',
                            accentColor: const Color(0xFF0284C7),
                            onPressed: () {
                              setState(() {
                                _mobileFull3DView = false;
                                _mobileTabController.animateTo(0);
                              });
                            },
                            isDark: isDark,
                          ),
                        ),
                        // Floating button right for Tests
                        Positioned(
                          right: 10,
                          top: 10,
                          child: _buildFloatingRestoreButton(
                            isLeft: false,
                            label: 'Tests',
                            badgeIcon: Icons.analytics_rounded,
                            arrowIcon: Icons.chevron_left_rounded,
                            tooltip: 'Open Test Panel',
                            accentColor: const Color(0xFF10B981),
                            onPressed: () {
                              setState(() {
                                _mobileFull3DView = false;
                                _mobileTabController.animateTo(2);
                              });
                            },
                            isDark: isDark,
                          ),
                        ),
                        // Bottom Exit Full View Pill
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: InkWell(
                              onTap: _toggleFullView,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFF10B981)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.fullscreen_exit_rounded, size: 14, color: Color(0xFF34D399)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Exit Full View (Show Tabs)',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  // Mobile / Narrow View: Vertical Tabs / Column
                  return Column(
                    children: [
                      TabBar(
                        controller: _mobileTabController,
                        labelColor: const Color(0xFF0284C7),
                        indicatorColor: const Color(0xFF0284C7),
                        tabs: const [
                          Tab(icon: Icon(Icons.shelves, size: 16), text: 'User Controls'),
                          Tab(icon: Icon(Icons.videocam_rounded, size: 16), text: '3D Test Bench'),
                          Tab(icon: Icon(Icons.analytics_rounded, size: 16), text: 'Test Panel'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _mobileTabController,
                          children: [
                            MaterialRackPanel(
                              input: _currentInput,
                              onChanged: (newIn) => setState(() => _currentInput = newIn),
                              onCollapse: () => _mobileTabController.animateTo(1),
                              isDark: isDark,
                            ),
                            Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: FlowTesting3dRoom(
                                      input: _currentInput,
                                      activeTest: _activeTest,
                                      testState: _testState,
                                      animationProgress: _animationProgress,
                                      testResult: _results[_activeTest],
                                      isDark: isDark,
                                      onInputChanged: (newIn) => setState(() => _currentInput = newIn),
                                    ),
                                  ),
                                ),
                                // Quick Switch Floating Buttons on Mobile 3D Room
                                Positioned(
                                  left: 10,
                                  top: 10,
                                  child: _buildFloatingRestoreButton(
                                    isLeft: true,
                                    label: 'Controls',
                                    badgeIcon: Icons.tune_rounded,
                                    arrowIcon: Icons.chevron_left_rounded,
                                    tooltip: 'Switch to User Controls',
                                    accentColor: const Color(0xFF0284C7),
                                    onPressed: () => _mobileTabController.animateTo(0),
                                    isDark: isDark,
                                  ),
                                ),
                                Positioned(
                                  right: 10,
                                  top: 10,
                                  child: _buildFloatingRestoreButton(
                                    isLeft: false,
                                    label: 'Tests',
                                    badgeIcon: Icons.analytics_rounded,
                                    arrowIcon: Icons.chevron_right_rounded,
                                    tooltip: 'Switch to Test Panel',
                                    accentColor: const Color(0xFF10B981),
                                    onPressed: () => _mobileTabController.animateTo(2),
                                    isDark: isDark,
                                  ),
                                ),
                                Positioned(
                                  bottom: 12,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: InkWell(
                                      onTap: () => setState(() => _mobileFull3DView = true),
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F172A).withValues(alpha: 0.85),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: const Color(0xFF10B981)),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.fullscreen_rounded, size: 14, color: Color(0xFF34D399)),
                                            SizedBox(width: 5),
                                            Text(
                                              'Full Screen 3D',
                                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            TestBenchPanel(
                              input: _currentInput,
                              activeTest: _activeTest,
                              testState: _testState,
                              animationProgress: _animationProgress,
                              results: _results,
                              onSelectTest: (t) => setState(() => _activeTest = t),
                              onRunActiveTest: () => _runSingleTest(_activeTest),
                              onRunAllTests: _runAllTestsSequentially,
                              onCollapse: () => _mobileTabController.animateTo(1),
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                // Desktop / Full Suite View: 3 Columns with Collapsible Left & Right Panels
                return Row(
                  children: [
                    // Left: Material Rack (350px width when open, 0px when hidden)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOutCubic,
                      width: _showLeftPanel ? 350.0 : 0.0,
                      child: ClipRect(
                        child: OverflowBox(
                          minWidth: 350.0,
                          maxWidth: 350.0,
                          alignment: Alignment.topLeft,
                          child: Stack(
                            children: [
                              MaterialRackPanel(
                                input: _currentInput,
                                onChanged: (newIn) => setState(() => _currentInput = newIn),
                                onCollapse: () => setState(() => _showLeftPanel = false),
                                isDark: isDark,
                              ),
                              // Edge Arrow Button on right border edge of Left Panel
                              Positioned(
                                right: 0,
                                top: 70,
                                child: Tooltip(
                                  message: 'Hide Controls Panel (Slide In)',
                                  child: InkWell(
                                    onTap: () => setState(() => _showLeftPanel = false),
                                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                                    child: Container(
                                      width: 22,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                                        borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                                        border: Border.all(color: const Color(0xFF0284C7), width: 1.2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.2),
                                            blurRadius: 4,
                                            offset: const Offset(-1, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(Icons.chevron_left_rounded, size: 18, color: Color(0xFF0284C7)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Center: Combined 3D Virtual Lab Room (Expands to Full Width when panels hide!)
                    Expanded(
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                            child: FlowTesting3dRoom(
                              input: _currentInput,
                              activeTest: _activeTest,
                              testState: _testState,
                              animationProgress: _animationProgress,
                              testResult: _results[_activeTest],
                              isDark: isDark,
                              onInputChanged: (newIn) => setState(() => _currentInput = newIn),
                            ),
                          ),

                          // Floating Button to bring back Left Panel if hidden
                          if (!_showLeftPanel)
                            Positioned(
                              left: 12,
                              top: 70,
                              child: _buildFloatingRestoreButton(
                                isLeft: true,
                                label: 'Controls',
                                badgeIcon: Icons.tune_rounded,
                                arrowIcon: Icons.chevron_right_rounded,
                                tooltip: 'Show User Controls Panel (Slide Out)',
                                accentColor: const Color(0xFF0284C7),
                                onPressed: () => setState(() => _showLeftPanel = true),
                                isDark: isDark,
                              ),
                            ),

                          // Floating Button to bring back Right Panel if hidden
                          if (!_showRightPanel)
                            Positioned(
                              right: 12,
                              top: 70,
                              child: _buildFloatingRestoreButton(
                                isLeft: false,
                                label: 'Tests',
                                badgeIcon: Icons.analytics_rounded,
                                arrowIcon: Icons.chevron_left_rounded,
                                tooltip: 'Show Test Panel (Slide Out)',
                                accentColor: const Color(0xFF10B981),
                                onPressed: () => setState(() => _showRightPanel = true),
                                isDark: isDark,
                              ),
                            ),

                          // Subtle Floating "Full 3D View Active" Banner when both panels are hidden
                          if (_isFullView)
                            Positioned(
                              bottom: 16,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F172A).withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.6)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.fullscreen_rounded, size: 14, color: Color(0xFF34D399)),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'FULL 3D VIEW ACTIVE',
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        onTap: _toggleFullView,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF10B981),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Text(
                                            'Show Panels',
                                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Right: Test Bench Controls & PDF Report (380px width when open, 0px when hidden)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOutCubic,
                      width: _showRightPanel ? 380.0 : 0.0,
                      child: ClipRect(
                        child: OverflowBox(
                          minWidth: 380.0,
                          maxWidth: 380.0,
                          alignment: Alignment.topRight,
                          child: Stack(
                            children: [
                              TestBenchPanel(
                                input: _currentInput,
                                activeTest: _activeTest,
                                testState: _testState,
                                animationProgress: _animationProgress,
                                results: _results,
                                onSelectTest: (t) => setState(() => _activeTest = t),
                                onRunActiveTest: () => _runSingleTest(_activeTest),
                                onRunAllTests: _runAllTestsSequentially,
                                onCollapse: () => setState(() => _showRightPanel = false),
                                isDark: isDark,
                              ),
                              // Edge Arrow Button on left border edge of Right Panel
                              Positioned(
                                left: 0,
                                top: 70,
                                child: Tooltip(
                                  message: 'Hide Test Panel (Slide In)',
                                  child: InkWell(
                                    onTap: () => setState(() => _showRightPanel = false),
                                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                                    child: Container(
                                      width: 22,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                                        border: Border.all(color: const Color(0xFF10B981), width: 1.2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.2),
                                            blurRadius: 4,
                                            offset: const Offset(1, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF10B981)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopLabBar(SimulatorProvider prov, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 900;
        final bool isVeryNarrow = constraints.maxWidth < 650;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : Colors.white,
            border: Border(
              bottom: BorderSide(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              ),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // "Back to Hub" Button (Explicitly requested by user)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: AppColors.accent, width: 1.2),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    prov.selectSimulator('sunken-swept-tee');
                  },
                  icon: const Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.accent),
                  label: const Text(
                    'Back to Hub',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 10),

                // Lab Title & Subtitle
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.biotech_rounded, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isVeryNarrow ? 'FLOW TESTING LAB' : 'FLOW TESTING LAB • COMBINED 3D VIRTUAL LAB ROOM',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.5),
                    ),
                    if (!isCompact)
                      const Text(
                        'Material + Flow + Pressure Testing Lab • 5 Tests Inside (BS EN 1451-1 / IS 4985 / ISO 4427)',
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                  ],
                ),
                const SizedBox(width: 12),

                // 'Full View' Button on Top (Click to Hide Both Panels for Full Screen 3D, Click again to Show Both Panels)
                InkWell(
                  onTap: _toggleFullView,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: _isFullView
                          ? const Color(0xFF10B981) // High-contrast green when active
                          : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _isFullView
                            ? const Color(0xFF34D399)
                            : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isFullView ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                          size: 16,
                          color: _isFullView ? Colors.white : (isDark ? Colors.white : const Color(0xFF0F172A)),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _isFullView ? 'Exit Full View' : 'Full View',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                            color: _isFullView ? Colors.white : (isDark ? Colors.white : const Color(0xFF0F172A)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Top 3 Buttons: PP | PVC | HDPE (User explicitly requested)
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMatButton('PP', PipeMaterial.pp, 'BS EN 1451-1'),
                      _buildMatButton('PVC', PipeMaterial.pvc, 'IS 4985'),
                      _buildMatButton('HDPE', PipeMaterial.hdpe, 'ISO 4427'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMatButton(String label, PipeMaterial mat, String stdSub) {
    final bool isSelected = _currentInput.material == mat;
    return InkWell(
      onTap: () => _switchMaterial(mat),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0284C7) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
                color: isSelected ? Colors.white : Colors.grey,
              ),
            ),
            Text(
              stdSub,
              style: TextStyle(
                fontSize: 7.5,
                color: isSelected ? Colors.white.withValues(alpha: 0.8) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingRestoreButton({
    required bool isLeft,
    required String label,
    required IconData badgeIcon,
    required IconData arrowIcon,
    required String tooltip,
    required Color accentColor,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isLeft) Icon(arrowIcon, size: 16, color: accentColor),
                if (!isLeft) const SizedBox(width: 3),
                Icon(badgeIcon, size: 13, color: accentColor),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                if (isLeft) const SizedBox(width: 3),
                if (isLeft) Icon(arrowIcon, size: 16, color: accentColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
