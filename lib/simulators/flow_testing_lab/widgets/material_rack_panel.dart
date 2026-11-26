import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/flow_testing_models.dart';
import '../services/flow_testing_physics_engine.dart';

/// Left-side Material Rack, User Controls & User Interactive Sliders Panel
class MaterialRackPanel extends StatefulWidget {
  final UserPipeInput input;
  final ValueChanged<UserPipeInput> onChanged;
  final bool isDark;
  final VoidCallback? onCollapse;

  const MaterialRackPanel({
    super.key,
    required this.input,
    required this.onChanged,
    required this.isDark,
    this.onCollapse,
  });

  @override
  State<MaterialRackPanel> createState() => _MaterialRackPanelState();
}

class _MaterialRackPanelState extends State<MaterialRackPanel> {
  static const List<String> _standardBrands = [
    'Huliot',
    'Supreme',
    'Astral',
    'Prince',
    'Ashirvad',
    'Finolex',
  ];

  late TextEditingController _brandController;
  late TextEditingController _batchController;
  late TextEditingController _sampleIdController;
  late TextEditingController _odController;
  late TextEditingController _wallController;
  late TextEditingController _densityController;
  late TextEditingController _mfrController;

  @override
  void initState() {
    super.initState();
    _brandController = TextEditingController(text: widget.input.brandName);
    _batchController = TextEditingController(text: widget.input.batchNo);
    _sampleIdController = TextEditingController(text: widget.input.sampleId);
    _odController = TextEditingController(text: widget.input.outerDiameter.toStringAsFixed(1));
    _wallController = TextEditingController(text: widget.input.wallThickness.toStringAsFixed(1));
    _densityController = TextEditingController(text: widget.input.density.toStringAsFixed(3));
    _mfrController = TextEditingController(text: widget.input.mfr.toStringAsFixed(2));
  }

  @override
  void didUpdateWidget(covariant MaterialRackPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.input.brandName != widget.input.brandName) {
      if (_brandController.text != widget.input.brandName) {
        _brandController.text = widget.input.brandName;
      }
    }
    if (oldWidget.input.batchNo != widget.input.batchNo) {
      if (_batchController.text != widget.input.batchNo) {
        _batchController.text = widget.input.batchNo;
      }
    }
    if (oldWidget.input.sampleId != widget.input.sampleId) {
      if (_sampleIdController.text != widget.input.sampleId) {
        _sampleIdController.text = widget.input.sampleId;
      }
    }
    if (oldWidget.input.outerDiameter != widget.input.outerDiameter) {
      _odController.text = widget.input.outerDiameter.toStringAsFixed(1);
    }
    if (oldWidget.input.wallThickness != widget.input.wallThickness) {
      _wallController.text = widget.input.wallThickness.toStringAsFixed(1);
    }
    if (oldWidget.input.density != widget.input.density) {
      _densityController.text = widget.input.density.toStringAsFixed(3);
    }
    if (oldWidget.input.mfr != widget.input.mfr) {
      _mfrController.text = widget.input.mfr.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _batchController.dispose();
    _sampleIdController.dispose();
    _odController.dispose();
    _wallController.dispose();
    _densityController.dispose();
    _mfrController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warnings = FlowTestingPhysicsEngine.validateUserInput(widget.input);

    return Container(
      width: 350,
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF131D31) : Colors.white,
        border: Border(
          right: BorderSide(
            color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Section Title: Material Rack
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.tune_rounded, size: 16, color: Color(0xFF0284C7)),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'USER CONTROLS & LIVE STRESS',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.5),
                    ),
                    Text(
                      'All Testing Controls in User Hands',
                      style: TextStyle(fontSize: 9.5, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (widget.onCollapse != null) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: 'Hide Controls Panel (Slide In)',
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
                          Icon(Icons.chevron_left_rounded, size: 16, color: Color(0xFF0284C7)),
                          Text(
                            'Hide',
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // BRAND / SAMPLE DETAILS SECTION (Top Section above Polypropylene Resin)
          _buildBrandSampleDetails(),
          const SizedBox(height: 12),

          // Material Rack Pellets & Hopper Visual
          _buildMaterialRackVisual(),
          const SizedBox(height: 12),

          // Pre-Test Validation Warnings Banner
          if (warnings.isNotEmpty) ...[
            ...warnings.map((w) => _buildWarningBanner(w)),
            const SizedBox(height: 10),
          ],

          // -----------------------------------------------------------------
          // SECTION A: USER INTERACTIVE STRESS SLIDERS WITH GREEN LINE LIMIT
          // -----------------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF0B1322) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.speed_rounded, size: 15, color: Color(0xFF0284C7)),
                    SizedBox(width: 6),
                    Text(
                      'APPLIED STRESS SLIDERS',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ],
                ),
                const Text(
                  'Green line shows Standard Limit. Increase to see real 3D failure!',
                  style: TextStyle(fontSize: 8.5, color: Colors.grey),
                ),
                const SizedBox(height: 10),

                // 1. Pressure Slider (0 to 20 Bar)
                _buildStandardSlider(
                  title: 'HYDROSTATIC PRESSURE',
                  value: widget.input.appliedPressureBar,
                  min: 0.0,
                  max: 20.0,
                  standardLimit: widget.input.standardLimitPressureBar,
                  unit: 'Bar',
                  isFailing: widget.input.appliedPressureBar > widget.input.failurePointPressureBar,
                  failureMsg: 'BURST RUPTURE @ ${widget.input.failurePointPressureBar.toStringAsFixed(1)} Bar (Applied: ${widget.input.appliedPressureBar.toStringAsFixed(1)} Bar)',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(appliedPressureBar: val));
                  },
                ),

                // 2. Temperature Slider (20 to 150 °C)
                _buildStandardSlider(
                  title: 'TEST TEMPERATURE',
                  value: widget.input.appliedTemperatureC,
                  min: 20.0,
                  max: 150.0,
                  standardLimit: widget.input.standardLimitTemperatureC,
                  unit: '°C',
                  isFailing: widget.input.appliedTemperatureC > widget.input.failurePointTemperatureC,
                  failureMsg: 'THERMAL MELT / SAG @ ${widget.input.failurePointTemperatureC.toStringAsFixed(0)}°C (Applied: ${widget.input.appliedTemperatureC.toStringAsFixed(0)}°C)',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(appliedTemperatureC: val));
                  },
                ),

                // 3. Drop Weight Slider (1 to 50 Kg)
                _buildStandardSlider(
                  title: 'DROP STRIKER WEIGHT',
                  value: widget.input.appliedStrikerWeightKg,
                  min: 1.0,
                  max: 50.0,
                  standardLimit: widget.input.standardLimitWeightKg,
                  unit: 'Kg',
                  isFailing: widget.input.appliedStrikerWeightKg > widget.input.failurePointWeightKg,
                  failureMsg: 'BRITTLE SHATTER / CRACK @ ${widget.input.failurePointWeightKg.toStringAsFixed(1)} Kg (Applied: ${widget.input.appliedStrikerWeightKg.toStringAsFixed(1)} Kg)',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(appliedStrikerWeightKg: val));
                  },
                ),

                // 4. Tensile Pull Force Slider (0 to 5000 N)
                _buildStandardSlider(
                  title: 'TENSILE PULL FORCE',
                  value: widget.input.appliedPullForceN,
                  min: 0.0,
                  max: 5000.0,
                  standardLimit: widget.input.standardLimitPullForceN,
                  unit: 'N',
                  isFailing: widget.input.appliedPullForceN > widget.input.failurePointPullForceN,
                  failureMsg: 'TENSILE NECK / SNAP (Applied: ${widget.input.appliedPullForceN.toStringAsFixed(0)} N)',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(appliedPullForceN: val));
                  },
                ),

                // 5. Test Time Slider (0 to 1000 Hours)
                _buildStandardSlider(
                  title: 'SUSTAINED TEST TIME',
                  value: widget.input.appliedTestTimeHours,
                  min: 0.0,
                  max: 1000.0,
                  standardLimit: widget.input.standardLimitTimeHours,
                  unit: 'Hours',
                  isFailing: false,
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(appliedTestTimeHours: val));
                  },
                ),

                // 6. Discharge Flow Slider (0 to 10 l/s)
                _buildStandardSlider(
                  title: 'FLOW DISCHARGE RATE (Q)',
                  value: widget.input.dischargeRateLps,
                  min: 0.0,
                  max: 10.0,
                  standardLimit: 2.0,
                  unit: 'l/s',
                  isFailing: widget.input.flowVelocityMps < 0.70,
                  failureMsg: 'VELOCITY < 0.70 m/s (Self-Cleansing Failed)',
                  onChanged: (val) {
                    final newV = (val / 10.0) * 2.2;
                    widget.onChanged(widget.input.copyWith(dischargeRateLps: val, flowVelocityMps: math.max(0.3, newV)));
                  },
                ),

                // 7. Slope Control Slider (0.5% to 5.0%)
                _buildStandardSlider(
                  title: 'GRADIENT / SLOPE CONTROL',
                  value: widget.input.slopePercent,
                  min: 0.5,
                  max: 5.0,
                  standardLimit: 1.0,
                  unit: '%',
                  isFailing: widget.input.isSlopeTooLow,
                  failureMsg: 'WATER STUCK / SLUGGISH (Slope < 1.0% - Risk of Sediment Blockage)',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(slopePercent: val));
                  },
                ),

                // 8. Support Spacing Slider (0.5 to 3.0 m)
                _buildStandardSlider(
                  title: 'BRACKET SUPPORT SPACING',
                  value: widget.input.supportSpacingM,
                  min: 0.5,
                  max: 3.0,
                  standardLimit: 1.2,
                  unit: 'm',
                  isFailing: widget.input.supportSpacingM > 1.2,
                  failureMsg: 'EXCESSIVE SPACING (>1.2m) - CATENARY SAG & PONDING RISK',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(supportSpacingM: val));
                  },
                ),

                // 9. Joint Angular Misalignment Slider (0.0 to 5.0°)
                _buildStandardSlider(
                  title: 'JOINT ANGULAR MISALIGNMENT',
                  value: widget.input.jointMisalignmentDeg,
                  min: 0.0,
                  max: 5.0,
                  standardLimit: 1.5,
                  unit: '°',
                  isFailing: widget.input.jointMisalignmentDeg > 1.5,
                  failureMsg: 'JOINT DEFLECTION > 1.5° - RUBBER RING PINCHED & LEAKING',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(jointMisalignmentDeg: val));
                  },
                ),

                // 10. Hot Water Temp Slider (20 to 95 °C)
                _buildStandardSlider(
                  title: 'HOT WATER EFFLUENT TEMP',
                  value: widget.input.hotWaterTempC,
                  min: 20.0,
                  max: 95.0,
                  standardLimit: widget.input.material == PipeMaterial.pvc ? 60.0 : 95.0,
                  unit: '°C',
                  isFailing: widget.input.material == PipeMaterial.pvc && widget.input.hotWaterTempC > 60.0,
                  failureMsg: 'PVC THERMAL OVERHEAT (>60°C Vicat Limit Exceeded)',
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(hotWaterTempC: val));
                  },
                ),

                // 11. Chemical Medium Selector
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CHEMICAL TEST MEDIUM', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: ['Neutral Water', 'Acid (pH 2)', 'Alkaline (pH 12)', 'Organic Solvents'].map((chem) {
                        final isSel = widget.input.chemicalType == chem;
                        return ChoiceChip(
                          label: Text(chem, style: const TextStyle(fontSize: 8.5)),
                          selected: isSel,
                          selectedColor: const Color(0xFF0284C7),
                          labelStyle: TextStyle(color: isSel ? Colors.white : (widget.isDark ? Colors.white70 : Colors.black87)),
                          onSelected: (val) {
                            if (val) widget.onChanged(widget.input.copyWith(chemicalType: chem));
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // FEATURE 4: 95°C HOT WATER - THERMAL EXPANSION MINI-PANEL
          _buildThermalExpansionClampPanel(),
          const SizedBox(height: 14),

          // -----------------------------------------------------------------
          // 3-LAYER CO-EX & DUAL BENCH TOGGLE CARD
          // -----------------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF0284C7).withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.layers_rounded, size: 14, color: Color(0xFF38BDF8)),
                        const SizedBox(width: 6),
                        Text(
                          widget.input.material == PipeMaterial.pp ? '3-LAYER PIPE STRUCTURE' : 'SINGLE LAYER PIPE',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (widget.input.material == PipeMaterial.pp)
                      Switch(
                        value: widget.input.showCutaway,
                        activeColor: const Color(0xFF38BDF8),
                        onChanged: (val) => widget.onChanged(widget.input.copyWith(showCutaway: val, showExplodedView: false)),
                      ),
                  ],
                ),
                if (widget.input.material == PipeMaterial.pp) ...[
                  Text(
                    'Cutaway Inspection: ${widget.input.showCutaway ? "ENABLED (Visible Layers)" : "DISABLED"}',
                    style: const TextStyle(fontSize: 8.5, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1. Outer Layer: ${widget.input.effectiveOuterLayerThicknessMm.toStringAsFixed(1)} mm - Outer PP - Protection\n'
                    '2. Middle Layer: ${widget.input.effectiveMiddleLayerThicknessMm.toStringAsFixed(1)} mm - Middle PP-MD - Sound + Stiffness\n'
                    '3. Inner Layer: ${widget.input.effectiveInnerLayerThicknessMm.toStringAsFixed(1)} mm - Inner - Abrasion Resistant + Smooth Flow\n'
                    '• Total Wall Thickness: ${widget.input.wallThickness.toStringAsFixed(1)} mm\n'
                    '• Integral Socket + EPDM Rubber Ring: ACTIVE',
                    style: const TextStyle(fontSize: 8.5, height: 1.3),
                  ),
                  const SizedBox(height: 6),

                  // Exploded View Controls
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            side: BorderSide(
                              color: widget.input.showExplodedView ? const Color(0xFF38BDF8) : Colors.grey,
                            ),
                          ),
                          onPressed: () {
                            widget.onChanged(widget.input.copyWith(
                              showExplodedView: !widget.input.showExplodedView,
                              showCutaway: false,
                            ));
                          },
                          icon: Icon(
                            widget.input.showExplodedView ? Icons.compress_rounded : Icons.view_in_ar_rounded,
                            size: 13,
                          ),
                          label: Text(
                            widget.input.showExplodedView ? 'Normal View' : 'Exploded View',
                            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.input.showExplodedView) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('Explode Dist:', style: TextStyle(fontSize: 8, color: Colors.grey)),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
                              trackHeight: 2,
                            ),
                            child: Slider(
                              value: widget.input.explodeDistancePct,
                              min: 0.0,
                              max: 100.0,
                              onChanged: (val) => widget.onChanged(widget.input.copyWith(explodeDistancePct: val)),
                            ),
                          ),
                        ),
                        Text('${widget.input.explodeDistancePct.toInt()}%', style: const TextStyle(fontSize: 8, color: Colors.grey)),
                      ],
                    ),
                  ],
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Single Layer - No 3-Layer System (${widget.input.material.code} Mono-wall ${widget.input.wallThickness.toStringAsFixed(1)} mm)',
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                InkWell(
                  onTap: () {
                    widget.onChanged(widget.input.copyWith(dualBenchActive: !widget.input.dualBenchActive));
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    decoration: BoxDecoration(
                      color: widget.input.dualBenchActive ? const Color(0xFF0284C7) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF38BDF8)),
                    ),
                    child: Center(
                      child: Text(
                        widget.input.dualBenchActive ? 'DUAL BENCH COMPARE: ACTIVE' : 'SIDE-BY-SIDE DUAL BURST COMPARE',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // -----------------------------------------------------------------
          // SECTION B: TEST CONDITIONS & STATISTICAL SAMPLING (23°C, 24h, Min 3)
          // -----------------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.science_rounded, size: 14, color: Color(0xFF10B981)),
                    SizedBox(width: 6),
                    Text('LAB CONDITIONING & SAMPLING', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('• Test Ambient Temperature: 23°C ± 2°C', style: TextStyle(fontSize: 9, color: Colors.grey)),
                const Text('• Conditioning: 24 Hours continuous', style: TextStyle(fontSize: 9, color: Colors.grey)),
                const Text('• Sample Quantity: Minimum 3 specimens', style: TextStyle(fontSize: 9, color: Colors.grey)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB91C1C).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'RULE: If 1 out of 3 samples fail -> Overall FAIL',
                    style: TextStyle(fontSize: 8.5, color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // -----------------------------------------------------------------
          // SECTION C: SPECIMEN DIMENSIONS & MATERIAL INPUTS
          // -----------------------------------------------------------------
          // 1. DN Size Selection Chips
          const Text('NOMINAL SIZE (DN)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [32, 40, 50, 75, 90, 110, 125, 160].map((dn) {
              final isSel = widget.input.dnSize == dn;
              return ChoiceChip(
                label: Text('DN $dn', style: TextStyle(fontSize: 10, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                selected: isSel,
                selectedColor: const Color(0xFF0284C7),
                labelStyle: TextStyle(color: isSel ? Colors.white : (widget.isDark ? Colors.white70 : Colors.black87)),
                onSelected: (val) {
                  if (val) {
                    final std = StandardsDatabase.getPPStandard(dn);
                    widget.onChanged(
                      widget.input.copyWith(
                        dnSize: dn,
                        outerDiameter: dn.toDouble(),
                        wallThickness: std.s16WallMin,
                      ),
                    );
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // 2. Application Area (B vs BD)
          const Text('APPLICATION AREA CODE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildAreaCard(
                  code: 'Area B',
                  sub: 'Inside Building (Suspended)',
                  isSelected: widget.input.applicationArea == ApplicationArea.b,
                  onTap: () => widget.onChanged(widget.input.copyWith(applicationArea: ApplicationArea.b)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAreaCard(
                  code: 'Area BD',
                  sub: 'Buried in Ground (SN ≥ 4)',
                  isSelected: widget.input.applicationArea == ApplicationArea.bd,
                  onTap: () => widget.onChanged(widget.input.copyWith(applicationArea: ApplicationArea.bd)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3. Material Type / Grade Dropdown
          const Text('MATERIAL GRADE / POLYMER TYPE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 6),
          _buildMaterialTypeDropdown(),
          const SizedBox(height: 14),

          // 4. Pipe Series (S 16, S 14, S 20)
          const Text('PIPE SERIES (S)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'S 16', label: Text('S 16 (Std)', style: TextStyle(fontSize: 10))),
              ButtonSegment(value: 'S 14', label: Text('S 14 (Heavy)', style: TextStyle(fontSize: 10))),
              ButtonSegment(value: 'S 20', label: Text('S 20 (Area B)', style: TextStyle(fontSize: 10))),
            ],
            selected: {widget.input.pipeSeries},
            onSelectionChanged: (val) {
              final newSeries = val.first;
              final std = StandardsDatabase.getPPStandard(widget.input.dnSize);
              double newT = std.s16WallMin;
              if (newSeries == 'S 14') newT = std.s14WallMin;
              if (newSeries == 'S 20') newT = std.s20WallMin;
              widget.onChanged(widget.input.copyWith(pipeSeries: newSeries, wallThickness: newT));
            },
          ),
          const SizedBox(height: 14),

          // 5. Outer Diameter & Wall Thickness Fields
          Row(
            children: [
              Expanded(
                child: _buildNumField(
                  label: 'Outer Diam (OD mm)',
                  controller: _odController,
                  onChanged: (val) {
                    final d = double.tryParse(val);
                    if (d != null && d > 0) widget.onChanged(widget.input.copyWith(outerDiameter: d));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNumField(
                  label: 'Wall Thick (t mm)',
                  controller: _wallController,
                  onChanged: (val) {
                    final d = double.tryParse(val);
                    if (d != null && d > 0) widget.onChanged(widget.input.copyWith(wallThickness: d));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 6. Density & MFR Fields
          if (widget.input.material == PipeMaterial.pvc) ...[
            _buildNumField(
              label: 'Density (g/cm³) [IS 4985: 1.35–1.46]',
              controller: _densityController,
              onChanged: (val) {
                final d = double.tryParse(val);
                if (d != null && d > 0) widget.onChanged(widget.input.copyWith(density: d));
              },
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: _buildNumField(
                    label: 'Density (g/cm³)',
                    controller: _densityController,
                    onChanged: (val) {
                      final d = double.tryParse(val);
                      if (d != null && d > 0) widget.onChanged(widget.input.copyWith(density: d));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumField(
                    label: 'MFR (g/10min)',
                    controller: _mfrController,
                    onChanged: (val) {
                      final d = double.tryParse(val);
                      if (d != null && d >= 0) widget.onChanged(widget.input.copyWith(mfr: d));
                    },
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),

          // 7. Batch No.
          _buildTextField(
            label: 'Production Batch / Lot No.',
            controller: _batchController,
            onChanged: (val) {
              widget.onChanged(widget.input.copyWith(batchNo: val));
            },
          ),
          const SizedBox(height: 16),

          // Quick Standard Presets Bar
          const Text('LOAD STANDARD DEFAULTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              OutlinedButton(
                onPressed: () => widget.onChanged(UserPipeInput.defaultPPCopolymer()),
                child: const Text('PP-Copolymer', style: TextStyle(fontSize: 10)),
              ),
              OutlinedButton(
                onPressed: () => widget.onChanged(UserPipeInput.defaultPPH()),
                child: const Text('PP-H (Homopolymer)', style: TextStyle(fontSize: 10)),
              ),
              OutlinedButton(
                onPressed: () => widget.onChanged(UserPipeInput.defaultPPMD()),
                child: const Text('PP-MD (Mineral)', style: TextStyle(fontSize: 10)),
              ),
              OutlinedButton(
                onPressed: () => widget.onChanged(UserPipeInput.defaultPurePP()),
                child: const Text('Pure PP', style: TextStyle(fontSize: 10)),
              ),
              OutlinedButton(
                onPressed: () => widget.onChanged(UserPipeInput.defaultPVC()),
                child: const Text('PVC-U', style: TextStyle(fontSize: 10)),
              ),
              OutlinedButton(
                onPressed: () => widget.onChanged(UserPipeInput.defaultHDPE()),
                child: const Text('HDPE PE100', style: TextStyle(fontSize: 10)),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                ),
                onPressed: () => widget.onChanged(
                  UserPipeInput.defaultPurePP().copyWith(
                    materialType: 'High Chalk Loaded PP (1.90 g/cm³)',
                    density: 1.900,
                    appliedStrikerWeightKg: 10.0,
                    appliedPressureBar: 8.0,
                  ),
                ),
                child: const Text('High Chalk Fail (1.900 g/cm³)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStandardSlider({
    required String title,
    required double value,
    required double min,
    required double max,
    required double standardLimit,
    required String unit,
    required ValueChanged<double> onChanged,
    required bool isFailing,
    String? failureMsg,
  }) {
    final double normLimit = ((standardLimit - min) / (max - min)).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isFailing
            ? const Color(0xFFB91C1C).withValues(alpha: 0.12)
            : (widget.isDark ? const Color(0xFF0F172A) : Colors.white),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isFailing ? const Color(0xFFEF4444) : (widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
          width: isFailing ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isFailing ? const Color(0xFFEF4444) : const Color(0xFF0284C7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${value.toStringAsFixed(value < 10 ? 2 : 0)} $unit',
                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Std Limit: ${standardLimit.toStringAsFixed(standardLimit < 10 ? 1 : 0)} $unit (Green Marker)',
                  style: const TextStyle(fontSize: 8.5, color: Color(0xFF10B981), fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final double trackWidth = constraints.maxWidth - 24;
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      trackHeight: 3,
                      activeTrackColor: isFailing ? const Color(0xFFEF4444) : const Color(0xFF0284C7),
                    ),
                    child: Slider(
                      value: value.clamp(min, max),
                      min: min,
                      max: max,
                      onChanged: onChanged,
                    ),
                  ),
                  Positioned(
                    left: 12 + normLimit * trackWidth,
                    top: 10,
                    bottom: 10,
                    child: IgnorePointer(
                      child: Container(
                        width: 2.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.8), blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (isFailing && failureMsg != null) ...[
            Text(
              failureMsg,
              style: const TextStyle(fontSize: 8.5, color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBrandSampleDetails() {
    final String currentBrand = widget.input.brandName.trim();
    final bool hasBrand = currentBrand.isNotEmpty;

    // Determine current dropdown value
    final String dropdownValue;
    if (currentBrand.isEmpty) {
      dropdownValue = '';
    } else if (_standardBrands.contains(currentBrand)) {
      dropdownValue = currentBrand;
    } else {
      dropdownValue = 'Custom / Other';
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.badge_rounded, size: 15, color: Color(0xFF0284C7)),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'BRAND / SAMPLE DETAILS',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: hasBrand ? const Color(0xFF0284C7).withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  hasBrand ? 'BRANDED' : 'UNBRANDED',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: hasBrand ? const Color(0xFF0284C7) : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          const Text(
            'Chain-of-Custody & Laboratory Sample Identification',
            style: TextStyle(fontSize: 8.5, color: Colors.grey),
          ),
          const SizedBox(height: 10),

          // Brand Name Dropdown
          const Text('Brand Name (Preset Dropdown):', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border.all(color: widget.isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(6),
              color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: dropdownValue,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark ? Colors.white : Colors.black87,
                ),
                dropdownColor: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Unbranded / None (No Brand Claimed)', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                  ),
                  ..._standardBrands.map((b) => DropdownMenuItem(
                    value: b,
                    child: Text(b),
                  )),
                  const DropdownMenuItem(
                    value: 'Custom / Other',
                    child: Text('Custom / Other (Free Text Input)'),
                  ),
                ],
                onChanged: (val) {
                  if (val == null) return;
                  if (val == '') {
                    _brandController.text = '';
                    widget.onChanged(widget.input.copyWith(brandName: ''));
                  } else if (val == 'Custom / Other') {
                    if (_standardBrands.contains(_brandController.text)) {
                      _brandController.text = '';
                      widget.onChanged(widget.input.copyWith(brandName: ''));
                    }
                  } else {
                    _brandController.text = val;
                    widget.onChanged(widget.input.copyWith(brandName: val));
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Free Text Input for Brand Name
          _buildTextField(
            label: 'Brand Name (Free Text Input)',
            controller: _brandController,
            onChanged: (val) {
              widget.onChanged(widget.input.copyWith(brandName: val));
            },
          ),
          const SizedBox(height: 8),

          // Live Header Preview Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: hasBrand ? const Color(0xFF0284C7).withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: hasBrand ? const Color(0xFF0284C7).withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasBrand
                      ? 'PDF Header: "Brand: $currentBrand - Tested Sample"'
                      : 'PDF Header: "General / Unbranded Sample - No Brand Claimed"',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: hasBrand ? const Color(0xFF0284C7) : (widget.isDark ? Colors.white70 : Colors.black87),
                  ),
                ),
                if (hasBrand)
                  const Text(
                    'Statutory line: "Result is for this tested sample only"',
                    style: TextStyle(fontSize: 8, color: Color(0xFFB45309), fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Batch No & Sample ID Fields
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Batch No.',
                  controller: _batchController,
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(batchNo: val));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(
                  label: 'Sample ID',
                  controller: _sampleIdController,
                  onChanged: (val) {
                    widget.onChanged(widget.input.copyWith(sampleId: val));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRackVisual() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: widget.input.material == PipeMaterial.pp
                      ? const Color(0xFF0284C7)
                      : (widget.input.material == PipeMaterial.pvc ? const Color(0xFF64748B) : const Color(0xFF0F172A)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.grain, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.input.material.fullName} Resin',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                    Text(
                      widget.input.material.standardCode,
                      style: const TextStyle(fontSize: 9, color: Color(0xFF0284C7), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.input.material.applicationSummary,
            style: TextStyle(
              fontSize: 9.5,
              color: widget.isDark ? Colors.white60 : Colors.black54,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(InputValidationWarning w) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: w.isCritical ? const Color(0xFFB91C1C).withValues(alpha: 0.15) : const Color(0xFFF59E0B).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: w.isCritical ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: w.isCritical ? const Color(0xFFEF4444) : const Color(0xFFF59E0B)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              w.message,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: w.isCritical ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaCard({
    required String code,
    required String sub,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF0284C7).withValues(alpha: 0.15)
              : (widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? const Color(0xFF0284C7) : (widget.isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              code,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: isSelected ? const Color(0xFF0284C7) : (widget.isDark ? Colors.white : Colors.black87),
              ),
            ),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(fontSize: 8.5, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialTypeDropdown() {
    List<String> options;
    if (widget.input.material == PipeMaterial.pp) {
      options = ['PP-Copolymer', 'PP-H (Homopolymer)', 'PP-MD (Mineral Filled)', 'Pure PP'];
    } else if (widget.input.material == PipeMaterial.pvc) {
      options = ['PVC-U Type B', 'PVC-U Type A'];
    } else {
      options = ['PE100 (MRS 10)', 'PE80 (MRS 8)'];
    }

    final currentVal = options.contains(widget.input.materialType) ? widget.input.materialType : options.first;

    return DropdownButtonFormField<String>(
      value: currentVal,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      ),
      items: options.map((opt) {
        return DropdownMenuItem(value: opt, child: Text(opt, style: const TextStyle(fontSize: 11)));
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          double newDensity = widget.input.density;
          if (val == 'PP-MD (Mineral Filled)') newDensity = 1.250;
          if (val == 'Pure PP') newDensity = 0.910;
          if (val == 'PP-Copolymer' || val == 'PP-H (Homopolymer)') newDensity = 0.905;
          widget.onChanged(widget.input.copyWith(materialType: val, density: newDensity));
        }
      },
    );
  }

  Widget _buildNumField({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  /// FEATURE 4: 95°C Hot Water - Thermal Expansion Mini-Panel
  Widget _buildThermalExpansionClampPanel() {
    final double alpha = widget.input.thermalExpansionAlpha;
    final double length = widget.input.pipeLengthM;
    final double temp = widget.input.hotWaterTempC;
    final double deltaT = widget.input.thermalDeltaT;
    final double deltaL = widget.input.thermalElongationMm;
    final double deltaLCm = widget.input.thermalElongationCm;
    final bool isAcousticRubber = widget.input.clampIsAcousticRubber;
    final bool hasBuckling = widget.input.hasThermalBuckling;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasBuckling
              ? const Color(0xFFEF4444)
              : (isAcousticRubber ? const Color(0xFF10B981) : const Color(0xFFF59E0B)),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.thermostat_rounded,
                size: 16,
                color: hasBuckling ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  '95°C HOT WATER - THERMAL EXPANSION',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Formula: ΔL (mm) = α × L (m) × ΔT (°C)',
            style: TextStyle(fontSize: 8.5, fontFamily: 'monospace', color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Live Metrics Display Card
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (hasBuckling ? const Color(0xFFEF4444) : const Color(0xFF10B981)).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: hasBuckling ? const Color(0xFFEF4444).withValues(alpha: 0.3) : const Color(0xFF10B981).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('THERMAL ELONGATION (ΔL)', style: TextStyle(fontSize: 7.5, color: Colors.grey, fontWeight: FontWeight.bold)),
                    Text(
                      '${deltaL.toStringAsFixed(1)} mm  (${deltaLCm.toStringAsFixed(2)} cm)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: hasBuckling ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('α = ${alpha.toStringAsFixed(2)} mm/m/K', style: const TextStyle(fontSize: 8, color: Colors.grey)),
                    Text('ΔT = ${deltaT.toStringAsFixed(0)}°C (T - 23°C)', style: const TextStyle(fontSize: 8, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Pipe Length L Slider (1-10 m)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pipe Length (L):', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
              Text('${length.toStringAsFixed(1)} m', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              trackHeight: 2.5,
              activeTrackColor: const Color(0xFF0284C7),
            ),
            child: Slider(
              value: length.clamp(1.0, 10.0),
              min: 1.0,
              max: 10.0,
              divisions: 18,
              onChanged: (val) => widget.onChanged(widget.input.copyWith(pipeLengthM: val)),
            ),
          ),

          // Water Temp Slider (20-95°C)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Water Temp (T):', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
              Text('${temp.toStringAsFixed(0)} °C  (Ref: 23°C Room)', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              trackHeight: 2.5,
              activeTrackColor: const Color(0xFFF59E0B),
            ),
            child: Slider(
              value: temp.clamp(20.0, 95.0),
              min: 20.0,
              max: 95.0,
              divisions: 75,
              onChanged: (val) => widget.onChanged(widget.input.copyWith(hotWaterTempC: val)),
            ),
          ),

          const SizedBox(height: 4),
          const Text('CLAMP MODE:', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 4),

          // Clamp Mode Toggle Row
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Fixed Clamp (Wrong)', style: TextStyle(fontSize: 8)),
                  selected: !isAcousticRubber,
                  selectedColor: const Color(0xFFEF4444),
                  labelStyle: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: !isAcousticRubber ? Colors.white : (widget.isDark ? Colors.white70 : Colors.black87),
                  ),
                  onSelected: (val) {
                    if (val) widget.onChanged(widget.input.copyWith(clampIsAcousticRubber: false));
                  },
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Acoustic Rubber (Correct)', style: TextStyle(fontSize: 8)),
                  selected: isAcousticRubber,
                  selectedColor: const Color(0xFF10B981),
                  labelStyle: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: isAcousticRubber ? Colors.white : (widget.isDark ? Colors.white70 : Colors.black87),
                  ),
                  onSelected: (val) {
                    if (val) widget.onChanged(widget.input.copyWith(clampIsAcousticRubber: true));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Clamp Status Warning / Safe Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: (hasBuckling ? const Color(0xFFEF4444) : const Color(0xFF10B981)).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: hasBuckling ? const Color(0xFFEF4444) : const Color(0xFF10B981),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hasBuckling ? Icons.warning_rounded : Icons.check_circle_rounded,
                  size: 14,
                  color: hasBuckling ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hasBuckling
                        ? 'Buckling Risk - No Movement Allowed'
                        : 'Safe - Movement Allowed + Noise Absorbed',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                      color: hasBuckling ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Recommended Clamp Spacing
          Text(
            'Recommended Spacing: ${widget.input.recommendedClampSpacing}',
            style: const TextStyle(fontSize: 8, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
