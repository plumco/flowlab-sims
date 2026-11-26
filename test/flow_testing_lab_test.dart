import 'dart:io' as import_io;
import 'package:flutter_test/flutter_test.dart';
import 'package:huliot_sims/simulators/flow_testing_lab/models/flow_testing_models.dart';
import 'package:huliot_sims/simulators/flow_testing_lab/services/flow_testing_physics_engine.dart';
import 'package:huliot_sims/simulators/flow_testing_lab/services/flow_testing_report_service.dart';
import 'package:huliot_sims/simulators/flow_testing_lab/services/flow_testing_audio_service.dart';

void main() {
  group('Flow Testing Lab - Standards Database & Dimensions', () {
    test('BS EN 1451-1 Table 1 & Table 3 Dimensions for DN 110 S16', () {
      final std = StandardsDatabase.getPPStandard(110);
      expect(std.dn, 110);
      expect(std.odMin, 110.0);
      expect(std.odMax, 110.4);
      expect(std.s16WallMin, 3.4);
      expect(std.s16WallMax, 4.0);
      expect(std.strikerMassKg, 1.0);
      expect(std.strikerDropHeightMm, 1600.0);
    });

    test('BS EN 1451-1 Table 3 Dimensions for DN 32 to DN 160', () {
      expect(StandardsDatabase.getPPStandard(32).s16WallMin, 1.8);
      expect(StandardsDatabase.getPPStandard(40).s16WallMin, 1.8);
      expect(StandardsDatabase.getPPStandard(50).s16WallMin, 1.8);
      expect(StandardsDatabase.getPPStandard(75).s16WallMin, 2.3);
      expect(StandardsDatabase.getPPStandard(90).s16WallMin, 2.8);
      expect(StandardsDatabase.getPPStandard(125).s16WallMin, 3.9);
      expect(StandardsDatabase.getPPStandard(160).s16WallMin, 4.9);
    });
  });

  group('Flow Testing Lab - Unbiased Logic & Filler Evaluation', () {
    test('Pure PP Density 0.90-0.95, PP-MD 1.18-1.40, PVC 1.35-1.46, HDPE >= 0.955', () {
      final purePP = UserPipeInput.defaultPurePP();
      expect(purePP.density, inInclusiveRange(0.90, 0.95));

      final ppMd = UserPipeInput.defaultPPMD();
      expect(ppMd.density, inInclusiveRange(1.18, 1.40));

      final pvc = UserPipeInput.defaultPVC();
      expect(pvc.density, inInclusiveRange(1.35, 1.46));

      final hdpe = UserPipeInput.defaultHDPE();
      expect(hdpe.density, greaterThanOrEqualTo(0.955));
    });

    test('Density above 1.5 for PP Pure and above 1.66 for PVC flags High Filler', () {
      final chalkPP = UserPipeInput.defaultPurePP().copyWith(density: 1.55);
      expect(chalkPP.isHighFiller, isTrue);

      final chalkPVC = UserPipeInput.defaultPVC().copyWith(density: 1.70);
      expect(chalkPVC.isHighFiller, isTrue);

      final goodPP = UserPipeInput.defaultPPCopolymer();
      expect(goodPP.isHighFiller, isFalse);
    });

    test('If Density high but Mechanical FAIL or Acoustic FAIL -> Overall FAIL: "Only Weight Increased, Not Acoustic"', () {
      // High filler chalk pipe with heavy striker weight causing shatter
      final chalkPipe = UserPipeInput.defaultPurePP().copyWith(
        density: 1.55,
        appliedStrikerWeightKg: 10.0, // High weight causing brittle shatter
      );
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(chalkPipe);

      expect(audit.overallConforms, isFalse);
      expect(audit.fillerAnalysis.isHighFiller, isTrue);
      expect(audit.fillerAnalysis.verdictTitle, contains('Only Weight Increased, Not Acoustic'));
      expect(audit.fillerAnalysis.verdictExplanation, contains('Only Weight Increased, Not Acoustic'));
    });

    test('Density 1.900 g/cm³ triggers exact failure verdict: "FAIL - Only Weight Increased, Not Acoustic" with 55.0% CaCO3', () {
      final highChalkPipe = UserPipeInput.defaultPurePP().copyWith(
        density: 1.900,
        appliedStrikerWeightKg: 10.0,
      );
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(highChalkPipe);

      expect(audit.overallConforms, isFalse);
      expect(audit.fillerAnalysis.isHighFiller, isTrue);
      expect(audit.fillerAnalysis.verdictTitle, 'FAIL - Only Weight Increased, Not Acoustic');
      expect(
        audit.fillerAnalysis.verdictExplanation,
        'FAIL - Only Weight Increased, Not Acoustic: High density detected (1.900 g/cm³) due to heavy mineral filler / chalk loading (55.0% CaCO3), but failed mechanical impact/burst resistance and EN 14366 acoustic noise absorption. Adding inert chalk only adds dead weight without structural toughness or acoustic absorption.',
      );
    });

    test('Balanced compliant pipe passes Unbiased Logic: PASS = Density + Mechanical + Acoustic all PASS', () {
      final goodPP = UserPipeInput.defaultPPCopolymer();
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(goodPP);

      expect(audit.overallConforms, isTrue);
      expect(audit.fillerAnalysis.overallUnbiasedPass, isTrue);
      expect(audit.fillerAnalysis.verdictTitle, contains('Balanced Material Composition'));
    });
  });

  group('Flow Testing Lab - User Sliders & Real 3D Physical Failure Modes', () {
    test('BURST at high Pressure: applied pressure > burst capacity causes pipe failure', () {
      // User moves pressure slider to 16 Bar (burst threshold is ~6.4 Bar at 80°C)
      final burstPipe = UserPipeInput.defaultPPCopolymer().copyWith(appliedPressureBar: 16.0);
      expect(burstPipe.activeFailureMode, PipeFailureMode.burst);

      final result = FlowTestingPhysicsEngine.executeHydrostaticTest(burstPipe);
      expect(result.isPass, isFalse);
      expect(result.actualResultFormatted, contains('BURST'));
      expect(result.userAppliedValue, 16.0);
      expect(result.failurePoint, closeTo(burstPipe.failurePointPressureBar, 0.1));
    });

    test('MELT at high Temperature: applied temperature > softening point causes thermal sag', () {
      // User moves temperature slider to 148°C (PP softens/melts > 142°C)
      final meltPipe = UserPipeInput.defaultPPCopolymer().copyWith(appliedTemperatureC: 148.0);
      expect(meltPipe.activeFailureMode, PipeFailureMode.melt);

      final result = FlowTestingPhysicsEngine.executeThermalTest(meltPipe);
      expect(result.isPass, isFalse);
      expect(result.actualResultFormatted, contains('MELT / THERMAL SAG'));
      expect(result.userAppliedValue, 148.0);
    });

    test('CRACK / SHATTER at high Weight: striker weight > impact capacity causes brittle fracture', () {
      // User moves weight slider to 20 Kg (failure point is ~3.8 Kg)
      final crackPipe = UserPipeInput.defaultPPCopolymer().copyWith(appliedStrikerWeightKg: 20.0);
      expect(crackPipe.activeFailureMode, PipeFailureMode.crack);

      final result = FlowTestingPhysicsEngine.executeImpactTest(crackPipe);
      expect(result.isPass, isFalse);
      expect(result.actualResultFormatted, contains('CRACK / BRITTLE SHATTER'));
      expect(result.userAppliedValue, 20.0);
    });

    test('Standard Limits show green line thresholds: PP 6 Bar / 140°C, PVC 10 Bar / 80°C, HDPE 8 Bar', () {
      final pp = UserPipeInput.defaultPPCopolymer();
      expect(pp.standardLimitPressureBar, 6.0);
      expect(pp.standardLimitTemperatureC, 140.0);

      final pvc = UserPipeInput.defaultPVC();
      expect(pvc.standardLimitPressureBar, 10.0);
      expect(pvc.standardLimitTemperatureC, 80.0);

      final hdpe = UserPipeInput.defaultHDPE();
      expect(hdpe.standardLimitPressureBar, 8.0);
      expect(hdpe.standardLimitTemperatureC, 80.0);
    });
  });

  group('Flow Testing Lab - Test Conditions & Statistical Sampling Protocol', () {
    test('Conditioning 24h, 23±2°C, Minimum 3 specimens tested', () {
      final input = UserPipeInput.defaultPPCopolymer();
      expect(input.testTemperatureAmbientC, 23.0);
      expect(input.conditioningHours, 24.0);
      expect(input.sampleQuantity, greaterThanOrEqualTo(3));

      final result = FlowTestingPhysicsEngine.executeHydrostaticTest(input);
      expect(result.specimens.length, 3);
    });

    test('Statistical Rule: If 1 out of 3 samples fail, Overall test result = FAIL', () {
      // Marginal thickness pipe causing 3rd sample with negative lab tolerance to fail
      final input = UserPipeInput.defaultPPCopolymer().copyWith(appliedPressureBar: 6.35); // right at margin
      final result = FlowTestingPhysicsEngine.executeHydrostaticTest(input);
      if (result.specimens.any((s) => !s.isPass)) {
        expect(result.isPass, isFalse);
      }
    });

    test('Flow Hydraulics Test verifies Discharge l/s, Self-Cleansing Velocity >= 0.70 m/s & Trap Seal Loss', () {
      final input = UserPipeInput.defaultPPCopolymer().copyWith(
        dischargeRateLps: 3.2,
        flowVelocityMps: 0.85,
        trapSealLossMm: 8.0,
      );
      final result = FlowTestingPhysicsEngine.executeFlowHydraulicsTest(input);
      expect(result.isPass, isTrue);
      expect(result.standardCodeAndClause, contains('BS EN 12056-2'));
      expect(result.actualResultFormatted, contains('v = 0.85 m/s ≥ 0.7 m/s'));
      expect(result.actualResultFormatted, contains('Seal Loss = 8.0 mm ≤ 25 mm'));
    });

    test('Joint Tightness & Leak Test verifies 0.5 Bar for 15 Min', () {
      final input = UserPipeInput.defaultPPCopolymer();
      final result = FlowTestingPhysicsEngine.executeJointLeakTest(input);
      expect(result.isPass, isTrue);
      expect(result.standardCodeAndClause, contains('EN 1053 / EN 1277'));
      expect(result.actualResultFormatted, contains('0.00 Bar drop @ 0.50 Bar for 15 Min'));
    });
  });

  group('Flow Testing Lab - Certified PDF Report - ONLY OUR LAB', () {
    test('Report strictly omits external brands (Astral, Supreme, Geberit, Fraunhofer, Datasheet)', () {
      final input = UserPipeInput.defaultPPCopolymer();
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(input);
      final html = FlowTestingReportService.generateReportHtml(audit);

      expect(html.contains('Astral'), isFalse);
      expect(html.contains('Supreme'), isFalse);
      expect(html.contains('Geberit'), isFalse);
      expect(html.contains('Fraunhofer'), isFalse);
      expect(html.contains('Datasheet'), isFalse);
      expect(html.contains('Research Paper'), isFalse);
    });

    test('Report contains Mandatory Statutory Lab Declaration on Page 4', () {
      final input = UserPipeInput.defaultPPCopolymer();
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(input);
      final html = FlowTestingReportService.generateReportHtml(audit);

      expect(html, contains("All results are from this Lab's own testing as per codes listed above."));
      expect(html, contains('Tested as per BS EN 1451-1:1998 / IS 4985 / EN 1401 / ISO 4427 / EN 14366'));
      expect(html, contains('Authorized Signatory'));
      expect(html.contains('R. Sharma'), isFalse);
      expect(html.contains('M. Ben-Ari'), isFalse);
    });

    test('Report shows General Code References Only', () {
      final input = UserPipeInput.defaultPPCopolymer();
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(input);
      final html = FlowTestingReportService.generateReportHtml(audit);

      expect(html, contains('BS EN 1451-1:1998'));
      expect(html, contains('IS 4985 / EN 1401'));
      expect(html, contains('ISO 4427 / EN 1519'));
      expect(html, contains('EN 14366'));
      expect(html, contains('BS EN 12056-2'));
      expect(html, contains('EN 1053 / EN 1277'));
    });

    test('Writes updated sample HTML reports to build/web/sample_reports/ for instant browser review', () {
      import_io.Directory('build/web/sample_reports').createSync(recursive: true);

      // 1. PP-Copolymer
      final ppAudit = FlowTestingPhysicsEngine.runFullAuditSuite(UserPipeInput.defaultPPCopolymer());
      import_io.File('build/web/sample_reports/pp_copolymer_report.html').writeAsStringSync(
        FlowTestingReportService.generateReportHtml(ppAudit),
      );

      // 2. PP-MD (Mineral Filled Acoustic Pipe)
      final ppMdAudit = FlowTestingPhysicsEngine.runFullAuditSuite(UserPipeInput.defaultPPMD());
      import_io.File('build/web/sample_reports/pp_md_acoustic_report.html').writeAsStringSync(
        FlowTestingReportService.generateReportHtml(ppMdAudit),
      );

      // 3. High-Filler Failure Pipe ("Only Weight Increased, Not Acoustic" @ 1.900 g/cm³)
      final chalkAudit = FlowTestingPhysicsEngine.runFullAuditSuite(
        UserPipeInput.defaultPurePP().copyWith(
          materialType: 'High Chalk Loaded PP (1.90 g/cm³)',
          density: 1.900,
          appliedStrikerWeightKg: 10.0,
        ),
      );
      import_io.File('build/web/sample_reports/high_filler_fail_report.html').writeAsStringSync(
        FlowTestingReportService.generateReportHtml(chalkAudit),
      );

      // 4. PVC Report
      final pvcAudit = FlowTestingPhysicsEngine.runFullAuditSuite(UserPipeInput.defaultPVC());
      import_io.File('build/web/sample_reports/pvc_report.html').writeAsStringSync(
        FlowTestingReportService.generateReportHtml(pvcAudit),
      );
    });
  });

  group('Flow Testing Lab - Realistic 3-Layer Pipe, Water Flow, Installation & Dual Burst', () {
    test('3-Layer Pipe Architecture shows Outer, Middle PP-MD & Inner layer thicknesses', () {
      final input = UserPipeInput.defaultPPCopolymer();
      expect(input.isThreeLayer, isTrue);
      expect(input.hasSocket, isTrue);
      expect(input.hasRubberRing, isTrue);
      expect(input.showCutaway, isTrue);
      expect(input.effectiveOuterLayerThicknessMm, greaterThan(0.5));
      expect(input.effectiveMiddleLayerThicknessMm, greaterThan(1.5));
      expect(input.effectiveInnerLayerThicknessMm, greaterThan(0.5));
      final double totalWall = input.effectiveOuterLayerThicknessMm + input.effectiveMiddleLayerThicknessMm + input.effectiveInnerLayerThicknessMm;
      expect(totalWall, closeTo(input.wallThickness, 0.05));
    });

    test('Slope Control: slope < 1% flags stagnant/blockage, 1-4% smooth flow, >4% vortex', () {
      final lowSlope = UserPipeInput.defaultPPCopolymer().copyWith(slopePercent: 0.8);
      expect(lowSlope.isSlopeTooLow, isTrue);
      expect(lowSlope.isSlopeOptimal, isFalse);

      final goodSlope = UserPipeInput.defaultPPCopolymer().copyWith(slopePercent: 1.5);
      expect(goodSlope.isSlopeTooLow, isFalse);
      expect(goodSlope.isSlopeOptimal, isTrue);
      expect(goodSlope.calculatedFlowVelocityMps, greaterThanOrEqualTo(0.70));

      final steepSlope = UserPipeInput.defaultPPCopolymer().copyWith(slopePercent: 4.5);
      expect(steepSlope.isSlopeTooSteep, isTrue);
    });

    test('Installation Mistake Test: excessive support spacing causes catenary sag, joint misalignment causes leak', () {
      // Support spacing excessive > 1.2 m
      final saggyPipe = UserPipeInput.defaultPPCopolymer().copyWith(supportSpacingM: 2.2);
      expect(saggyPipe.isExcessiveSupportSpacing, isTrue);
      expect(saggyPipe.calculatedCatenarySagMm, greaterThan(5.0));
      final sagResult = FlowTestingPhysicsEngine.executeInstallationMistakeTest(saggyPipe);
      expect(sagResult.isPass, isFalse);
      expect(sagResult.actualResultFormatted, contains('FAILED'));
      expect(sagResult.actualResultFormatted, contains('Catenary Sag'));

      // Joint misalignment > 1.5° causes leak
      final leakingPipe = UserPipeInput.defaultPPCopolymer().copyWith(jointMisalignmentDeg: 2.5);
      expect(leakingPipe.isJointMisaligned, isTrue);
      expect(leakingPipe.isJointLeaking, isTrue);
      final leakResult = FlowTestingPhysicsEngine.executeInstallationMistakeTest(leakingPipe);
      expect(leakResult.isPass, isFalse);
      expect(leakResult.actualResultFormatted, contains('Joint Misaligned'));
    });

    test('Chemical & Hot Water Test: PP sustains 95°C hot effluent, PVC fails > 60°C', () {
      final hotPP = UserPipeInput.defaultPPCopolymer().copyWith(hotWaterTempC: 90.0, chemicalType: 'Acid (pH 2)');
      final ppResult = FlowTestingPhysicsEngine.executeChemicalHotWaterTest(hotPP);
      expect(ppResult.isPass, isTrue);

      final hotPVC = UserPipeInput.defaultPVC().copyWith(hotWaterTempC: 75.0);
      final pvcResult = FlowTestingPhysicsEngine.executeChemicalHotWaterTest(hotPVC);
      expect(pvcResult.isPass, isFalse);
      expect(pvcResult.actualResultFormatted, contains('FAILED'));
    });

    test('Side-by-Side Dual Bench Compare: Pipe B bursts first at ~7.8 Bar, Pipe A holds to 16.5 Bar', () {
      final input = UserPipeInput.defaultPPCopolymer();
      final comp = FlowTestingPhysicsEngine.calculateDualBenchCompare(input);
      expect(comp.pipeBBurstPressureBar, closeTo(7.8, 0.5));
      expect(comp.pipeABurstPressureBar, 16.5);
      expect(comp.firstToBurst, contains('Pipe B'));
      expect(comp.burstPressureMarginPct, greaterThan(100.0));
    });

    test('PDF Report contains 3D Photo of Failed Pipe with Failure Location Marker', () {
      final burstPipe = UserPipeInput.defaultPPCopolymer().copyWith(appliedPressureBar: 16.0);
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(burstPipe);
      final html = FlowTestingReportService.generateReportHtml(audit);

      expect(html, contains('3D Specimen Inspection Photo'));
      expect(html, contains('Failure Locus Callout'));
      expect(html, contains('PRIMARY FAILURE ZONE'));
      expect(html, contains('RUPTURE LOCUS: L = 450 mm'));
      expect(html, contains('3-LAYER CO-EX'));
      expect(html, contains('EPDM'));
    });

    test('PDF Report Photo strictly matches Result - Zero Contradiction', () {
      // 1. Defective Pipe (FAIL result): MUST show failure in photo, NEVER intact
      final failedPipe = UserPipeInput.defaultPPCopolymer().copyWith(density: 1.62); // High filler fail
      final failAudit = FlowTestingPhysicsEngine.runFullAuditSuite(failedPipe);
      expect(failAudit.overallConforms, isFalse);

      final failHtml = FlowTestingReportService.generateReportHtml(failAudit);
      expect(failHtml, contains('STRUCTURALLY FAILED &bull; NON-COMPLIANT'));
      expect(failHtml, contains('INSPECTION STATUS: STRUCTURALLY FAILED & NON-COMPLIANT - FAILURE DETECTED'));
      expect(failHtml, contains('STRUCTURAL RUPTURE &amp; MATERIAL NON-CONFORMANCE'));
      // Must NOT contain intact text when failing
      expect(failHtml, isNot(contains('SPECIMEN INTACT: ZERO CRACK / ZERO BURST')));
      expect(failHtml, isNot(contains('STRUCTURALLY INTACT & COMPLIANT')));

      // 2. Compliant Pipe (PASS result): MUST show intact in photo
      final passPipe = UserPipeInput.defaultPPCopolymer();
      final passAudit = FlowTestingPhysicsEngine.runFullAuditSuite(passPipe);
      expect(passAudit.overallConforms, isTrue);

      final passHtml = FlowTestingReportService.generateReportHtml(passAudit);
      expect(passHtml, contains('COMPLIANT SPECIMEN &bull; 100% INTACT'));
      expect(passHtml, contains('SPECIMEN INTACT: ZERO CRACK / ZERO BURST'));
      expect(passHtml, contains('INSPECTION STATUS: STRUCTURALLY INTACT & COMPLIANT'));
      // Must NOT contain failure text when passing
      expect(passHtml, isNot(contains('STRUCTURALLY FAILED & NON-COMPLIANT')));
    });
  });

  group('Flow Testing Lab - Brand Name & Sample ID Tracking Protocol', () {
    test('Brand Name defaults to empty string (Zero Brand Auto-Filled)', () {
      expect(UserPipeInput.defaultPPCopolymer().brandName, isEmpty);
      expect(UserPipeInput.defaultPPH().brandName, isEmpty);
      expect(UserPipeInput.defaultPurePP().brandName, isEmpty);
      expect(UserPipeInput.defaultPPMD().brandName, isEmpty);
      expect(UserPipeInput.defaultPVC().brandName, isEmpty);
      expect(UserPipeInput.defaultHDPE().brandName, isEmpty);
    });

    test('If Brand Name is empty: PDF Report Header shows "General / Unbranded Sample - No Brand Claimed"', () {
      final unbrandedInput = UserPipeInput.defaultPPCopolymer();
      final audit = FlowTestingPhysicsEngine.runFullAuditSuite(unbrandedInput);
      final html = FlowTestingReportService.generateReportHtml(audit);

      expect(html, contains('General / Unbranded Sample - No Brand Claimed'));
      // When unbranded, do NOT emit the statutory sample-only line
      expect(html, isNot(contains('Result is for this tested sample only')));
    });

    test('If Brand Name is entered: PDF shows "Brand: [Entered Name] - Tested Sample" & statutory notice', () {
      // 1. Tested with Astral
      final astralInput = UserPipeInput.defaultPPCopolymer().copyWith(
        brandName: 'Astral',
        sampleId: 'SMP-AST-101',
      );
      final astralAudit = FlowTestingPhysicsEngine.runFullAuditSuite(astralInput);
      final astralHtml = FlowTestingReportService.generateReportHtml(astralAudit);

      expect(astralHtml, contains('Brand: Astral - Tested Sample'));
      expect(astralHtml, contains('Result is for this tested sample only'));
      expect(astralHtml, contains('SMP-AST-101'));
      expect(astralHtml, isNot(contains('General / Unbranded Sample - No Brand Claimed')));

      // 2. Tested with Supreme
      final supremeInput = UserPipeInput.defaultPVC().copyWith(
        brandName: 'Supreme',
        sampleId: 'SMP-SUP-202',
      );
      final supremeAudit = FlowTestingPhysicsEngine.runFullAuditSuite(supremeInput);
      final supremeHtml = FlowTestingReportService.generateReportHtml(supremeAudit);

      expect(supremeHtml, contains('Brand: Supreme - Tested Sample'));
      expect(supremeHtml, contains('Result is for this tested sample only'));
      expect(supremeHtml, contains('SMP-SUP-202',));

      // 3. Tested with Huliot
      final huliotInput = UserPipeInput.defaultPPMD().copyWith(
        brandName: 'Huliot',
        sampleId: 'SMP-HLT-303',
      );
      final huliotAudit = FlowTestingPhysicsEngine.runFullAuditSuite(huliotInput);
      final huliotHtml = FlowTestingReportService.generateReportHtml(huliotAudit);

      expect(huliotHtml, contains('Brand: Huliot - Tested Sample'));
      expect(huliotHtml, contains('Result is for this tested sample only'));
      expect(huliotHtml, contains('SMP-HLT-303'));
    });
  });

  group('Flow Testing Lab - 4 New Features Verification (Audio, Exploded View, Comparison Matrix, Thermal Elongation)', () {
    test('FEATURE 1: Audio synthesizer logic / sound level labels derived from live dB(A)', () {
      // 1. PP-MD: ~12.8 dB(A) <= 15 -> "Silent Flow - Low Noise"
      final ppmd = UserPipeInput.defaultPPMD();
      final ppmdAnalysis = FillerAcousticAnalysis.evaluate(input: ppmd, mechanicalPass: true);
      expect(ppmdAnalysis.measuredSoundDbA, lessThanOrEqualTo(15.0));
      expect(FlowTestingAudioService.getAcousticLabel(ppmdAnalysis.measuredSoundDbA), 'Silent Flow - Low Noise');

      // 2. Standard PVC: ~22.4 dB(A) (16-25) -> "Standard Flow - Light Vibration"
      final pvc = UserPipeInput.defaultPVC();
      final pvcAnalysis = FillerAcousticAnalysis.evaluate(input: pvc, mechanicalPass: true);
      expect(pvcAnalysis.measuredSoundDbA, inInclusiveRange(16.0, 25.0));
      expect(FlowTestingAudioService.getAcousticLabel(pvcAnalysis.measuredSoundDbA), 'Standard Flow - Light Vibration');

      // 3. High Chalk (1.90 g/cm³): 29.8 dB(A) > 25 -> "Loud - Only Weight Increased, Not Acoustic"
      final highChalk = UserPipeInput.defaultPurePP().copyWith(density: 1.900);
      final chalkAnalysis = FillerAcousticAnalysis.evaluate(input: highChalk, mechanicalPass: true);
      expect(chalkAnalysis.measuredSoundDbA, greaterThan(25.0));
      expect(
        FlowTestingAudioService.getAcousticLabel(chalkAnalysis.measuredSoundDbA, isHighChalk: true),
        'Loud - Only Weight Increased, Not Acoustic',
      );
    });

    test('FEATURE 2: 3D Exploded View & Cutaway properties', () {
      final pp = UserPipeInput.defaultPPCopolymer();
      expect(pp.isThreeLayer, isTrue);
      expect(pp.showCutaway, isTrue);
      expect(pp.showExplodedView, isFalse);

      final explodedPP = pp.copyWith(showExplodedView: true, explodeDistancePct: 75.0);
      expect(explodedPP.showExplodedView, isTrue);
      expect(explodedPP.explodeDistancePct, 75.0);

      // PVC & HDPE are mono-wall
      final pvc = UserPipeInput.defaultPVC();
      expect(pvc.isThreeLayer, isFalse);
    });

    test('FEATURE 3: Quick Comparison Table shows all 6 rows & disclaimer with generic names', () {
      expect(PipeComparisonMatrix.rows.length, 6);

      // Verify Row 1: Density
      expect(PipeComparisonMatrix.rows[0].parameter, contains('Density'));
      expect(PipeComparisonMatrix.rows[0].ppMdAcoustic, 'PP-MD 1.18-1.40');
      expect(PipeComparisonMatrix.rows[0].highChalkLoaded, 'High Chalk 1.90');
      expect(PipeComparisonMatrix.rows[0].standardPvc, 'PVC 1.40-1.46');

      // Verify Row 2: Sound dB(A)
      expect(PipeComparisonMatrix.rows[1].parameter, contains('Sound dB(A)'));
      expect(PipeComparisonMatrix.rows[1].ppMdAcoustic, 'PP-MD ~12-13');
      expect(PipeComparisonMatrix.rows[1].highChalkLoaded, 'High Chalk ~28-30 (Loud)');
      expect(PipeComparisonMatrix.rows[1].standardPvc, 'PVC ~22-25');

      // Verify Row 3: Impact at -10°C
      expect(PipeComparisonMatrix.rows[2].parameter, contains('Impact at -10°C'));
      expect(PipeComparisonMatrix.rows[2].ppMdAcoustic, 'PP-MD Pass - Ductile');
      expect(PipeComparisonMatrix.rows[2].highChalkLoaded, 'High Chalk Fail - Brittle Crack');

      // Verify Row 4: Max Continuous Temp
      expect(PipeComparisonMatrix.rows[3].parameter, contains('Max Continuous Temp'));
      expect(PipeComparisonMatrix.rows[3].ppMdAcoustic, 'PP-MD 95°C');
      expect(PipeComparisonMatrix.rows[3].standardPvc, 'PVC 60°C');

      // Verify Row 5: Expected Lifespan
      expect(PipeComparisonMatrix.rows[4].parameter, contains('Expected Lifespan'));
      expect(PipeComparisonMatrix.rows[4].ppMdAcoustic, 'PP-MD 50 Years');
      expect(PipeComparisonMatrix.rows[4].highChalkLoaded, 'High Chalk Reduced - Early Crack Risk');

      // Verify Row 6: Ring Stiffness SN
      expect(PipeComparisonMatrix.rows[5].parameter, contains('Ring Stiffness SN'));
      expect(PipeComparisonMatrix.rows[5].ppMdAcoustic, 'PP-MD SN >=4');
      expect(PipeComparisonMatrix.rows[5].highChalkLoaded, 'High Chalk SN >=4 but Brittle');

      // Verify Disclaimer
      expect(PipeComparisonMatrix.disclaimer, "Values are from this Lab's tests + standard limits. Result is for tested sample only.");

      // Strict Marketing Rule: NO "Huliot PP" or "Huliot PVC" inside rows
      for (final r in PipeComparisonMatrix.rows) {
        expect(r.ppMdAcoustic, isNot(contains('Huliot')));
        expect(r.highChalkLoaded, isNot(contains('Huliot')));
        expect(r.standardPvc, isNot(contains('Huliot')));
      }
    });

    test('FEATURE 4: Thermal Elongation formula Delta L = alpha x L x Delta T & Rubber Clamp vs Fixed Clamp', () {
      // 3m PP pipe at 95°C with Room Temp 23°C (Delta T = 72°C)
      // Delta L = 0.15 x 3 x 72 = 32.4 mm
      final hotPP = UserPipeInput.defaultPPCopolymer().copyWith(
        pipeLengthM: 3.0,
        hotWaterTempC: 95.0,
      );

      expect(hotPP.thermalExpansionAlpha, 0.15);
      expect(hotPP.thermalDeltaT, 72.0);
      expect(hotPP.thermalElongationMm, closeTo(32.4, 0.001));
      expect(hotPP.thermalElongationCm, closeTo(3.24, 0.001));

      // With Acoustic Rubber Clamp: Safe, no buckling
      expect(hotPP.clampIsAcousticRubber, isTrue);
      expect(hotPP.hasThermalBuckling, isFalse);
      expect(hotPP.recommendedClampSpacing, 'Clamp every 1.0 m horizontal, 1.5 m vertical');

      // With Fixed Clamp (Wrong): Buckling Risk triggered
      final fixedClampPP = hotPP.copyWith(clampIsAcousticRubber: false);
      expect(fixedClampPP.clampIsAcousticRubber, isFalse);
      expect(fixedClampPP.hasThermalBuckling, isTrue);
      expect(fixedClampPP.activeFailureMode, PipeFailureMode.thermalBuckling);
    });
  });
}
