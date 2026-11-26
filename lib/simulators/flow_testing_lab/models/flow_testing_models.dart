import 'dart:math' as math;

/// Supported pipe polymer materials
enum PipeMaterial {
  pp('PP', 'Polypropylene', 'BS EN 1451-1:1998', 'Soil & waste discharge within building structure'),
  pvc('PVC', 'Unplasticized Polyvinyl Chloride', 'IS 4985 / EN 1401', 'Potable water & drainage pressure / non-pressure'),
  hdpe('HDPE', 'High Density Polyethylene (PE100)', 'ISO 4427 / EN 1519', 'Underground & above-ground pressure conveyance');

  final String code;
  final String fullName;
  final String standardCode;
  final String applicationSummary;

  const PipeMaterial(this.code, this.fullName, this.standardCode, this.applicationSummary);
}

/// Application area designation per BS EN 1451-1
enum ApplicationArea {
  b('B', 'Inside building structure and outside attached to wall'),
  bd('BD', 'Inside buildings AND buried in ground within building structure (SN ≥ 4 kN/m²)');

  final String code;
  final String description;

  const ApplicationArea(this.code, this.description);
}

/// Tests performed on the combined test bench and flow laboratory
enum TestType {
  hydrostatic(
    'Hydrostatic Pressure Test',
    'BS EN 1451-1:1998 / IS 4985 / ISO 4427',
    'Resistance to internal hydrostatic water pressure at elevated temperature',
  ),
  tensile(
    'Tensile Test (UTM)',
    'ISO 527-1 / ISO 527-2 / ISO 6259',
    'Tensile yield strength & percentage elongation at break',
  ),
  impact(
    'Falling Weight Impact Test',
    'EN 744 / BS EN 1451-1 Cl. 7.1 Table 9 & 10',
    'Resistance to external blows by round-the-clock striker method at 0°C',
  ),
  vicatOit(
    'Thermal Stability (Vicat / OIT / Reversion)',
    'EN 728 (OIT) / EN 743 (Reversion) / IS 4985 Cl. 10.2 (Vicat)',
    'Oxidation induction time (OIT ≥ 8 min), longitudinal reversion (≤ 2%) & Vicat softening',
  ),
  densityMfrRing(
    'Density, Filler & Ring Stiffness (BD)',
    'ISO 1183 (Density) / ISO 1133 (MFR) / EN ISO 9969 (Ring Stiffness)',
    'Base polymer density, filler classification, MFR and ring stiffness (SN ≥ 4 kN/m²)',
  ),
  flowHydraulics(
    'Flow Hydraulics & Self-Cleansing Test',
    'BS EN 12056-2 / BS EN 1451-1 Cl. 6',
    'Discharge flow capacity, self-cleansing velocity (≥ 0.7 m/s) and water trap seal retention',
  ),
  jointLeak(
    'Joint Tightness & Leak Test',
    'EN 1053 / EN 1277',
    'Resistance of elastomeric socket joints to internal hydrostatic pressure of 0.5 Bar for 15 Min',
  ),
  acoustic(
    'Acoustic Performance Test',
    'EN 14366',
    'Laboratory measurement of airborne & structure-borne sound from waste water installations',
  ),
  installationMistake(
    'Installation Mistake & Sag Test',
    'EN 1277 / DIN EN 12056-5',
    'Evaluation of support spacing catenary sag and angular socket joint misalignment leakage',
  ),
  chemicalHotWater(
    'Chemical & Hot Water Resistance Test',
    'EN 476 / ISO/TR 10358',
    'Hot effluent resistance (20-95°C) and durability against harsh chemical effluents (pH 2-12)',
  ),
  dualBenchCompare(
    'Side-by-Side Dual Burst Compare',
    'ISO 1167 / EN 1451-1 Cl. 7',
    'Synchronous dual-bench comparative pressurization: 3-Layer PP-MD vs Standard Single-Layer pipe',
  );

  final String title;
  final String standardRef;
  final String description;

  const TestType(this.title, this.standardRef, this.description);

  /// Dynamic test title reflecting selected material and application area
  String getCustomTitle(UserPipeInput input) {
    if (this == TestType.densityMfrRing) {
      if (input.material == PipeMaterial.pvc) {
        return input.applicationArea == ApplicationArea.bd
            ? 'Density & Vicat + Ring Stiffness (BD)'
            : 'Density & Vicat';
      } else {
        return input.applicationArea == ApplicationArea.bd
            ? 'Density, MFR & Ring Stiffness (BD)'
            : 'Density & MFR';
      }
    }
    return title;
  }

  /// Dynamic test subtitle reflecting selected standard and Ring Stiffness applicability
  String getCustomSubtitle(UserPipeInput input) {
    if (this == TestType.densityMfrRing) {
      if (input.material == PipeMaterial.pvc) {
        return input.applicationArea == ApplicationArea.bd
            ? 'IS 4985 / ISO 306 & EN ISO 9969 (SN ≥ 4 kN/m²)'
            : 'IS 4985 / ISO 306 (Area B: Ring Stiffness N/A)';
      } else {
        return input.applicationArea == ApplicationArea.bd
            ? 'ISO 1183, ISO 1133 & EN ISO 9969 (SN ≥ 4 kN/m²)'
            : 'ISO 1183, ISO 1133 (Area B: Ring Stiffness N/A)';
      }
    }
    return standardRef;
  }
}

/// Status of test run
enum TestRunState {
  idle,
  running,
  passed,
  failed,
}

/// Physical Failure Mode of 3D Pipe under extreme user-applied stress
enum PipeFailureMode {
  none,
  burst,               // High Pressure Burst (P_applied > P_burst)
  melt,                // High Temperature Thermal Sag / Melting (T_applied > T_vicat)
  crack,               // High Striker Weight Brittle Shatter / Crack (W_applied > W_crit)
  necking,             // High Pull Force Ultimate Yield Snap
  jointLeak,           // Joint Seal Failure (P > 0.5 Bar or displacement or angular misalignment)
  excessiveSag,        // Installation Support Spacing Sag > 5 mm
  chemicalDegradation, // Chemical attack & thermal softening / discoloration
  thermalBuckling,     // Fixed clamp blocking thermal elongation causing lateral pipe buckling
}

/// Individual Specimen Result for Minimum 3 Samples
class IndividualSpecimenResult {
  final int specimenNumber; // 1, 2, 3
  final double measuredValue;
  final bool isPass;
  final String observation;

  const IndividualSpecimenResult({
    required this.specimenNumber,
    required this.measuredValue,
    required this.isPass,
    required this.observation,
  });
}

/// Standard dimensional specification for a nominal diameter
class StandardPipeDimension {
  final int dn;
  final double odMin;
  final double odMax;
  final double s16WallMin;
  final double s16WallMax;
  final double s14WallMin;
  final double s14WallMax;
  final double s20WallMin;
  final double s20WallMax;
  final double strikerMassKg;
  final double strikerDropHeightMm;

  const StandardPipeDimension({
    required this.dn,
    required this.odMin,
    required this.odMax,
    required this.s16WallMin,
    required this.s16WallMax,
    required this.s14WallMin,
    required this.s14WallMax,
    required this.s20WallMin,
    required this.s20WallMax,
    required this.strikerMassKg,
    required this.strikerDropHeightMm,
  });

  double get nominalOd => dn.toDouble();
}

/// Standards database with locked specifications per BS EN 1451-1:1998, IS 4985 & ISO 4427
class StandardsDatabase {
  /// Table 1 & Table 3 metric dimensions from BS EN 1451-1:1998
  static const Map<int, StandardPipeDimension> ppMetricTable = {
    32: StandardPipeDimension(
      dn: 32,
      odMin: 32.0,
      odMax: 32.3,
      s16WallMin: 1.8,
      s16WallMax: 2.2,
      s14WallMin: 1.8,
      s14WallMax: 3.0,
      s20WallMin: 1.8,
      s20WallMax: 2.2,
      strikerMassKg: 0.5,
      strikerDropHeightMm: 600,
    ),
    40: StandardPipeDimension(
      dn: 40,
      odMin: 40.0,
      odMax: 40.3,
      s16WallMin: 1.8,
      s16WallMax: 2.2,
      s14WallMin: 1.8,
      s14WallMax: 3.0,
      s20WallMin: 1.8,
      s20WallMax: 2.2,
      strikerMassKg: 0.5,
      strikerDropHeightMm: 800,
    ),
    50: StandardPipeDimension(
      dn: 50,
      odMin: 50.0,
      odMax: 50.3,
      s16WallMin: 1.8,
      s16WallMax: 2.2,
      s14WallMin: 1.8,
      s14WallMax: 3.0,
      s20WallMin: 1.8,
      s20WallMax: 2.2,
      strikerMassKg: 0.5,
      strikerDropHeightMm: 1000,
    ),
    75: StandardPipeDimension(
      dn: 75,
      odMin: 75.0,
      odMax: 75.3,
      s16WallMin: 2.3,
      s16WallMax: 2.8,
      s14WallMin: 2.6,
      s14WallMax: 3.1,
      s20WallMin: 1.9,
      s20WallMax: 2.3,
      strikerMassKg: 0.8,
      strikerDropHeightMm: 1000,
    ),
    90: StandardPipeDimension(
      dn: 90,
      odMin: 90.0,
      odMax: 90.3,
      s16WallMin: 2.8,
      s16WallMax: 3.3,
      s14WallMin: 3.1,
      s14WallMax: 3.7,
      s20WallMin: 2.2,
      s20WallMax: 2.7,
      strikerMassKg: 0.8,
      strikerDropHeightMm: 1200,
    ),
    110: StandardPipeDimension(
      dn: 110,
      odMin: 110.0,
      odMax: 110.4,
      s16WallMin: 3.4,
      s16WallMax: 4.0,
      s14WallMin: 3.8,
      s14WallMax: 4.4,
      s20WallMin: 2.7,
      s20WallMax: 3.2,
      strikerMassKg: 1.0,
      strikerDropHeightMm: 1600,
    ),
    125: StandardPipeDimension(
      dn: 125,
      odMin: 125.0,
      odMax: 125.4,
      s16WallMin: 3.9,
      s16WallMax: 4.5,
      s14WallMin: 4.3,
      s14WallMax: 5.0,
      s20WallMin: 3.1,
      s20WallMax: 3.7,
      strikerMassKg: 1.25,
      strikerDropHeightMm: 2000,
    ),
    160: StandardPipeDimension(
      dn: 160,
      odMin: 160.0,
      odMax: 160.5,
      s16WallMin: 4.9,
      s16WallMax: 5.6,
      s14WallMin: 5.5,
      s14WallMax: 6.3,
      s20WallMin: 3.9,
      s20WallMax: 4.5,
      strikerMassKg: 1.6,
      strikerDropHeightMm: 2000,
    ),
  };

  /// Returns standard dimension for DN
  static StandardPipeDimension getPPStandard(int dn) {
    return ppMetricTable[dn] ?? ppMetricTable[110]!;
  }
}

/// User live input parameters for the tested specimen with full user slider controls
class UserPipeInput {
  final PipeMaterial material;
  final String materialType; // PP-H, PP-Copolymer, PP-MD, Pure PP, PVC-U Type B, PE100
  final int dnSize; // 32, 40, 50, 75, 90, 110, 125, 160
  final ApplicationArea applicationArea; // B or BD
  final double outerDiameter; // mm
  final double wallThickness; // mm
  final double density; // g/cm³
  final double mfr; // g/10 min
  final String mfrClass; // MFR-A (<=0.3), MFR-B (0.3-0.6), MFR-C (0.6-0.9), MFR-D (0.9-1.5)
  final String batchNo;
  final String pipeSeries; // S 16, S 14, S 20

  // -------------------------------------------------------------------------
  // BRAND & SAMPLE TRACKING (Left Panel & PDF Chain of Custody)
  // -------------------------------------------------------------------------
  final String brandName;                // Brand Name (empty string if unbranded)
  final String sampleId;                 // Specimen Tracking ID (default: 'SMP-01')

  // -------------------------------------------------------------------------
  // USER LIVE SLIDER CONTROLS (0-20 Bar, 20-150°C, 1-50 Kg, 0-5000 N, 0-1000h)
  // -------------------------------------------------------------------------
  final double appliedPressureBar;       // Slider: 0 to 20 Bar
  final double appliedTemperatureC;      // Slider: 20 to 150 °C
  final double appliedStrikerWeightKg;   // Slider: 1 to 50 Kg
  final double appliedPullForceN;        // Slider: 0 to 5000 N
  final double appliedTestTimeHours;     // Slider: 0 to 1000 Hours

  // -------------------------------------------------------------------------
  // TEST CONDITIONS & SAMPLING (23°C ± 2, 24h conditioning, Batch, Min 3 samples)
  // -------------------------------------------------------------------------
  final double testTemperatureAmbientC;  // 23.0 °C (±2)
  final double conditioningHours;        // 24.0 Hours
  final int batchSize;                   // e.g. 2500 pipes
  final int sampleQuantity;              // Minimum 3 samples (1/3 fail = Overall FAIL)

  // -------------------------------------------------------------------------
  // FLOW TESTS & JOINT LEAK TEST (Discharge, Velocity >= 0.7 m/s, Trap Loss, 0.5 Bar / 15m)
  // -------------------------------------------------------------------------
  final double dischargeRateLps;         // Discharge flow l/s
  final double flowVelocityMps;          // Flow velocity m/s (Standard limit >= 0.7 m/s)
  final double trapSealLossMm;           // Trap seal loss mm (Limit <= 25 mm)
  final double jointTestPressureBar;     // 0.5 Bar
  final double jointTestDurationMin;     // 15.0 Min

  // -------------------------------------------------------------------------
  // 3-LAYER PIPE STRUCTURE & SOCKET WITH RUBBER RING
  // -------------------------------------------------------------------------
  final bool isThreeLayer;               // 3-Layer Pipe (Outer, Middle PP-MD, Inner)
  final double outerLayerThicknessMm;    // Outer protective layer (e.g. 0.70 mm)
  final double middleLayerThicknessMm;   // Middle acoustic PP-MD mineral layer (e.g. 2.00 mm)
  final double innerLayerThicknessMm;    // Inner ultra-smooth hydraulic layer (e.g. 0.70 mm)
  final bool hasSocket;                  // Integral socket bell mouth
  final bool hasRubberRing;              // EPDM rubber lip sealing ring
  final bool showCutaway;                // Cutaway 3D cross section mode
  final bool showExplodedView;           // 3D Exploded Layer Peel-off mode
  final double explodeDistancePct;       // Explode Distance 0 to 100%

  // -------------------------------------------------------------------------
  // SLOPE CONTROL & REAL WATER DYNAMICS (0.5% to 5.0%)
  // -------------------------------------------------------------------------
  final double slopePercent;             // Slope gradient: 0.5% to 5.0%

  // -------------------------------------------------------------------------
  // INSTALLATION MISTAKE CONTROLS (Support Spacing & Joint Misalignment)
  // -------------------------------------------------------------------------
  final double supportSpacingM;          // Clamp support spacing: 0.5 to 3.0 m (std <= 1.2 m)
  final double jointMisalignmentDeg;     // Socket angular misalignment: 0.0 to 5.0° (std <= 1.5°)
  final bool clampIsAcousticRubber;      // Acoustic Rubber Clamp (true = correct) vs Fixed Rigid Metal Clamp (false = wrong)
  final double pipeLengthM;              // Installed Pipe Length: 1.0 to 10.0 m (default 3.0 m)

  // -------------------------------------------------------------------------
  // CHEMICAL & HOT WATER TEST CONTROLS (20-95°C & Effluent Type)
  // -------------------------------------------------------------------------
  final double hotWaterTempC;            // Water temp: 20 to 95 °C
  final String chemicalType;             // Neutral, Acid, Detergent, Solvent

  // -------------------------------------------------------------------------
  // SIDE-BY-SIDE DUAL BENCH COMPARE
  // -------------------------------------------------------------------------
  final bool dualBenchActive;            // Whether dual bench side-by-side mode is active
  final double dualBenchRampPressureBar; // Synchronous comparative pressure ramp

  const UserPipeInput({
    required this.material,
    required this.materialType,
    required this.dnSize,
    required this.applicationArea,
    required this.outerDiameter,
    required this.wallThickness,
    required this.density,
    required this.mfr,
    required this.mfrClass,
    required this.batchNo,
    this.brandName = '',
    this.sampleId = 'SMP-01',
    this.pipeSeries = 'S 16',
    this.appliedPressureBar = 2.64,
    this.appliedTemperatureC = 80.0,
    this.appliedStrikerWeightKg = 1.0,
    this.appliedPullForceN = 2500.0,
    this.appliedTestTimeHours = 140.0,
    this.testTemperatureAmbientC = 23.0,
    this.conditioningHours = 24.0,
    this.batchSize = 2500,
    this.sampleQuantity = 3,
    this.dischargeRateLps = 3.2,
    this.flowVelocityMps = 0.85,
    this.trapSealLossMm = 8.0,
    this.jointTestPressureBar = 0.5,
    this.jointTestDurationMin = 15.0,
    this.isThreeLayer = true,
    this.outerLayerThicknessMm = 0.70,
    this.middleLayerThicknessMm = 2.00,
    this.innerLayerThicknessMm = 0.70,
    this.hasSocket = true,
    this.hasRubberRing = true,
    this.showCutaway = true,
    this.showExplodedView = false,
    this.explodeDistancePct = 50.0,
    this.slopePercent = 1.5,
    this.supportSpacingM = 1.0,
    this.jointMisalignmentDeg = 0.5,
    this.clampIsAcousticRubber = true,
    this.pipeLengthM = 3.0,
    this.hotWaterTempC = 65.0,
    this.chemicalType = 'Neutral Water',
    this.dualBenchActive = false,
    this.dualBenchRampPressureBar = 0.0,
  });

  // -------------------------------------------------------------------------
  // STANDARD LIMITS (Green line on sliders)
  // -------------------------------------------------------------------------
  double get standardLimitPressureBar {
    switch (material) {
      case PipeMaterial.pp:
        return 6.0; // PP 6 Bar Standard Limit
      case PipeMaterial.pvc:
        return 10.0; // PVC 10 Bar Standard Limit
      case PipeMaterial.hdpe:
        return 8.0; // HDPE 8 Bar Standard Limit
    }
  }

  double get standardLimitTemperatureC {
    switch (material) {
      case PipeMaterial.pp:
        return 140.0; // PP 140°C Standard Reversion Limit (80°C continuous)
      case PipeMaterial.pvc:
        return 80.0; // PVC 80°C Standard Vicat Limit
      case PipeMaterial.hdpe:
        return 80.0; // HDPE 80°C Standard Limit
    }
  }

  double get standardLimitWeightKg => StandardsDatabase.getPPStandard(dnSize).strikerMassKg;
  double get standardLimitPullForceN => 2500.0; // 25 MPa yield threshold under specimen gauge
  double get standardLimitTimeHours {
    switch (material) {
      case PipeMaterial.pp:
        return 140.0;
      case PipeMaterial.pvc:
        return 1000.0;
      case PipeMaterial.hdpe:
        return 165.0;
    }
  }

  // -------------------------------------------------------------------------
  // FAILURE POINT CALCULATIONS (Real Physics Thresholds)
  // -------------------------------------------------------------------------
  /// Burst Pressure P_burst = (2 * sigma_uts * t / (OD - t)) * 10 Bar
  double get failurePointPressureBar {
    final double t = wallThickness;
    final double od = outerDiameter;
    double ultimateHoopStressMpa;
    if (material == PipeMaterial.pp) {
      // High temperature reduces ultimate strength
      ultimateHoopStressMpa = appliedTemperatureC > 70 ? 9.5 : 28.0;
    } else if (material == PipeMaterial.pvc) {
      ultimateHoopStressMpa = appliedTemperatureC > 50 ? 16.0 : 45.0;
    } else {
      ultimateHoopStressMpa = appliedTemperatureC > 70 ? 8.5 : 23.0;
    }
    // High filler chalk lowers burst capacity
    if (isHighFiller) {
      ultimateHoopStressMpa *= 0.72;
    }
    return ((2.0 * ultimateHoopStressMpa * t) / (od - t)) * 10.0;
  }

  /// Vicat Softening / Thermal Melting threshold
  double get failurePointTemperatureC {
    if (material == PipeMaterial.pp) {
      return 142.0; // Thermal sag / decomposition
    } else if (material == PipeMaterial.pvc) {
      return 80.5; // Vicat softening collapse
    } else {
      return 85.0; // HDPE softening
    }
  }

  /// Critical Impact Striker Weight (Kg)
  double get failurePointWeightKg {
    double baseCapKg = (dnSize >= 110 ? 3.8 : 2.2) * (wallThickness / 3.4);
    if (materialType.contains('PP-H')) baseCapKg *= 0.65; // Homopolymer brittle at 0°C
    if (isHighFiller) baseCapKg *= 0.45; // High filler chalk shatters easily
    return math.max(1.2, baseCapKg);
  }

  /// Ultimate Tensile Snap Force (N)
  double get failurePointPullForceN {
    final double t = wallThickness;
    // Tensile snap occurs above ultimate tensile limit (~4200 N under UTM calibrated crosshead)
    final double baseLimit = material == PipeMaterial.pvc ? 4800.0 : 4200.0;
    return baseLimit * (t / 3.4);
  }

  /// High Filler Flag (Density > 1.50 for Pure PP, Density > 1.66 for PVC)
  bool get isHighFiller {
    if (material == PipeMaterial.pp) {
      if (materialType.contains('Pure') || materialType.contains('Copolymer') || materialType.contains('PP-H')) {
        return density > 1.50;
      }
      return density > 1.45; // For PP-MD, max standard is 1.40
    } else if (material == PipeMaterial.pvc) {
      return density > 1.66;
    }
    return false;
  }

  // -------------------------------------------------------------------------
  // 3-LAYER PIPE CALCULATED DIMENSIONS & LAYER THICKNESS RATIOS
  // -------------------------------------------------------------------------
  double get effectiveOuterLayerThicknessMm => isThreeLayer ? (outerLayerThicknessMm.clamp(0.4, wallThickness * 0.35)) : 0.0;
  double get effectiveMiddleLayerThicknessMm => isThreeLayer ? (wallThickness - effectiveOuterLayerThicknessMm - effectiveInnerLayerThicknessMm) : wallThickness;
  double get effectiveInnerLayerThicknessMm => isThreeLayer ? (innerLayerThicknessMm.clamp(0.4, wallThickness * 0.35)) : 0.0;

  // -------------------------------------------------------------------------
  // SLOPE CONTROL & REAL WATER DYNAMICS GETTERS
  // -------------------------------------------------------------------------
  bool get isSlopeTooLow => slopePercent < 1.0;
  bool get isSlopeOptimal => slopePercent >= 1.0 && slopePercent <= 4.0;
  bool get isSlopeTooSteep => slopePercent > 4.0;
  double get calculatedFlowVelocityMps => math.max(0.35, flowVelocityMps * math.sqrt(slopePercent / 1.5));

  // -------------------------------------------------------------------------
  // INSTALLATION MISTAKE GETTERS (Sag & Joint Leaks)
  // -------------------------------------------------------------------------
  bool get isExcessiveSupportSpacing => supportSpacingM > 1.2;
  double get calculatedCatenarySagMm => 1.8 * math.pow(supportSpacingM / 1.0, 4.0);
  bool get isJointMisaligned => jointMisalignmentDeg > 1.5;
  bool get isJointLeaking => isJointMisaligned || jointTestPressureBar > 1.8;

  // -------------------------------------------------------------------------
  // CHEMICAL & HOT WATER TEST GETTERS
  // -------------------------------------------------------------------------
  bool get isChemicalAttack => (hotWaterTempC > 65.0 && chemicalType != 'Neutral Water') || (material == PipeMaterial.pvc && hotWaterTempC > 60.0);
  double get pipeSofteningFactor => (hotWaterTempC / 100.0).clamp(0.2, 1.0);

  // -------------------------------------------------------------------------
  // THERMAL EXPANSION & CLAMP SIMULATOR GETTERS (Feature 4)
  // -------------------------------------------------------------------------
  /// Thermal linear expansion coefficient alpha (mm / m / K)
  double get thermalExpansionAlpha {
    switch (material) {
      case PipeMaterial.pp:
        return 0.15; // PP: 0.15 mm/m/K
      case PipeMaterial.pvc:
        return 0.08; // PVC: 0.08 mm/m/K
      case PipeMaterial.hdpe:
        return 0.20; // HDPE: 0.20 mm/m/K
    }
  }

  /// Delta T = Water Temp - Fixed Room Temp (23°C)
  double get thermalDeltaT => (hotWaterTempC - 23.0).clamp(0.0, 72.0);

  /// Thermal elongation Delta L in mm = alpha x L (m) x Delta T (°C)
  double get thermalElongationMm => thermalExpansionAlpha * pipeLengthM * thermalDeltaT;

  /// Thermal elongation Delta L in cm
  double get thermalElongationCm => thermalElongationMm / 10.0;

  /// Whether rigid fixed clamp causes thermal buckling under hot water
  bool get hasThermalBuckling => !clampIsAcousticRubber && hotWaterTempC > 45.0;

  /// Recommended clamp spacing guidance
  String get recommendedClampSpacing {
    if (material == PipeMaterial.pp && dnSize >= 110 && hotWaterTempC >= 70.0) {
      return 'Clamp every 1.0 m horizontal, 1.5 m vertical';
    }
    return 'Clamp every 1.2 m horizontal, 1.8 m vertical';
  }

  /// Active 3D Failure Mode under User-Applied Stress
  PipeFailureMode get activeFailureMode {
    if (hasThermalBuckling) {
      return PipeFailureMode.thermalBuckling;
    }
    if (appliedPressureBar > failurePointPressureBar) {
      return PipeFailureMode.burst;
    }
    if (appliedTemperatureC > failurePointTemperatureC) {
      return PipeFailureMode.melt;
    }
    if (appliedStrikerWeightKg > failurePointWeightKg) {
      return PipeFailureMode.crack;
    }
    if (appliedPullForceN > failurePointPullForceN) {
      return PipeFailureMode.necking;
    }
    if (isJointLeaking) {
      return PipeFailureMode.jointLeak;
    }
    if (supportSpacingM > 1.8) {
      return PipeFailureMode.excessiveSag;
    }
    if (isChemicalAttack && (material == PipeMaterial.pvc && hotWaterTempC > 60.0)) {
      return PipeFailureMode.chemicalDegradation;
    }
    return PipeFailureMode.none;
  }

  // -------------------------------------------------------------------------
  // FACTORY PRESETS
  // -------------------------------------------------------------------------
  /// PP-Copolymer per BS EN 1451-1 Table 17 (140h / 80°C / 4.2 MPa, holding P = 2.64 bar)
  factory UserPipeInput.defaultPPCopolymer() {
    return const UserPipeInput(
      material: PipeMaterial.pp,
      materialType: 'PP-Copolymer',
      dnSize: 110,
      applicationArea: ApplicationArea.bd,
      outerDiameter: 110.0,
      wallThickness: 3.4,
      density: 0.905,
      mfr: 0.28,
      mfrClass: 'MFR-A',
      batchNo: 'HLT-2026-PP110-B09',
      pipeSeries: 'S 16',
      appliedPressureBar: 2.64,
      appliedTemperatureC: 80.0,
      appliedStrikerWeightKg: 1.0,
      appliedPullForceN: 2500.0,
      appliedTestTimeHours: 140.0,
    );
  }

  /// PP-H Homopolymer per BS EN 1451-1 Table 17 (140h / 80°C / 6.0 MPa, holding P = 3.83 bar)
  factory UserPipeInput.defaultPPH() {
    return const UserPipeInput(
      material: PipeMaterial.pp,
      materialType: 'PP-H',
      dnSize: 110,
      applicationArea: ApplicationArea.bd,
      outerDiameter: 110.0,
      wallThickness: 3.4,
      density: 0.905,
      mfr: 0.28,
      mfrClass: 'MFR-A',
      batchNo: 'HLT-2026-PPH110-A01',
      pipeSeries: 'S 16',
      appliedPressureBar: 3.83,
      appliedTemperatureC: 80.0,
      appliedStrikerWeightKg: 1.0,
      appliedPullForceN: 2500.0,
      appliedTestTimeHours: 140.0,
    );
  }

  /// Pure PP (Density 0.90 - 0.95 g/cm³)
  factory UserPipeInput.defaultPurePP() {
    return const UserPipeInput(
      material: PipeMaterial.pp,
      materialType: 'Pure PP',
      dnSize: 110,
      applicationArea: ApplicationArea.bd,
      outerDiameter: 110.0,
      wallThickness: 3.4,
      density: 0.910,
      mfr: 0.25,
      mfrClass: 'MFR-A',
      batchNo: 'HLT-2026-PPP110-01',
      pipeSeries: 'S 16',
      appliedPressureBar: 2.64,
      appliedTemperatureC: 80.0,
      appliedStrikerWeightKg: 1.0,
      appliedPullForceN: 2500.0,
      appliedTestTimeHours: 140.0,
    );
  }

  /// PP-MD Mineral Filled (Density 1.18 - 1.40 g/cm³, Acoustic Sound Damping)
  factory UserPipeInput.defaultPPMD() {
    return const UserPipeInput(
      material: PipeMaterial.pp,
      materialType: 'PP-MD (Mineral Filled)',
      dnSize: 110,
      applicationArea: ApplicationArea.bd,
      outerDiameter: 110.0,
      wallThickness: 3.4,
      density: 1.250,
      mfr: 0.35,
      mfrClass: 'MFR-B',
      batchNo: 'HLT-2026-PPMD110-M02',
      pipeSeries: 'S 16',
      appliedPressureBar: 3.20,
      appliedTemperatureC: 80.0,
      appliedStrikerWeightKg: 1.0,
      appliedPullForceN: 2800.0,
      appliedTestTimeHours: 140.0,
    );
  }

  /// PVC-U per IS 4985 / EN 1401 (Density 1.35 - 1.46 g/cm³, 10.0 Bar, 60°C / 1000h)
  factory UserPipeInput.defaultPVC() {
    return const UserPipeInput(
      material: PipeMaterial.pvc,
      materialType: 'PVC-U Type B',
      dnSize: 110,
      applicationArea: ApplicationArea.b,
      outerDiameter: 110.0,
      wallThickness: 3.2,
      density: 1.420,
      mfr: 0.15,
      mfrClass: 'Standard',
      batchNo: 'HLT-2026-PVC110-A03',
      pipeSeries: 'Class 3',
      appliedPressureBar: 10.0,
      appliedTemperatureC: 60.0,
      appliedStrikerWeightKg: 1.0,
      appliedPullForceN: 3200.0,
      appliedTestTimeHours: 1000.0,
      isThreeLayer: false,
    );
  }

  /// HDPE PE100 per ISO 4427 / EN 1519 (Density >= 0.955 g/cm³, 8.0 Bar, 80°C / 165h)
  factory UserPipeInput.defaultHDPE() {
    return const UserPipeInput(
      material: PipeMaterial.hdpe,
      materialType: 'PE100 (MRS 10)',
      dnSize: 110,
      applicationArea: ApplicationArea.bd,
      outerDiameter: 110.0,
      wallThickness: 6.6, // SDR 17 PN 10
      density: 0.958,
      mfr: 0.45,
      mfrClass: 'MFR-PE',
      batchNo: 'HLT-2026-HDPE110-C01',
      pipeSeries: 'SDR 17',
      appliedPressureBar: 8.0,
      appliedTemperatureC: 80.0,
      appliedStrikerWeightKg: 1.0,
      appliedPullForceN: 2400.0,
      appliedTestTimeHours: 165.0,
      isThreeLayer: false,
    );
  }

  UserPipeInput copyWith({
    PipeMaterial? material,
    String? materialType,
    int? dnSize,
    ApplicationArea? applicationArea,
    double? outerDiameter,
    double? wallThickness,
    double? density,
    double? mfr,
    String? mfrClass,
    String? batchNo,
    String? brandName,
    String? sampleId,
    String? pipeSeries,
    double? appliedPressureBar,
    double? appliedTemperatureC,
    double? appliedStrikerWeightKg,
    double? appliedPullForceN,
    double? appliedTestTimeHours,
    double? testTemperatureAmbientC,
    double? conditioningHours,
    int? batchSize,
    int? sampleQuantity,
    double? dischargeRateLps,
    double? flowVelocityMps,
    double? trapSealLossMm,
    double? jointTestPressureBar,
    double? jointTestDurationMin,
    bool? isThreeLayer,
    double? outerLayerThicknessMm,
    double? middleLayerThicknessMm,
    double? innerLayerThicknessMm,
    bool? hasSocket,
    bool? hasRubberRing,
    bool? showCutaway,
    bool? showExplodedView,
    double? explodeDistancePct,
    double? slopePercent,
    double? supportSpacingM,
    double? jointMisalignmentDeg,
    bool? clampIsAcousticRubber,
    double? pipeLengthM,
    double? hotWaterTempC,
    String? chemicalType,
    bool? dualBenchActive,
    double? dualBenchRampPressureBar,
  }) {
    return UserPipeInput(
      material: material ?? this.material,
      materialType: materialType ?? this.materialType,
      dnSize: dnSize ?? this.dnSize,
      applicationArea: applicationArea ?? this.applicationArea,
      outerDiameter: outerDiameter ?? this.outerDiameter,
      wallThickness: wallThickness ?? this.wallThickness,
      density: density ?? this.density,
      mfr: mfr ?? this.mfr,
      mfrClass: mfrClass ?? this.mfrClass,
      batchNo: batchNo ?? this.batchNo,
      brandName: brandName ?? this.brandName,
      sampleId: sampleId ?? this.sampleId,
      pipeSeries: pipeSeries ?? this.pipeSeries,
      appliedPressureBar: appliedPressureBar ?? this.appliedPressureBar,
      appliedTemperatureC: appliedTemperatureC ?? this.appliedTemperatureC,
      appliedStrikerWeightKg: appliedStrikerWeightKg ?? this.appliedStrikerWeightKg,
      appliedPullForceN: appliedPullForceN ?? this.appliedPullForceN,
      appliedTestTimeHours: appliedTestTimeHours ?? this.appliedTestTimeHours,
      testTemperatureAmbientC: testTemperatureAmbientC ?? this.testTemperatureAmbientC,
      conditioningHours: conditioningHours ?? this.conditioningHours,
      batchSize: batchSize ?? this.batchSize,
      sampleQuantity: sampleQuantity ?? this.sampleQuantity,
      dischargeRateLps: dischargeRateLps ?? this.dischargeRateLps,
      flowVelocityMps: flowVelocityMps ?? this.flowVelocityMps,
      trapSealLossMm: trapSealLossMm ?? this.trapSealLossMm,
      jointTestPressureBar: jointTestPressureBar ?? this.jointTestPressureBar,
      jointTestDurationMin: jointTestDurationMin ?? this.jointTestDurationMin,
      isThreeLayer: isThreeLayer ?? this.isThreeLayer,
      outerLayerThicknessMm: outerLayerThicknessMm ?? this.outerLayerThicknessMm,
      middleLayerThicknessMm: middleLayerThicknessMm ?? this.middleLayerThicknessMm,
      innerLayerThicknessMm: innerLayerThicknessMm ?? this.innerLayerThicknessMm,
      hasSocket: hasSocket ?? this.hasSocket,
      hasRubberRing: hasRubberRing ?? this.hasRubberRing,
      showCutaway: showCutaway ?? this.showCutaway,
      showExplodedView: showExplodedView ?? this.showExplodedView,
      explodeDistancePct: explodeDistancePct ?? this.explodeDistancePct,
      slopePercent: slopePercent ?? this.slopePercent,
      supportSpacingM: supportSpacingM ?? this.supportSpacingM,
      jointMisalignmentDeg: jointMisalignmentDeg ?? this.jointMisalignmentDeg,
      clampIsAcousticRubber: clampIsAcousticRubber ?? this.clampIsAcousticRubber,
      pipeLengthM: pipeLengthM ?? this.pipeLengthM,
      hotWaterTempC: hotWaterTempC ?? this.hotWaterTempC,
      chemicalType: chemicalType ?? this.chemicalType,
      dualBenchActive: dualBenchActive ?? this.dualBenchActive,
      dualBenchRampPressureBar: dualBenchRampPressureBar ?? this.dualBenchRampPressureBar,
    );
  }
}

/// Unbiased Logic Model: PASS = Density + Mechanical + Acoustic all PASS
class FillerAcousticAnalysis {
  final double density;
  final String materialType;
  final double estimatedCaCO3FillerPct;
  final bool isHighFiller;
  final bool isDensityCompliant;
  final bool isMechanicalCompliant;
  final bool isAcousticCompliant;
  final double measuredSoundDbA;
  final String acousticVerdict;
  final bool overallUnbiasedPass;
  final String verdictTitle;
  final String verdictExplanation;

  const FillerAcousticAnalysis({
    required this.density,
    required this.materialType,
    required this.estimatedCaCO3FillerPct,
    required this.isHighFiller,
    required this.isDensityCompliant,
    required this.isMechanicalCompliant,
    required this.isAcousticCompliant,
    required this.measuredSoundDbA,
    required this.acousticVerdict,
    required this.overallUnbiasedPass,
    required this.verdictTitle,
    required this.verdictExplanation,
  });

  /// Factory evaluator applying strictly unbiased logic
  factory FillerAcousticAnalysis.evaluate({
    required UserPipeInput input,
    required bool mechanicalPass,
  }) {
    final double rho = input.density;
    bool isDensityRangeOk;
    double fillerPct = 0.0;
    bool highFiller = input.isHighFiller;

    if (input.material == PipeMaterial.pp) {
      if (input.materialType.contains('MD')) {
        // PP-MD: 1.18 to 1.40 g/cm³
        isDensityRangeOk = rho >= 1.18 && rho <= 1.40;
        fillerPct = ((rho - 0.905) / (2.71 - 0.905) * 100).clamp(15.0, 45.0);
      } else {
        // Pure PP / Copolymer: 0.90 to 0.95 g/cm³
        isDensityRangeOk = rho >= 0.90 && rho <= 0.95;
        if (rho > 0.95) {
          fillerPct = ((rho - 0.905) / (2.71 - 0.905) * 100).clamp(0.0, 55.0);
        }
      }
    } else if (input.material == PipeMaterial.pvc) {
      // PVC: 1.35 to 1.46 g/cm³
      isDensityRangeOk = rho >= 1.35 && rho <= 1.46;
      if (rho > 1.46) {
        fillerPct = ((rho - 1.40) / (2.71 - 1.40) * 100).clamp(0.0, 50.0);
      }
    } else {
      // HDPE: >= 0.955 g/cm³
      isDensityRangeOk = rho >= 0.955;
    }

    // Acoustic measurement per EN 14366 at 2 l/s flow:
    // PP-MD with viscoelastic damping: 14 - 17 dB(A) -> PASS
    // Pure PP: ~23 dB(A) -> PASS
    // High filler chalk without acoustic formulation: rigid boundary vibration -> 28 - 34 dB(A) -> FAIL
    double soundDbA;
    bool acousticPass;
    String acousticText;

    if (input.materialType.contains('MD') && !highFiller) {
      soundDbA = 12.8;
      acousticPass = true;
      acousticText = '12.8 dB(A) @ 2 l/s (Conforms to EN 14366 Acoustic Class I)';
    } else if (highFiller) {
      soundDbA = 29.8;
      acousticPass = false;
      acousticText = '29.8 dB(A) @ 2 l/s (FAILED EN 14366 - Excessive Structure-Borne Noise from Rigid Filler)';
    } else if (input.material == PipeMaterial.pvc) {
      soundDbA = 22.8;
      acousticPass = true; // Standard PVC drainage sound
      acousticText = '22.8 dB(A) @ 2 l/s (Conforms to EN 14366 Acoustic Class II)';
    } else {
      soundDbA = 24.2;
      acousticPass = true;
      acousticText = '24.2 dB(A) @ 2 l/s (Conforms to EN 14366 Acoustic Class II)';
    }

    // THE UNBIASED LOGIC RULE:
    // PASS = Density + Mechanical + Acoustic all PASS.
    // If Density is high but Mechanical FAIL or Acoustic FAIL, then FAIL:
    // "Only Weight Increased, Not Acoustic"
    bool overallPass;
    String title;
    String explanation;

    if (highFiller && (!mechanicalPass || !acousticPass)) {
      overallPass = false;
      title = 'FAIL - Only Weight Increased, Not Acoustic';
      explanation = 'FAIL - Only Weight Increased, Not Acoustic: High density detected (${rho.toStringAsFixed(3)} g/cm³) due to heavy mineral filler / chalk loading (${fillerPct.toStringAsFixed(1)}% CaCO3), but failed mechanical impact/burst resistance and EN 14366 acoustic noise absorption. Adding inert chalk only adds dead weight without structural toughness or acoustic absorption.';
    } else if (isDensityRangeOk && mechanicalPass && acousticPass) {
      overallPass = true;
      title = 'PASS - Balanced Material Composition';
      explanation = 'Specimen demonstrates optimal polymer morphology: base density (${rho.toStringAsFixed(3)} g/cm³), mechanical strength, and EN 14366 acoustic sound attenuation all simultaneously conform to statutory standards.';
    } else {
      overallPass = false;
      title = 'FAIL - Material Non-Conformity';
      explanation = 'Specimen failed combined standard criteria (${!mechanicalPass ? "Mechanical failure under applied stress" : (!acousticPass ? "Acoustic noise non-compliance" : "Density deviation")}).';
    }

    return FillerAcousticAnalysis(
      density: rho,
      materialType: input.materialType,
      estimatedCaCO3FillerPct: fillerPct,
      isHighFiller: highFiller,
      isDensityCompliant: isDensityRangeOk,
      isMechanicalCompliant: mechanicalPass,
      isAcousticCompliant: acousticPass,
      measuredSoundDbA: soundDbA,
      acousticVerdict: acousticText,
      overallUnbiasedPass: overallPass,
      verdictTitle: title,
      verdictExplanation: explanation,
    );
  }
}

/// Individual Test Result Item with User Applied Values, Standard Values, Failure Points & 3 Specimens
class TestResultItem {
  final TestType testType;
  final String standardCodeAndClause;
  final String standardRequirement;
  final String actualResultFormatted;
  final double measuredNumericValue;
  final double standardThresholdValue;
  final String unit;
  final bool isPass;
  final String mathematicalDerivation;
  final List<GraphDataPoint> timeSeriesGraphPoints;
  final String failureAnalysis;

  // New Audit Fields
  final double userAppliedValue;
  final double standardValue;
  final double failurePoint;
  final List<IndividualSpecimenResult> specimens;

  const TestResultItem({
    required this.testType,
    required this.standardCodeAndClause,
    required this.standardRequirement,
    required this.actualResultFormatted,
    required this.measuredNumericValue,
    required this.standardThresholdValue,
    required this.unit,
    required this.isPass,
    required this.mathematicalDerivation,
    required this.timeSeriesGraphPoints,
    this.failureAnalysis = '',
    required this.userAppliedValue,
    required this.standardValue,
    required this.failurePoint,
    required this.specimens,
  });

  /// Rule: If 1 out of 3 specimens FAIL, overall test FAILS!
  bool get samplePassAll => specimens.every((s) => s.isPass);
}

/// Point on live graph (Time vs Value)
class GraphDataPoint {
  final double x; // Time (s) or Deflection (mm) or Strain (%)
  final double y; // Pressure (bar/MPa), Load (kN), Force (N), Temperature (°C)

  const GraphDataPoint(this.x, this.y);
}

/// Complete Audit Suite holding all laboratory tests & filler analysis
class FlowTestingAuditReport {
  final String reportNo;
  final DateTime timestamp;
  final UserPipeInput pipeInput;
  final Map<TestType, TestResultItem> results;
  final bool overallConforms;
  final String testedBy;
  final String verifiedBy;
  final String qrCodeData;
  final FillerAcousticAnalysis fillerAnalysis;

  const FlowTestingAuditReport({
    required this.reportNo,
    required this.timestamp,
    required this.pipeInput,
    required this.results,
    required this.overallConforms,
    required this.testedBy,
    required this.verifiedBy,
    required this.qrCodeData,
    required this.fillerAnalysis,
  });

  int get passCount => results.values.where((r) => r.isPass).length;
  int get totalCount => results.length;
}

/// Feature 3: Quick Comparison Table Row Model (PP-MD vs High Chalk vs Standard PVC)
class PipeComparisonRow {
  final String parameter;
  final String ppMdAcoustic;
  final String highChalkLoaded;
  final String standardPvc;

  const PipeComparisonRow({
    required this.parameter,
    required this.ppMdAcoustic,
    required this.highChalkLoaded,
    required this.standardPvc,
  });
}

/// Feature 3: Quick Comparison Table Data Suite
class PipeComparisonMatrix {
  static const List<PipeComparisonRow> rows = [
    PipeComparisonRow(
      parameter: 'Density (g/cm3)',
      ppMdAcoustic: 'PP-MD 1.18-1.40',
      highChalkLoaded: 'High Chalk 1.90',
      standardPvc: 'PVC 1.40-1.46',
    ),
    PipeComparisonRow(
      parameter: 'Sound dB(A) at 2 l/s',
      ppMdAcoustic: 'PP-MD ~12-13',
      highChalkLoaded: 'High Chalk ~28-30 (Loud)',
      standardPvc: 'PVC ~22-25',
    ),
    PipeComparisonRow(
      parameter: 'Impact at -10°C',
      ppMdAcoustic: 'PP-MD Pass - Ductile',
      highChalkLoaded: 'High Chalk Fail - Brittle Crack',
      standardPvc: 'PVC Pass with caution - Becomes brittle below 0°C',
    ),
    PipeComparisonRow(
      parameter: 'Max Continuous Temp',
      ppMdAcoustic: 'PP-MD 95°C',
      highChalkLoaded: 'High Chalk 95°C but Brittle',
      standardPvc: 'PVC 60°C',
    ),
    PipeComparisonRow(
      parameter: 'Expected Lifespan',
      ppMdAcoustic: 'PP-MD 50 Years',
      highChalkLoaded: 'High Chalk Reduced - Early Crack Risk',
      standardPvc: 'PVC 50 Years (up to 60°C only)',
    ),
    PipeComparisonRow(
      parameter: 'Ring Stiffness SN',
      ppMdAcoustic: 'PP-MD SN >=4',
      highChalkLoaded: 'High Chalk SN >=4 but Brittle',
      standardPvc: 'PVC SN >=4 / SN >=8 as per class',
    ),
  ];

  static const String disclaimer =
      "Values are from this Lab's tests + standard limits. Result is for tested sample only.";
}

/// Pre-Test User Input Warning
class InputValidationWarning {
  final String fieldName;
  final String message;
  final bool isCritical;

  const InputValidationWarning({
    required this.fieldName,
    required this.message,
    this.isCritical = false,
  });
}

/// Dual Bench Side-by-Side Burst Comparison Model
class DualBenchCompareResult {
  final String pipeAName;
  final String pipeBName;
  final double pipeABurstPressureBar;
  final double pipeBBurstPressureBar;
  final double pipeABurstTimeSec;
  final double pipeBBurstTimeSec;
  final String firstToBurst;
  final double burstPressureMarginPct;
  final String engineeringVerdict;

  const DualBenchCompareResult({
    required this.pipeAName,
    required this.pipeBName,
    required this.pipeABurstPressureBar,
    required this.pipeBBurstPressureBar,
    required this.pipeABurstTimeSec,
    required this.pipeBBurstTimeSec,
    required this.firstToBurst,
    required this.burstPressureMarginPct,
    required this.engineeringVerdict,
  });
}
