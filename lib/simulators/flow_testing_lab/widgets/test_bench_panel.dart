import 'dart:async';
import 'package:flutter/material.dart';
import '../models/flow_testing_models.dart';
import '../services/flow_testing_physics_engine.dart';
import '../services/flow_testing_report_service.dart';
import '../services/flow_testing_audio_service.dart';
import '../../../services/report_download.dart';

/// Right-side Test Control Panel, Live Calculations & Certified PDF Generator
class TestBenchPanel extends StatefulWidget {
  final UserPipeInput input;
  final TestType activeTest;
  final TestRunState testState;
  final double animationProgress;
  final Map<TestType, TestResultItem> results;
  final ValueChanged<TestType> onSelectTest;
  final VoidCallback onRunActiveTest;
  final VoidCallback onRunAllTests;
  final bool isDark;
  final VoidCallback? onCollapse;

  const TestBenchPanel({
    super.key,
    required this.input,
    required this.activeTest,
    required this.testState,
    required this.animationProgress,
    required this.results,
    required this.onSelectTest,
    required this.onRunActiveTest,
    required this.onRunAllTests,
    required this.isDark,
    this.onCollapse,
  });

  @override
  State<TestBenchPanel> createState() => _TestBenchPanelState();
}

class _TestBenchPanelState extends State<TestBenchPanel> {
  bool _isPlayingAudio = false;
  double _audioVolume = 0.8;
  bool _isAudioMuted = false;
  Timer? _audioTimer;
  bool _showComparisonTable = true;

  @override
  void dispose() {
    _audioTimer?.cancel();
    FlowTestingAudioService.stop();
    super.dispose();
  }

  void _toggleAudio(double soundDbA, bool isHighChalk) {
    if (_isPlayingAudio) {
      _audioTimer?.cancel();
      FlowTestingAudioService.stop();
      setState(() => _isPlayingAudio = false);
    } else {
      FlowTestingAudioService.playAcousticPreview(
        soundDbA,
        volume: _audioVolume,
        isMuted: _isAudioMuted,
        isHighChalk: isHighChalk,
      );
      setState(() => _isPlayingAudio = true);
      _audioTimer?.cancel();
      _audioTimer = Timer(const Duration(seconds: 8), () {
        if (mounted) {
          setState(() => _isPlayingAudio = false);
        }
      });
    }
  }

  void _onVolumeChanged(double val) {
    setState(() => _audioVolume = val);
    FlowTestingAudioService.setVolume(val);
  }

  void _toggleMute() {
    final nextMute = !_isAudioMuted;
    setState(() => _isAudioMuted = nextMute);
    FlowTestingAudioService.setMute(nextMute);
  }

  @override
  Widget build(BuildContext context) {
    final activeResult = widget.results[widget.activeTest];
    final bool isRunning = widget.testState == TestRunState.running;
    final int completedCount = widget.results.length;
    final bool allPass = completedCount == 5 && widget.results.values.every((r) => r.isPass);

    final analysis = FillerAcousticAnalysis.evaluate(input: widget.input, mechanicalPass: true);
    final double liveSoundDbA = analysis.measuredSoundDbA;
    final bool isHighChalk = widget.input.isHighFiller || widget.input.density >= 1.50;

    return Container(
      width: 380,
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF131D31) : Colors.white,
        border: Border(
          left: BorderSide(
            color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.analytics_rounded, size: 16, color: Color(0xFF10B981)),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TEST CONTROL PANEL',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.5),
                      ),
                      Text(
                        'Standards & Installation Suite',
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                // Pass/Fail counter pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: completedCount >= 5
                        ? (allPass ? const Color(0xFF15803D).withValues(alpha: 0.2) : const Color(0xFFB91C1C).withValues(alpha: 0.2))
                        : Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completedCount / ${TestType.values.length} Tested',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: completedCount >= 5
                          ? (allPass ? const Color(0xFF15803D) : const Color(0xFFB91C1C))
                          : Colors.grey,
                    ),
                  ),
                ),
                if (widget.onCollapse != null) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: 'Hide Test Panel (Slide In)',
                    child: InkWell(
                      onTap: widget.onCollapse,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: widget.isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Hide',
                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                            ),
                            Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF10B981)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Scrollable Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Execution Action Bar
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onPressed: isRunning ? null : widget.onRunActiveTest,
                        icon: isRunning
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.play_arrow_rounded, size: 16),
                        label: Text(
                          isRunning ? 'TESTING...' : 'Run ${widget.activeTest.title.split(' ').first}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onPressed: isRunning ? null : widget.onRunAllTests,
                        child: Text('Run All (${TestType.values.length})', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // FEATURE 1: ACOUSTIC AUDIO SOUND TEST (Always visible when acoustic test or prominently at top)
                _buildAcousticAudioCard(liveSoundDbA, isHighChalk),
                const SizedBox(height: 12),

                // Tests Selector List
                ...TestType.values.map((test) => _buildTestCard(test)),
                const SizedBox(height: 14),

                // FEATURE 3: QUICK COMPARISON TABLE (3 PIPE TYPES)
                _buildQuickComparisonSection(),
                const SizedBox(height: 14),

                // Mathematical Derivation Box for Active Test
                const Text(
                  'REAL PHYSICS DERIVATION (NO GAME LOGIC)',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
                  ),
                  child: activeResult != null
                      ? SelectableText(
                          activeResult.mathematicalDerivation,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            height: 1.4,
                          ),
                        )
                      : Text(
                          'Select and run "${widget.activeTest.title}" to generate real-time hoop stress, load area, and deflection derivatives.',
                          style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontStyle: FontStyle.italic),
                        ),
                ),
                const SizedBox(height: 14),

                // Failure Analysis if any
                if (activeResult != null && !activeResult.isPass) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB91C1C).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFEF4444)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.dangerous_rounded, size: 16, color: Color(0xFFEF4444)),
                            SizedBox(width: 6),
                            Text('ROOT CAUSE FAILURE AUDIT', style: TextStyle(color: Color(0xFFEF4444), fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activeResult.failureAnalysis,
                          style: const TextStyle(fontSize: 10, color: Color(0xFFEF4444)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),

          // Bottom Report Export Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
              border: Border(
                top: BorderSide(
                  color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: completedCount < 5
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please run all 5 tests before generating the certified audit report! (Click "Run All 5")'),
                              backgroundColor: Color(0xFFF59E0B),
                            ),
                          );
                        }
                      : () => _exportCertifiedReport(context),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  label: Text(
                    completedCount < 5 ? 'Run 5 Tests to Unlock PDF ($completedCount/5)' : 'Generate 4-Page PDF Report',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Compliant with BS EN 1451-1:1998 / IS 4985 / ISO 4427',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 8.5, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// FEATURE 1: Real Web Audio Sound Simulator Card
  Widget _buildAcousticAudioCard(double soundDbA, bool isHighChalk) {
    final acousticLabel = FlowTestingAudioService.getAcousticLabel(soundDbA, isHighChalk: isHighChalk);
    final Color badgeColor;
    if (soundDbA <= 15.0 && !isHighChalk) {
      badgeColor = const Color(0xFF10B981);
    } else if (soundDbA <= 25.0 && !isHighChalk) {
      badgeColor = const Color(0xFF38BDF8);
    } else {
      badgeColor = const Color(0xFFEF4444);
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isPlayingAudio ? badgeColor : (widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
          width: _isPlayingAudio ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.headphones_rounded, size: 15, color: badgeColor),
                    const SizedBox(width: 6),
                    const Flexible(
                      child: Text(
                        'ACOUSTIC SOUND SIMULATOR',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${soundDbA.toStringAsFixed(1)} dB(A)',
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: badgeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Acoustic Sound Quality Label
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  soundDbA <= 15.0 && !isHighChalk ? Icons.check_circle_rounded : (isHighChalk ? Icons.error_rounded : Icons.info_outline_rounded),
                  size: 13,
                  color: badgeColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    acousticLabel,
                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: badgeColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Action Row: Listen Audio Button + Mute Button
          Row(
            children: [
              Expanded(
                flex: 6,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _isPlayingAudio ? const Color(0xFFEF4444) : const Color(0xFF0284C7),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => _toggleAudio(soundDbA, isHighChalk),
                  icon: Icon(_isPlayingAudio ? Icons.stop_rounded : Icons.volume_up_rounded, size: 15),
                  label: Text(
                    _isPlayingAudio ? 'Stop Audio (Playing...)' : 'Listen Audio',
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                  padding: const EdgeInsets.all(8),
                ),
                tooltip: _isAudioMuted ? 'Unmute' : 'Mute',
                onPressed: _toggleMute,
                icon: Icon(
                  _isAudioMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  size: 15,
                  color: _isAudioMuted ? const Color(0xFFEF4444) : Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Volume Slider Row
          Row(
            children: [
              const Text('Vol:', style: TextStyle(fontSize: 9, color: Colors.grey)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                    trackHeight: 2,
                    activeTrackColor: const Color(0xFF0284C7),
                  ),
                  child: Slider(
                    value: _audioVolume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: _onVolumeChanged,
                  ),
                ),
              ),
              Text(
                '${(_audioVolume * 100).toInt()}%',
                style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          // Mandatory Lab Disclaimer Text
          const Text(
            'Audio is simulated from measured dB(A) value for comparison only - not a calibrated lab recording.',
            style: TextStyle(fontSize: 8, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  /// FEATURE 3: Quick Comparison Table (3 Pipe Types)
  Widget _buildQuickComparisonSection() {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _showComparisonTable = !_showComparisonTable),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.table_chart_rounded, size: 14, color: Color(0xFF0284C7)),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'QUICK COMPARISON - 3 PIPE TYPES',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _showComparisonTable ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    size: 16,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          if (_showComparisonTable) ...[
            const Divider(height: 1),
            // Table Header
            Container(
              color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: const Row(
                children: [
                  Expanded(flex: 3, child: Text('Parameter', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text('PP-MD (Acoustic)', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)))),
                  Expanded(flex: 3, child: Text('High Chalk (1.90)', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)))),
                  Expanded(flex: 3, child: Text('Standard PVC', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                ],
              ),
            ),
            // Table Rows
            ...PipeComparisonMatrix.rows.map((row) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: widget.isDark ? const Color(0xFF1E293B).withValues(alpha: 0.6) : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(row.parameter, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(row.ppMdAcoustic, style: const TextStyle(fontSize: 7.8, color: Color(0xFF10B981))),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(row.highChalkLoaded, style: const TextStyle(fontSize: 7.8, color: Color(0xFFEF4444))),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(row.standardPvc, style: TextStyle(fontSize: 7.8, color: widget.isDark ? Colors.white70 : Colors.black87)),
                    ),
                  ],
                ),
              );
            }),
            // Mandatory Disclaimer Note
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                PipeComparisonMatrix.disclaimer,
                style: const TextStyle(fontSize: 7.5, color: Colors.grey, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTestCard(TestType test) {
    final isSelected = widget.activeTest == test;
    final res = widget.results[test];

    Color badgeColor = Colors.grey;
    String badgeText = 'IDLE';

    if (res != null) {
      if (test == TestType.densityMfrRing && widget.input.applicationArea == ApplicationArea.b) {
        badgeColor = const Color(0xFF0284C7);
        badgeText = 'N/A';
      } else {
        badgeColor = res.isPass ? const Color(0xFF15803D) : const Color(0xFFB91C1C);
        badgeText = res.isPass ? 'PASS' : 'FAIL';
      }
    } else if (widget.testState == TestRunState.running && isSelected) {
      badgeColor = const Color(0xFF0284C7);
      badgeText = 'TESTING';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: isSelected
          ? const Color(0xFF0284C7).withValues(alpha: 0.12)
          : (widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? const Color(0xFF0284C7) : (widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () => widget.onSelectTest(test),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      test.getCustomTitle(widget.input),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? const Color(0xFF0284C7) : (widget.isDark ? Colors.white : Colors.black87),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: badgeColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                test.getCustomSubtitle(widget.input),
                style: const TextStyle(fontSize: 9, color: Colors.grey),
              ),
              if (res != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (res.isPass ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    res.actualResultFormatted,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: res.isPass ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _exportCertifiedReport(BuildContext context) {
    final audit = FlowTestingPhysicsEngine.runFullAuditSuite(widget.input);
    final html = FlowTestingReportService.generateReportHtml(audit);
    openPrintableHtmlReport(html);
  }
}
