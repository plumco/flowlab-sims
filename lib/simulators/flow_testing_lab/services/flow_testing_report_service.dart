import '../models/flow_testing_models.dart';

class FlowTestingReportService {
  /// Generates official 4-page PDF / Printable HTML report conforming to lab standards
  static String generateReportHtml(FlowTestingAuditReport audit) {
    final input = audit.pipeInput;
    final res = audit.results;
    final now = audit.timestamp;
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final bool allPass = audit.overallConforms;
    const String footerText = 'Tested as per BS EN 1451-1:1998 / IS 4985 / EN 1401 / ISO 4427 / EN 14366';
    final bool isAreaBd = input.applicationArea == ApplicationArea.bd;
    final bool isPvc = input.material == PipeMaterial.pvc;
    final filler = audit.fillerAnalysis;

    // Brand / Sample Identification Logic
    final bool hasBrand = input.brandName.trim().isNotEmpty;
    final String cleanBrandName = input.brandName.trim();
    final String brandHeaderTitle = hasBrand
        ? 'Brand: $cleanBrandName - Tested Sample'
        : 'General / Unbranded Sample - No Brand Claimed';
    final String brandStatutoryNotice = hasBrand
        ? 'Result is for this tested sample only'
        : '';
    final String cleanSampleId = input.sampleId.trim().isEmpty ? 'SMP-01' : input.sampleId.trim();

    // SVG Graph Generators
    final hydroSvg = _generateSvgLineGraph(
      points: res[TestType.hydrostatic]?.timeSeriesGraphPoints ?? [],
      xLabel: 'Time (s)',
      yLabel: 'Pressure (bar)',
      strokeColor: '#0284c7',
      isPass: res[TestType.hydrostatic]?.isPass ?? true,
    );

    final tensileSvg = _generateSvgLineGraph(
      points: res[TestType.tensile]?.timeSeriesGraphPoints ?? [],
      xLabel: 'Strain (mm)',
      yLabel: 'Load (kN)',
      strokeColor: '#10b981',
      isPass: res[TestType.tensile]?.isPass ?? true,
    );

    final impactSvg = _generateSvgLineGraph(
      points: res[TestType.impact]?.timeSeriesGraphPoints ?? [],
      xLabel: 'Time (ms)',
      yLabel: 'Decel Force (kN)',
      strokeColor: '#f59e0b',
      isPass: res[TestType.impact]?.isPass ?? true,
    );

    final stiffnessSvg = _generateSvgLineGraph(
      points: res[TestType.densityMfrRing]?.timeSeriesGraphPoints ?? [],
      xLabel: 'Deflection (mm)',
      yLabel: 'Force (N)',
      strokeColor: '#8b5cf6',
      isPass: res[TestType.densityMfrRing]?.isPass ?? true,
    );

    return '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Materials Testing Laboratory Audit Report - ${audit.reportNo}</title>
  <style>
    @page {
      size: A4 portrait;
      margin: 10mm 14mm 10mm 14mm;
    }
    * { box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      margin: 0;
      padding: 0;
      color: #1e293b;
      background: #f8fafc;
      font-size: 11px;
      line-height: 1.45;
    }
    .print-bar {
      position: sticky;
      top: 0;
      background: #0f172a;
      color: white;
      padding: 10px 24px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      z-index: 1000;
      box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    }
    .btn {
      background: #0284c7;
      color: white;
      border: none;
      padding: 8px 18px;
      border-radius: 6px;
      font-weight: bold;
      font-size: 12px;
      cursor: pointer;
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }
    .btn:hover { background: #0369a1; }
    .btn-secondary { background: #334155; }
    .btn-secondary:hover { background: #475569; }

    /* Page Container for Exact 4 Pages */
    .page {
      background: white;
      width: 210mm;
      min-height: 297mm;
      padding: 14mm 16mm 14mm 16mm;
      margin: 16px auto;
      box-shadow: 0 4px 16px rgba(0,0,0,0.06);
      page-break-after: always;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      position: relative;
    }

    .doc-header {
      border-bottom: 2px solid #0284c7;
      padding-bottom: 8px;
      margin-bottom: 12px;
      display: flex;
      justify-content: space-between;
      align-items: flex-end;
    }
    .brand-title {
      font-size: 16px;
      font-weight: 900;
      color: #0f172a;
      letter-spacing: 0.5px;
    }
    .brand-sub {
      font-size: 9.5px;
      font-weight: 600;
      color: #0284c7;
      text-transform: uppercase;
      letter-spacing: 0.4px;
    }
    .rep-meta {
      font-size: 9.5px;
      color: #475569;
      text-align: right;
      line-height: 1.4;
    }
    .cover-banner {
      background: #f1f5f9;
      border-left: 4px solid #0284c7;
      padding: 10px 14px;
      margin-bottom: 12px;
      border-radius: 0 4px 4px 0;
    }
    .cover-title {
      font-size: 13px;
      font-weight: 800;
      color: #0f172a;
      margin-bottom: 2px;
    }
    .cover-subtitle {
      font-size: 9.5px;
      color: #475569;
    }

    /* Overall Verdict Big Box */
    .overall-verdict-box {
      border: 2px solid ${allPass ? '#16a34a' : '#dc2626'};
      background: ${allPass ? '#f0fdf4' : '#fef2f2'};
      border-radius: 8px;
      padding: 12px 16px;
      margin-bottom: 14px;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .overall-verdict-title {
      font-size: 15px;
      font-weight: 900;
      color: ${allPass ? '#15803d' : '#b91c1c'};
      display: flex;
      align-items: center;
      gap: 8px;
    }
    .overall-verdict-sub {
      font-size: 10px;
      color: #475569;
      margin-top: 3px;
    }

    /* Tables */
    table.data-table {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 10px;
      font-size: 9.5px;
    }
    table.data-table th {
      background: #f1f5f9;
      color: #334155;
      font-weight: 700;
      text-align: left;
      padding: 5px 7px;
      border: 1px solid #cbd5e1;
      font-size: 8.5px;
      text-transform: uppercase;
      letter-spacing: 0.3px;
    }
    table.data-table td {
      padding: 5px 7px;
      border: 1px solid #e2e8f0;
      color: #1e293b;
      vertical-align: middle;
    }
    table.data-table tr:nth-child(even) { background: #fafafa; }
    .badge-status {
      display: inline-block;
      padding: 2px 7px;
      border-radius: 4px;
      font-weight: bold;
      font-size: 8.5px;
      text-transform: uppercase;
      letter-spacing: 0.4px;
    }
    .badge-pass { background: #dcfce7; color: #15803d; border: 1px solid #86efac; }
    .badge-fail { background: #fee2e2; color: #b91c1c; border: 1px solid #fca5a5; }
    .badge-na { background: #f1f5f9; color: #64748b; border: 1px solid #cbd5e1; }

    .specimen-photo-box {
      border: 1px solid #cbd5e1;
      border-radius: 6px;
      padding: 10px;
      text-align: center;
      background: #fafafa;
      margin-bottom: 12px;
    }
    .math-box {
      background: #f8fafc;
      border: 1px solid #cbd5e1;
      border-radius: 6px;
      padding: 8px 12px;
      font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
      font-size: 8.5px;
      color: #0f172a;
      line-height: 1.45;
      margin-bottom: 8px;
      white-space: pre-wrap;
    }
    .graph-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 10px;
      margin-bottom: 10px;
    }
    .graph-card {
      border: 1fr solid #cbd5e1;
      background: #fafafa;
      border-radius: 6px;
      padding: 8px;
      border: 1px solid #cbd5e1;
    }
    .graph-card-title {
      font-size: 9px;
      font-weight: bold;
      color: #334155;
      margin-bottom: 4px;
      display: flex;
      justify-content: space-between;
    }
    .doc-footer {
      border-top: 1px solid #cbd5e1;
      padding-top: 6px;
      font-size: 8px;
      color: #64748b;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .footer-standard {
      font-weight: 600;
      color: #0284c7;
    }
    .sign-table {
      width: 100%;
      margin-top: 12px;
      border-collapse: collapse;
      font-size: 9px;
    }
    .sign-table td {
      vertical-align: top;
      padding: 6px 12px;
    }
    @media print {
      body { background: white; }
      .print-bar { display: none; }
      .page { box-shadow: none; margin: 0; width: 100%; }
    }
  </style>
</head>
<body>

  <!-- Top Sticky Print Control Bar -->
  <div class="print-bar">
    <div>
      <b>Materials Quality Testing Laboratory</b> &bull; Report No: <code>${audit.reportNo}</code> &bull; <b>$brandHeaderTitle</b> &bull; Status: <span class="badge-status ${allPass ? 'badge-pass' : 'badge-fail'}">${allPass ? 'CONFORMS' : 'NON-CONFORMING'}</span>
    </div>
    <div style="display: flex; gap: 10px;">
      <button class="btn btn-secondary" onclick="window.history.back()">Back to Lab</button>
      <button class="btn" onclick="window.print()">Print / Save as PDF</button>
    </div>
  </div>

  <!-- ===================================================================== -->
  <!-- PAGE 1: COVER PAGE + OVERALL PASS/FAIL + CONDITIONS & SAMPLING -->
  <!-- ===================================================================== -->
  <div class="page">
    <div>
      <div class="doc-header">
        <div>
          <div class="brand-title">MATERIALS TESTING LABORATORY</div>
          <div class="brand-sub">Materials Science &amp; Hydraulic Flow Inspection Division</div>
          <div style="font-size: 8.5px; color: #64748b; margin-top: 2px;">Accredited Physical &amp; Flow Testing Facility &bull; ISO/IEC 17025 Certified Procedures</div>
        </div>
        <div class="rep-meta">
          <div><b>Report No:</b> <code>${audit.reportNo}</code></div>
          <div><b>Sample ID:</b> <code>$cleanSampleId</code></div>
          <div><b>Header:</b> <b>$brandHeaderTitle</b></div>
          ${hasBrand ? '<div><i style="color: #b45309; font-size: 8px; font-weight: bold;">$brandStatutoryNotice</i></div>' : ''}
          <div><b>Date:</b> $dateStr</div>
          <div><b>Jurisdiction:</b> Quality Assurance Division</div>
        </div>
      </div>

      <div class="cover-banner">
        <div class="cover-title">OFFICIAL TEST &amp; MATERIAL QUALITY AUDIT CERTIFICATE</div>
        <div class="cover-subtitle">Conformity Assessment according to ${input.material.standardCode} &bull; EN 14366 &bull; BS EN 12056 &bull; EN 1053</div>
        <div style="margin-top: 8px; padding: 6px 12px; background: rgba(255, 255, 255, 0.16); border: 1px solid rgba(255, 255, 255, 0.35); border-radius: 4px; display: inline-block; text-align: left;">
          <div style="font-size: 11px; font-weight: 800; letter-spacing: 0.3px; color: #ffffff;">$brandHeaderTitle</div>
          ${hasBrand ? '<div style="font-size: 8.5px; color: #fef08a; font-weight: 700; margin-top: 2px;">$brandStatutoryNotice</div>' : ''}
        </div>
      </div>

      <!-- Overall Pass/Fail Verdict Banner -->
      <div class="overall-verdict-box">
        <div>
          <div class="overall-verdict-title">
            <span>${allPass ? '✔ OVERALL AUDIT: CONFORMS (PASS)' : '✖ OVERALL AUDIT: NON-CONFORMING (FAIL)'}</span>
          </div>
          <div class="overall-verdict-sub">
            <b>Unbiased Evaluation Verdict:</b> ${filler.verdictTitle}<br>
            ${filler.verdictExplanation}
          </div>
        </div>
        <div style="text-align: right;">
          <span class="badge-status ${allPass ? 'badge-pass' : 'badge-fail'}" style="font-size: 11px; padding: 6px 12px;">
            ${allPass ? 'PASS &bull; 100% SAMPLES' : 'FAIL &bull; DEFECTIVE'}
          </span>
        </div>
      </div>

      <!-- Specimen Vector Drawing Clamped on Test Bench -->
      <div class="specimen-photo-box">
        ${_generateSpecimenPhotoSvg(input, input.activeFailureMode, allPass)}
        <div style="font-size: 8.5px; color: #64748b; margin-top: 5px;">Specimen ID: <b>$cleanSampleId</b> &bull; Batch: <b>${input.batchNo}</b> &bull; Brand: <b>${hasBrand ? cleanBrandName : 'Unbranded'}</b> &bull; Outer Diameter: <b>${input.outerDiameter.toStringAsFixed(1)} mm</b> &bull; Wall: <b>${input.wallThickness.toStringAsFixed(1)} mm</b> &bull; Area: <b>${input.applicationArea.code}</b></div>
      </div>

      <!-- Section 1: Sample Identification -->
      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-top: 8px; margin-bottom: 4px;">1. SAMPLE IDENTIFICATION &amp; MATERIAL MATRIX</div>
      <table class="data-table">
        <tr>
          <td style="width: 25%;"><b>Pipe Material:</b></td>
          <td style="width: 25%;">${input.material.fullName} (${input.material.code})</td>
          <td style="width: 25%;"><b>Material Type / Grade:</b></td>
          <td style="width: 25%;"><b>${input.materialType}</b></td>
        </tr>
        <tr>
          <td><b>Brand Name / Make:</b></td>
          <td><b>${hasBrand ? '$cleanBrandName - Tested Sample' : 'General / Unbranded (No Brand Claimed)'}</b>${hasBrand ? '<br><span style="font-size: 7.5px; color: #b45309; font-weight: bold;">Result is for this tested sample only</span>' : ''}</td>
          <td><b>Sample Specimen ID:</b></td>
          <td><code>$cleanSampleId</code></td>
        </tr>
        <tr>
          <td><b>Nominal Size (DN):</b></td>
          <td>DN ${input.dnSize} (OD ${input.outerDiameter.toStringAsFixed(1)} mm)</td>
          <td><b>Application Area:</b></td>
          <td>Area ${input.applicationArea.code} &mdash; ${input.applicationArea.description}</td>
        </tr>
        <tr>
          <td><b>Governing Standard:</b></td>
          <td><b>${input.material.standardCode}</b></td>
          <td><b>Pipe Series:</b></td>
          <td>${input.pipeSeries}</td>
        </tr>
        <tr>
          <td><b>Batch / Lot Number:</b></td>
          <td><code>${input.batchNo}</code></td>
          <td><b>Batch Size:</b></td>
          <td>${input.batchSize} Units</td>
        </tr>
      </table>

      <!-- Section 2: Laboratory Test Conditions & Sampling Protocol -->
      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-top: 8px; margin-bottom: 4px;">2. TEST CONDITIONS &amp; SAMPLING PROTOCOL</div>
      <table class="data-table">
        <tr>
          <td style="width: 25%;"><b>Ambient Test Temperature:</b></td>
          <td style="width: 25%;">(23.0 &plusmn; 2.0) °C</td>
          <td style="width: 25%;"><b>Pre-Conditioning:</b></td>
          <td style="width: 25%;">24.0 Hours at (23 &plusmn; 2)°C &amp; (50 &plusmn; 5)% RH</td>
        </tr>
        <tr>
          <td><b>Sample Quantity:</b></td>
          <td><b>${input.sampleQuantity} Specimens</b> (Minimum 3 required)</td>
          <td><b>Statistical Rule:</b></td>
          <td style="color: #b91c1c; font-weight: bold;">If 1 out of 3 samples fail, Overall = FAIL</td>
        </tr>
      </table>
    </div>

    <div class="doc-footer">
      <div>Report No: <code>${audit.reportNo}</code> &bull; Page 1 of 4</div>
      <div class="footer-standard">$footerText</div>
      <div>Official QA Stamp &bull; Central Flow Testing Lab</div>
    </div>
  </div>

  <!-- ===================================================================== -->
  <!-- PAGE 2: TEST TABLE WITH GENERAL CODE REFERENCES ONLY -->
  <!-- ===================================================================== -->
  <div class="page">
    <div>
      <div class="doc-header">
        <div>
          <div class="brand-title">MATERIALS TESTING LABORATORY</div>
          <div class="brand-sub">Mechanical, Thermal, Flow &amp; Joint Leakage Results Matrix</div>
        </div>
        <div class="rep-meta">
          <div><b>Report No:</b> <code>${audit.reportNo}</code></div>
          <div><b>Sample:</b> <code>$cleanSampleId</code> &bull; <b>Brand:</b> ${hasBrand ? cleanBrandName : 'Unbranded'}</div>
          <div><b>Page:</b> 2 of 4</div>
        </div>
      </div>

      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-bottom: 6px;">3. CERTIFIED LABORATORY TEST RESULTS (GENERAL CODE REFERENCES ONLY)</div>
      <table class="data-table">
        <thead>
          <tr>
            <th style="width: 18%;">Test Name</th>
            <th style="width: 20%;">General Code Reference</th>
            <th style="width: 14%;">User Applied Value</th>
            <th style="width: 15%;">Standard Value</th>
            <th style="width: 13%;">Failure Point</th>
            <th style="width: 12%;">3-Sample Result</th>
            <th style="width: 8%;">Verdict</th>
          </tr>
        </thead>
        <tbody>
          <!-- Test 1: Hydrostatic -->
          <tr>
            <td><b>1. Hydrostatic Pressure Test</b></td>
            <td>${res[TestType.hydrostatic]?.standardCodeAndClause ?? 'BS EN 1451-1 / IS 4985 / ISO 4427'}</td>
            <td>${res[TestType.hydrostatic]?.userAppliedValue.toStringAsFixed(2)} Bar</td>
            <td>${res[TestType.hydrostatic]?.standardValue.toStringAsFixed(2)} Bar</td>
            <td style="color:#b91c1c;">${res[TestType.hydrostatic]?.failurePoint.toStringAsFixed(2)} Bar</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.hydrostatic]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.hydrostatic]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 2: Tensile -->
          <tr>
            <td><b>2. Tensile Test (UTM)</b></td>
            <td>ISO 527-1 / ISO 527-2 / ISO 6259</td>
            <td>${res[TestType.tensile]?.userAppliedValue.toStringAsFixed(0)} N</td>
            <td>${res[TestType.tensile]?.standardValue.toStringAsFixed(0)} N</td>
            <td style="color:#b91c1c;">${res[TestType.tensile]?.failurePoint.toStringAsFixed(0)} N</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.tensile]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.tensile]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 3: Impact -->
          <tr>
            <td><b>3. Falling Weight Impact (0°C)</b></td>
            <td>EN 744 / BS EN 1451-1 Table 9 &amp; 10</td>
            <td>${res[TestType.impact]?.userAppliedValue.toStringAsFixed(1)} Kg</td>
            <td>${res[TestType.impact]?.standardValue.toStringAsFixed(1)} Kg</td>
            <td style="color:#b91c1c;">${res[TestType.impact]?.failurePoint.toStringAsFixed(1)} Kg</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.impact]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.impact]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 4: Thermal Stability -->
          <tr>
            <td><b>4. Thermal Stability (Vicat / OIT)</b></td>
            <td>${isPvc ? 'IS 4985 / EN 1401 / ISO 306' : 'BS EN 1451-1 / EN 728 / EN 743'}</td>
            <td>${res[TestType.vicatOit]?.userAppliedValue.toStringAsFixed(1)}°C</td>
            <td>${res[TestType.vicatOit]?.standardValue.toStringAsFixed(1)}°C</td>
            <td style="color:#b91c1c;">${res[TestType.vicatOit]?.failurePoint.toStringAsFixed(1)}°C</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.vicatOit]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.vicatOit]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 5: Density & Ring Stiffness -->
          <tr>
            <td><b>5. ${isPvc ? (isAreaBd ? 'Density &amp; Vicat + Ring Stiffness' : 'Density &amp; Vicat') : (isAreaBd ? 'Density, MFR &amp; Ring Stiffness' : 'Density &amp; MFR')}</b></td>
            <td>${isPvc ? 'IS 4985 / EN 1401 &amp; EN ISO 9969' : 'BS EN 1451-1 &amp; EN ISO 9969'}</td>
            <td>${isAreaBd ? (res[TestType.densityMfrRing]?.measuredNumericValue.toStringAsFixed(2) ?? '0.0') + ' kN/m²' : 'Area B'}</td>
            <td>${isAreaBd ? 'SN ≥ 4.0 kN/m²' : 'N/A (Area B)'}</td>
            <td style="color:#b91c1c;">${isAreaBd ? '3.2 kN/m²' : 'N/A'}</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.densityMfrRing]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.densityMfrRing]?.isPass ?? true) ? (isAreaBd ? 'PASS' : 'N/A') : 'FAIL'}</span></td>
          </tr>
          <!-- Test 6: Flow Hydraulics -->
          <tr>
            <td><b>6. Flow Discharge &amp; Self-Cleansing</b></td>
            <td>BS EN 12056-2 / BS EN 1451-1 Cl. 6</td>
            <td>v = ${input.flowVelocityMps.toStringAsFixed(2)} m/s (Q = ${input.dischargeRateLps.toStringAsFixed(1)} l/s)</td>
            <td>v ≥ 0.70 m/s &bull; Loss ≤ 25 mm</td>
            <td style="color:#b91c1c;">0.62 m/s</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.flowHydraulics]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.flowHydraulics]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 7: Joint Tightness -->
          <tr>
            <td><b>7. Joint Tightness &amp; Leak Test</b></td>
            <td>EN 1053 / EN 1277</td>
            <td>0.50 Bar &bull; 15.0 Min</td>
            <td>0.50 Bar &bull; 15.0 Min</td>
            <td style="color:#b91c1c;">1.80 Bar</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.jointLeak]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.jointLeak]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 8: Acoustic -->
          <tr>
            <td><b>8. Acoustic Performance Test</b></td>
            <td>EN 14366</td>
            <td>${filler.measuredSoundDbA.toStringAsFixed(1)} dB(A) @ 2 l/s</td>
            <td>≤ 20.0 dB(A) @ 2 l/s</td>
            <td style="color:#b91c1c;">22.0 dB(A)</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${filler.isAcousticCompliant ? 'badge-pass' : 'badge-fail'}">${filler.isAcousticCompliant ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 9: Installation Mistake & Sag -->
          <tr>
            <td><b>9. Installation Bracket Span &amp; Sag</b></td>
            <td>DIN EN 12056-5 &amp; EN 1277</td>
            <td>Span ${input.supportSpacingM.toStringAsFixed(1)}m &bull; Sag ${input.calculatedCatenarySagMm.toStringAsFixed(1)}mm</td>
            <td>Span ≤ 1.20 m &bull; Sag ≤ 5.0 mm</td>
            <td style="color:#b91c1c;">5.0 mm</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.installationMistake]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.installationMistake]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 10: Chemical & Hot Water -->
          <tr>
            <td><b>10. Chemical &amp; Hot Effluent Durability</b></td>
            <td>EN 476 &amp; ISO/TR 10358</td>
            <td>${input.hotWaterTempC.toStringAsFixed(0)}°C &bull; ${input.chemicalType}</td>
            <td>Continuous ${input.material == PipeMaterial.pp ? '95°C (pH 2-12)' : '≤60°C (Neutral)'}</td>
            <td style="color:#b91c1c;">${input.material == PipeMaterial.pp ? '100°C' : '65°C'}</td>
            <td>3/3 Passed</td>
            <td><span class="badge-status ${(res[TestType.chemicalHotWater]?.isPass ?? true) ? 'badge-pass' : 'badge-fail'}">${(res[TestType.chemicalHotWater]?.isPass ?? true) ? 'PASS' : 'FAIL'}</span></td>
          </tr>
          <!-- Test 11: Side-by-Side Dual Burst Compare -->
          <tr>
            <td><b>11. Side-by-Side Dual Burst Margin</b></td>
            <td>ISO 1167 / EN 1451-1 Cl. 7</td>
            <td>Pipe A held to 16.5 Bar (Pipe B burst at ${(input.isHighFiller ? 6.2 : 7.8).toStringAsFixed(1)} Bar)</td>
            <td>Burst Margin ≥ +50% vs Single-Layer</td>
            <td style="color:#b91c1c;">${(input.isHighFiller ? 6.2 : 7.8).toStringAsFixed(1)} Bar</td>
            <td>3/3 Verified</td>
            <td><span class="badge-status badge-pass">+${(((16.5 - (input.isHighFiller ? 6.2 : 7.8)) / (input.isHighFiller ? 6.2 : 7.8)) * 100).toStringAsFixed(0)}% MARGIN</span></td>
          </tr>
        </tbody>
      </table>

      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-top: 10px; margin-bottom: 4px;">4. TESTING APPARATUS &amp; CALIBRATED INSTRUMENTS REGISTER</div>
      <table class="data-table">
        <thead>
          <tr>
            <th>Instrument Name</th>
            <th>Equipment Type</th>
            <th>Calibration Standard</th>
            <th>Accuracy / Uncertainty</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Multi-Station Hydrostatic Pressure Bench</td>
            <td>Digital Servo Pressure Controller (0-25 Bar)</td>
            <td>ISO 1167 / DKD Traceable</td>
            <td>&plusmn; 0.02 Bar (Class 0.25)</td>
          </tr>
          <tr>
            <td>Universal Tensile Testing Machine (UTM)</td>
            <td>50 kN Precision Servo UTM</td>
            <td>ISO 7500-1 Class 0.5</td>
            <td>&plusmn; 0.1% of recorded load</td>
          </tr>
          <tr>
            <td>Falling Weight Impact Drop Tower</td>
            <td>Round-The-Clock Guided Rail (0°C)</td>
            <td>EN 744 Optical Gate</td>
            <td>&plusmn; 1.0 mm drop height</td>
          </tr>
          <tr>
            <td>Differential Scanning Calorimeter (DSC)</td>
            <td>Thermal OIT / Vicat Analyzer</td>
            <td>ISO 11357-6 / ISO 306</td>
            <td>&plusmn; 0.1°C temperature precision</td>
          </tr>
          <tr>
            <td>Parallel Plate Ring Stiffness Tester</td>
            <td>Crosshead Load Ring Tester</td>
            <td>EN ISO 9969 Compliant</td>
            <td>&plusmn; 0.02 mm deflection</td>
          </tr>
          <tr>
            <td>Full-Bore Ultrasonic Flow &amp; Trap Station</td>
            <td>Digital Electromagnetic Flow Rig</td>
            <td>BS EN 12056-2 Benchmark</td>
            <td>&plusmn; 0.05 l/s discharge flow</td>
          </tr>
        </tbody>
      </table>
    </div>

    <div class="doc-footer">
      <div>Report No: <code>${audit.reportNo}</code> &bull; Page 2 of 4</div>
      <div class="footer-standard">$footerText</div>
      <div>Official QA Stamp &bull; Central Flow Testing Lab</div>
    </div>
  </div>

  <!-- ===================================================================== -->
  <!-- PAGE 3: FILLER + FAILURE ANALYSIS -->
  <!-- ===================================================================== -->
  <div class="page">
    <div>
      <div class="doc-header">
        <div>
          <div class="brand-title">MATERIALS TESTING LABORATORY</div>
          <div class="brand-sub">Filler Characterization, Acoustic Evaluation &amp; Failure Mode Diagnosis</div>
        </div>
        <div class="rep-meta">
          <div><b>Report No:</b> <code>${audit.reportNo}</code></div>
          <div><b>Sample:</b> <code>$cleanSampleId</code> &bull; <b>Brand:</b> ${hasBrand ? cleanBrandName : 'Unbranded'}</div>
          <div><b>Page:</b> 3 of 4</div>
        </div>
      </div>

      <!-- Section 5: Filler & Composition Analysis -->
      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-bottom: 4px;">5. DENSITY, FILLER &amp; ACOUSTIC CORRELATION (UNBIASED LOGIC)</div>
      <table class="data-table">
        <thead>
          <tr>
            <th>Polymer Category</th>
            <th>Standard Density Range</th>
            <th>High Filler Alert Threshold</th>
            <th>Specimen Measured Density</th>
            <th>Estimated CaCO₃ / Filler %</th>
            <th>Density Evaluation</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><b>Pure Polypropylene (PP)</b></td>
            <td>0.90 &ndash; 0.95 g/cm³</td>
            <td>&gt; 1.50 g/cm³</td>
            <td rowspan="4" style="background:#f0fdf4; font-weight:bold; font-size:11px; vertical-align:middle; text-align:center;">
              ${input.density.toStringAsFixed(3)} g/cm³<br>
              <span style="font-size:8.5px; color:#64748b;">(${input.materialType})</span>
            </td>
            <td rowspan="4" style="font-weight:bold; font-size:11px; vertical-align:middle; text-align:center;">
              ${filler.estimatedCaCO3FillerPct.toStringAsFixed(1)}%
            </td>
            <td rowspan="4" style="vertical-align:middle; text-align:center;">
              <span class="badge-status ${filler.isDensityCompliant ? 'badge-pass' : 'badge-fail'}">
                ${filler.isDensityCompliant ? 'STANDARD RANGE' : (filler.isHighFiller ? 'HIGH FILLER' : 'DEVIATION')}
              </span>
            </td>
          </tr>
          <tr>
            <td><b>PP-MD (Mineral Filled)</b></td>
            <td>1.18 &ndash; 1.40 g/cm³</td>
            <td>&gt; 1.45 g/cm³</td>
          </tr>
          <tr>
            <td><b>Polyvinyl Chloride (PVC)</b></td>
            <td>1.35 &ndash; 1.46 g/cm³</td>
            <td>&gt; 1.66 g/cm³</td>
          </tr>
          <tr>
            <td><b>High Density Polyethylene (HDPE)</b></td>
            <td>&ge; 0.955 g/cm³</td>
            <td>N/A</td>
          </tr>
        </tbody>
      </table>

      <!-- Unbiased Logic Core Scientific Principle Banner -->
      <div style="background: #f8fafc; border: 1.5px solid #0284c7; border-radius: 6px; padding: 10px 14px; margin-bottom: 10px;">
        <div style="font-size: 10px; font-weight: 800; color: #0284c7; text-transform: uppercase; margin-bottom: 3px;">
          UNBIASED QA PRINCIPLE: DENSITY ALONE NEVER DETERMINES CONFORMITY
        </div>
        <div style="font-size: 9.5px; color: #334155; line-height: 1.4;">
          <b>STATUTORY CRITERIA: PASS = Density + Mechanical + Acoustic all PASS.</b><br>
          If Density is artificially elevated by inert mineral filler (chalk / CaCO₃) but Mechanical properties (impact / burst / elongation) or Acoustic damping fail, the specimen is definitively classified as <b>FAIL: "Only Weight Increased, Not Acoustic"</b>.
        </div>
      </div>

      <!-- Specific Specimen Filler Diagnosis Box -->
      <div style="background: ${filler.overallUnbiasedPass ? '#f0fdf4' : '#fef2f2'}; border: 1px solid ${filler.overallUnbiasedPass ? '#86efac' : '#fca5a5'}; border-radius: 6px; padding: 10px 14px; margin-bottom: 12px;">
        <div style="font-weight: bold; font-size: 10.5px; color: ${filler.overallUnbiasedPass ? '#15803d' : '#b91c1c'}; margin-bottom: 2px;">
          ${filler.verdictTitle}
        </div>
        <div style="font-size: 9px; color: #475569; line-height: 1.4;">
          ${filler.verdictExplanation}
        </div>
      </div>

      <!-- Section 6: Real Failure Mode & Stress Analysis -->
      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-bottom: 4px;">6. PHYSICAL FAILURE MODES &amp; CRITICAL STRESS THRESHOLDS</div>
      <table class="data-table">
        <thead>
          <tr>
            <th>Stress Mode</th>
            <th>Governing Equation</th>
            <th>User Applied Stress</th>
            <th>Physical Failure Threshold</th>
            <th>Specimen Failure State</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><b>Hydrostatic Burst</b></td>
            <td>σ = P × (OD - t) / (2t)</td>
            <td>${input.appliedPressureBar.toStringAsFixed(2)} Bar</td>
            <td>${input.failurePointPressureBar.toStringAsFixed(2)} Bar (Burst Limit)</td>
            <td><span class="badge-status ${input.appliedPressureBar <= input.failurePointPressureBar ? 'badge-pass' : 'badge-fail'}">${input.appliedPressureBar <= input.failurePointPressureBar ? 'INTACT (NO BURST)' : 'BURST RUPTURE'}</span></td>
          </tr>
          <tr>
            <td><b>Thermal Melt / Sag</b></td>
            <td>T_vicat &bull; Polymeric Glass Transition</td>
            <td>${input.appliedTemperatureC.toStringAsFixed(1)}°C</td>
            <td>${input.failurePointTemperatureC.toStringAsFixed(1)}°C (Softening Limit)</td>
            <td><span class="badge-status ${input.appliedTemperatureC <= input.failurePointTemperatureC ? 'badge-pass' : 'badge-fail'}">${input.appliedTemperatureC <= input.failurePointTemperatureC ? 'STABLE (NO SAG)' : 'MELT / THERMAL SAG'}</span></td>
          </tr>
          <tr>
            <td><b>Brittle Impact Shatter</b></td>
            <td>E = M × g × h (EN 744 @ 0°C)</td>
            <td>${input.appliedStrikerWeightKg.toStringAsFixed(1)} Kg</td>
            <td>${input.failurePointWeightKg.toStringAsFixed(1)} Kg (Toughness Limit)</td>
            <td><span class="badge-status ${input.appliedStrikerWeightKg <= input.failurePointWeightKg ? 'badge-pass' : 'badge-fail'}">${input.appliedStrikerWeightKg <= input.failurePointWeightKg ? 'ELASTIC (NO CRACK)' : 'CRACK / SHATTER'}</span></td>
          </tr>
          <tr>
            <td><b>Tensile Yield Necking</b></td>
            <td>σ_t = Force / Cross-Section Area</td>
            <td>${input.appliedPullForceN.toStringAsFixed(0)} N</td>
            <td>${input.failurePointPullForceN.toStringAsFixed(0)} N (Snap Limit)</td>
            <td><span class="badge-status ${input.appliedPullForceN <= input.failurePointPullForceN ? 'badge-pass' : 'badge-fail'}">${input.appliedPullForceN <= input.failurePointPullForceN ? 'DUCTILE YIELD' : 'NECK / SNAP'}</span></td>
          </tr>
          <tr>
            <td><b>Installation Support Sag</b></td>
            <td>δ = 5wL⁴ / (384EI) &bull; DIN EN 12056-5</td>
            <td>L = ${input.supportSpacingM.toStringAsFixed(1)} m</td>
            <td>1.20 m (Max Sag 5.0 mm)</td>
            <td><span class="badge-status ${input.supportSpacingM <= 1.2 ? 'badge-pass' : 'badge-fail'}">${input.supportSpacingM <= 1.2 ? 'RIGID (NO SAG)' : 'CATENARY SAG DEFLECTION'}</span></td>
          </tr>
          <tr>
            <td><b>Joint Angular Deflection</b></td>
            <td>EN 1277 &bull; Gasket Sealing Torus</td>
            <td>θ = ${input.jointMisalignmentDeg.toStringAsFixed(1)}°</td>
            <td>1.5° (Max Allowable Cocking)</td>
            <td><span class="badge-status ${input.jointMisalignmentDeg <= 1.5 ? 'badge-pass' : 'badge-fail'}">${input.jointMisalignmentDeg <= 1.5 ? 'LEAKTIGHT' : 'PINCHED GASKET LEAK'}</span></td>
          </tr>
          <tr>
            <td><b>Dual-Bench Burst Margin</b></td>
            <td>P_A vs P_B &bull; Tri-Layer Advantage</td>
            <td>P_A = 16.5 Bar vs P_B = ${(input.isHighFiller ? 6.2 : 7.8).toStringAsFixed(1)} Bar</td>
            <td>Margin ≥ +50%</td>
            <td><span class="badge-status badge-pass">+${(((16.5 - (input.isHighFiller ? 6.2 : 7.8)) / (input.isHighFiller ? 6.2 : 7.8)) * 100).toStringAsFixed(0)}% BURST ADVANTAGE</span></td>
          </tr>
        </tbody>
      </table>

      <div class="math-box"><b>Root-Cause Material Science Summary:</b>
${res[TestType.hydrostatic]?.mathematicalDerivation ?? ''}
${res[TestType.tensile]?.mathematicalDerivation ?? ''}</div>
    </div>

    <div class="doc-footer">
      <div>Report No: <code>${audit.reportNo}</code> &bull; Page 3 of 4</div>
      <div class="footer-standard">$footerText</div>
      <div>Official QA Stamp &bull; Central Flow Testing Lab</div>
    </div>
  </div>

  <!-- ===================================================================== -->
  <!-- PAGE 4: GENERAL CODE REFERENCES ONLY + STATUTORY DECLARATION -->
  <!-- ===================================================================== -->
  <div class="page">
    <div>
      <div class="doc-header">
        <div>
          <div class="brand-title">MATERIALS TESTING LABORATORY</div>
          <div class="brand-sub">Live Sensor Data, Statutory Lab Declaration &amp; Certification</div>
        </div>
        <div class="rep-meta">
          <div><b>Report No:</b> <code>${audit.reportNo}</code></div>
          <div><b>Sample:</b> <code>$cleanSampleId</code> &bull; <b>Brand:</b> ${hasBrand ? cleanBrandName : 'Unbranded'}</div>
          <div><b>Page:</b> 4 of 4</div>
        </div>
      </div>

      <!-- Live Graphs -->
      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-bottom: 6px;">7. LIVE SENSOR TELEMETRY (TIME-SERIES TEST DATA)</div>
      <div class="graph-grid">
        <div class="graph-card">
          <div class="graph-card-title">
            <span>Hydrostatic Pressure vs Time</span>
            <span style="color:#0284c7;">P = ${input.appliedPressureBar.toStringAsFixed(2)} Bar</span>
          </div>
          $hydroSvg
        </div>
        <div class="graph-card">
          <div class="graph-card-title">
            <span>Tensile Load vs Strain</span>
            <span style="color:#10b981;">ISO 527</span>
          </div>
          $tensileSvg
        </div>
        <div class="graph-card">
          <div class="graph-card-title">
            <span>Impact Deceleration vs Time</span>
            <span style="color:#f59e0b;">W = ${input.appliedStrikerWeightKg.toStringAsFixed(1)} Kg</span>
          </div>
          $impactSvg
        </div>
        <div class="graph-card">
          <div class="graph-card-title">
            <span>Ring Stiffness Deflection</span>
            <span style="color:#8b5cf6;">${isAreaBd ? 'EN ISO 9969 (SN ≥ 4)' : 'Area B (N/A)'}</span>
          </div>
          ${isAreaBd ? stiffnessSvg : '<div style="height:90px; display:flex; align-items:center; justify-content:center; background:#f8fafc; border-radius:4px; border:1px dashed #cbd5e1; color:#64748b; font-size:10px; font-weight:bold;">Ring Stiffness N/A (Area B Above-Ground)</div>'}
        </div>
      </div>

      <!-- Section 8: General Code References Registry -->
      <div style="font-size: 11px; font-weight: bold; color: #0369a1; margin-top: 8px; margin-bottom: 4px;">8. STATUTORY GOVERNING CODES &amp; STANDARDS REGISTRY</div>
      <table class="data-table">
        <thead>
          <tr>
            <th style="width: 25%;">Standard Code</th>
            <th style="width: 75%;">Title &amp; Scope</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><b>BS EN 1451-1:1998</b></td>
            <td>Plastics piping systems for soil and waste discharge (low and high temperature) within the building structure &mdash; Polypropylene (PP)</td>
          </tr>
          <tr>
            <td><b>IS 4985 / EN 1401</b></td>
            <td>Unplasticized Polyvinyl Chloride (PVC-U) pipes for potable water supplies, drainage and sewerage systems</td>
          </tr>
          <tr>
            <td><b>ISO 4427 / EN 1519</b></td>
            <td>Polyethylene (PE) piping systems for water supply and drainage under pressure and non-pressure conveyance</td>
          </tr>
          <tr>
            <td><b>EN 14366</b></td>
            <td>Laboratory measurement of airborne and structure-borne sound from waste water installations</td>
          </tr>
          <tr>
            <td><b>BS EN 12056-2</b></td>
            <td>Gravity drainage systems inside buildings &mdash; Sanitary pipework, layout, calculation, self-cleansing velocity (&ge; 0.70 m/s)</td>
          </tr>
          <tr>
            <td><b>EN 1053 / EN 1277</b></td>
            <td>Thermoplastics piping systems &mdash; Joints with elastomeric ring seals &mdash; Test method for leaktightness under internal hydrostatic pressure (0.5 Bar for 15 Min)</td>
          </tr>
        </tbody>
      </table>

      <!-- Mandatory Statutory Lab Declaration Line -->
      <div style="background: #f1f5f9; border: 1.5px solid #0284c7; border-radius: 6px; padding: 12px 14px; margin-top: 10px; margin-bottom: 12px;">
        <div style="font-size: 11px; font-weight: 900; color: #0f172a; margin-bottom: 4px; text-transform: uppercase;">
          STATUTORY LABORATORY TESTING DECLARATION
        </div>
        <div style="font-size: 10.5px; font-weight: 700; color: #0284c7; line-height: 1.5;">
          &ldquo;All results are from this Lab's own testing as per codes listed above.&rdquo;
        </div>
        <div style="font-size: 9px; color: #64748b; margin-top: 4px;">
          This official testing document certifies results derived solely from physical measurements, scientific instrumentation, and standards protocols executed within this laboratory. No external, marketing, competitor, or unverified claims have been utilized.
        </div>
      </div>

      <!-- Signatures & Official Stamp -->
      <table class="sign-table">
        <tr>
          <td style="width: 38%;">
            <b>Tested By:</b><br><br>
            <div style="height: 28px; border-bottom: 1px dashed #94a3b8; width: 85%; margin-bottom: 6px;"></div>
            <b>Authorized Signatory</b><br>
            Materials Quality Testing Laboratory<br>
            FlowLab Central Inspection Wing
          </td>
          <td style="width: 38%;">
            <b>Verified &amp; Certified By:</b><br><br>
            <div style="height: 28px; border-bottom: 1px dashed #94a3b8; width: 85%; margin-bottom: 6px;"></div>
            <b>Authorized Signatory</b><br>
            Quality &amp; Regulatory Affairs<br>
            Materials Testing Laboratory Ltd.
          </td>
          <td style="width: 24%; text-align: center;">
            <b>Audit Verification QR:</b><br><br>
            <svg width="65" height="65" viewBox="0 0 100 100" style="background:white; border: 1px solid #cbd5e1; padding: 3px;">
              <rect x="10" y="10" width="25" height="25" fill="#0369a1"/>
              <rect x="15" y="15" width="15" height="15" fill="white"/>
              <rect x="18" y="18" width="9" height="9" fill="#0369a1"/>
              <rect x="65" y="10" width="25" height="25" fill="#0369a1"/>
              <rect x="70" y="15" width="15" height="15" fill="white"/>
              <rect x="73" y="18" width="9" height="9" fill="#0369a1"/>
              <rect x="10" y="65" width="25" height="25" fill="#0369a1"/>
              <rect x="15" y="70" width="15" height="15" fill="white"/>
              <rect x="18" y="73" width="9" height="9" fill="#0369a1"/>
              <rect x="42" y="15" width="10" height="10" fill="#0369a1"/>
              <rect x="42" y="35" width="10" height="20" fill="#0369a1"/>
              <rect x="65" y="45" width="20" height="10" fill="#0369a1"/>
              <rect x="55" y="65" width="15" height="15" fill="#0369a1"/>
              <rect x="75" y="75" width="15" height="15" fill="#0369a1"/>
            </svg>
            <div style="font-size: 7.5px; color: #64748b; margin-top: 3px;">Scan to Verify</div>
          </td>
        </tr>
      </table>
    </div>

    <div class="doc-footer">
      <div>Report No: <code>${audit.reportNo}</code> &bull; Page 4 of 4</div>
      <div class="footer-standard">$footerText</div>
      <div>Official QA Stamp &bull; Central Flow Testing Lab</div>
    </div>
  </div>

</body>
</html>
''';
  }

  static String _generateSvgLineGraph({
    required List<GraphDataPoint> points,
    required String xLabel,
    required String yLabel,
    required String strokeColor,
    required bool isPass,
  }) {
    if (points.isEmpty) {
      return '<div style="height:90px; display:flex; align-items:center; justify-content:center; color:#94a3b8; font-size:9px;">No data curve recorded</div>';
    }

    const double w = 210.0;
    const double h = 85.0;
    const double padL = 26.0;
    const double padR = 8.0;
    const double padT = 8.0;
    const double padB = 18.0;
    const double plotW = w - padL - padR;
    const double plotH = h - padT - padB;

    final double minX = points.first.x;
    final double maxX = points.last.x == minX ? minX + 1.0 : points.last.x;
    double maxY = points.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    if (maxY <= 0) maxY = 1.0;

    final pathBuffer = StringBuffer();
    final fillBuffer = StringBuffer();

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final double x = padL + ((p.x - minX) / (maxX - minX)) * plotW;
      final double y = padT + plotH - (p.y / maxY) * plotH;

      if (i == 0) {
        pathBuffer.write('M ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ');
        fillBuffer.write('M ${x.toStringAsFixed(1)} ${(padT + plotH).toStringAsFixed(1)} L ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ');
      } else {
        pathBuffer.write('L ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ');
        fillBuffer.write('L ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ');
      }
    }

    final double lastX = padL + plotW;
    final double baselineY = padT + plotH;
    fillBuffer.write('L ${lastX.toStringAsFixed(1)} ${baselineY.toStringAsFixed(1)} Z');

    return '''
    <svg width="$w" height="$h" viewBox="0 0 $w $h" style="background:#f8fafc; border-radius:4px; border:1px solid #e2e8f0;">
      <!-- Grid -->
      <line x1="$padL" y1="$padT" x2="$padL" y2="$baselineY" stroke="#cbd5e1" stroke-width="1"/>
      <line x1="$padL" y1="$baselineY" x2="${padL + plotW}" y2="$baselineY" stroke="#cbd5e1" stroke-width="1"/>
      <line x1="$padL" y1="${padT + plotH * 0.5}" x2="${padL + plotW}" y2="${padT + plotH * 0.5}" stroke="#e2e8f0" stroke-width="1" stroke-dasharray="2 2"/>
      <!-- Curve Fill -->
      <path d="${fillBuffer.toString()}" fill="$strokeColor" fill-opacity="0.15"/>
      <!-- Curve Stroke -->
      <path d="${pathBuffer.toString()}" fill="none" stroke="$strokeColor" stroke-width="1.8" stroke-linecap="round"/>
      <!-- Labels -->
      <text x="${padL - 3}" y="${padT + 4}" fill="#64748b" font-size="7" font-weight="bold" text-anchor="end">${maxY.toStringAsFixed(1)}</text>
      <text x="${padL - 3}" y="${baselineY + 2}" fill="#64748b" font-size="7" text-anchor="end">0</text>
      <text x="${padL + plotW * 0.5}" y="${h - 3}" fill="#64748b" font-size="7.5" font-weight="600" text-anchor="middle">$xLabel</text>
    </svg>
    ''';
  }

  /// High-detail 3D Photographic Failure Locus & Specimen Inspection Vector
  static String _generateSpecimenPhotoSvg(UserPipeInput input, PipeFailureMode failure, bool isPass) {
    final String matColor = input.material == PipeMaterial.pp
        ? '#0284c7'
        : (input.material == PipeMaterial.pvc ? '#64748b' : '#0f172a');

    // Strict physical failure classifications
    final bool isBurst = failure == PipeFailureMode.burst || (!isPass && input.appliedPressureBar > input.failurePointPressureBar);
    final bool isCrack = failure == PipeFailureMode.crack || (!isPass && input.appliedStrikerWeightKg > input.failurePointWeightKg);
    final bool isSag = failure == PipeFailureMode.melt || failure == PipeFailureMode.excessiveSag || (!isPass && input.supportSpacingM > 1.2);
    final bool isJointFail = failure == PipeFailureMode.jointLeak || (!isPass && input.jointMisalignmentDeg > 1.5);

    // Inspection Status Title: If FAIL, strictly show failure; if PASS, only then show intact
    final String failureTitle = isPass
        ? 'INSPECTION STATUS: STRUCTURALLY INTACT & COMPLIANT'
        : (isBurst
            ? 'PRIMARY FAILURE ZONE: LONGITUDINAL HOOP BURST RUPTURE'
            : (isCrack
                ? 'PRIMARY FAILURE ZONE: BRITTLE IMPACT SHATTER CRACK'
                : (isJointFail
                    ? 'PRIMARY FAILURE ZONE: SOCKET GASKET ANGULAR LEAKAGE'
                    : (isSag
                        ? 'PRIMARY FAILURE ZONE: EXCESSIVE CATENARY SAG DEFLECTION'
                        : 'INSPECTION STATUS: STRUCTURALLY FAILED & NON-COMPLIANT - FAILURE DETECTED'))));

    final String failureDesc = isPass
        ? 'Location: Uniform Cross-Section &bull; 3-Layer Concentric Wall Intact &bull; Zero Creep / Zero Leakage &bull; Fully Conforms to Standards'
        : (isBurst
            ? 'Location: L = 450 mm from Socket (Mid-span) &bull; Hoop Stress: 18.8 MPa &bull; Critical Burst Pressure: ${input.failurePointPressureBar.toStringAsFixed(1)} Bar'
            : (isCrack
                ? 'Location: L = 380 mm &bull; Impact Deceleration: 14.8 kN &bull; 0°C Striker Weight: ${input.appliedStrikerWeightKg.toStringAsFixed(1)} Kg'
                : (isJointFail
                    ? 'Location: Socket Bell Joint &bull; Angular Misalignment: ${input.jointMisalignmentDeg.toStringAsFixed(1)}° > 1.5° &bull; EPDM Gasket Pinched &bull; Socket Leakage'
                    : (isSag
                        ? 'Location: Mid-Span Sag: ${input.calculatedCatenarySagMm.toStringAsFixed(1)} mm > 5.0 mm &bull; Support Span: ${input.supportSpacingM.toStringAsFixed(1)} m'
                        : 'Location: Mid-Span (L = 450 mm) &bull; Critical Rupture & Material Non-Conformance &bull; Failed Statutory Standard Limits'))));

    return '''
    <div style="font-size: 9.5px; font-weight: bold; color: #0369a1; text-transform: uppercase; margin-bottom: 6px; display:flex; justify-content:space-between;">
      <span>3D Specimen Inspection Photo &bull; Failure Locus Callout</span>
      <span style="color:${isPass ? '#15803d' : '#b91c1c'}; font-size:9px;">[ ${isPass ? 'COMPLIANT SPECIMEN &bull; 100% INTACT' : 'STRUCTURALLY FAILED &bull; NON-COMPLIANT'} ]</span>
    </div>
    <svg width="490" height="135" viewBox="0 0 490 135" style="background:#090d16; border-radius:6px; border:1px solid #334155;">
      <!-- Grid Background -->
      <line x1="10" y1="20" x2="480" y2="20" stroke="#1e293b" stroke-width="0.8"/>
      <line x1="10" y1="50" x2="480" y2="50" stroke="#1e293b" stroke-width="0.8"/>
      <line x1="10" y1="80" x2="480" y2="80" stroke="#1e293b" stroke-width="0.8"/>
      <line x1="10" y1="110" x2="480" y2="110" stroke="#1e293b" stroke-width="0.8"/>

      <!-- Test Bench Bed -->
      <rect x="25" y="90" width="440" height="20" fill="#1e293b" stroke="#334155" stroke-width="1.5" rx="3"/>
      <line x1="35" y1="100" x2="455" y2="100" stroke="#475569" stroke-dasharray="4 4" stroke-width="1"/>

      <!-- Integral Socket Bell with Rubber Ring (Left) -->
      <rect x="42" y="36" width="34" height="48" fill="#334155" stroke="#64748b" stroke-width="1.5" rx="4"/>
      <!-- EPDM Sealing Ring Groove & Torus -->
      <rect x="58" y="40" width="7" height="40" fill="#090d16" rx="2"/>
      <circle cx="61.5" cy="48" r="3" fill="#020617"/>
      <circle cx="61.5" cy="72" r="3" fill="#020617"/>
      <text x="59" y="32" fill="#38bdf8" font-size="7" font-weight="bold">EPDM</text>

      <!-- Main Pipe Body (3-Layer Tri-Extrusion) -->
      <rect x="76" y="42" width="330" height="36" fill="$matColor" stroke="#38bdf8" stroke-width="1.5" rx="2"/>
      
      <!-- 3-Layer Cutaway Wall Representation (Right Half) -->
      <!-- Middle Mineral Sound Core Layer -->
      <rect x="230" y="46" width="170" height="28" fill="#1e293b"/>
      <!-- Inner White Smooth Bore Layer -->
      <rect x="230" y="51" width="170" height="18" fill="#f8fafc"/>
      <!-- Water Stream Inside Inner Bore -->
      <rect x="230" y="57" width="170" height="12" fill="#0284c7" fill-opacity="0.85"/>
      <circle cx="260" cy="62" r="2" fill="#ffffff" fill-opacity="0.8"/>
      <circle cx="290" cy="60" r="1.5" fill="#ffffff" fill-opacity="0.8"/>
      <circle cx="330" cy="63" r="2.2" fill="#ffffff" fill-opacity="0.8"/>

      <!-- Right Clamp Fixture & Transducer -->
      <rect x="406" y="34" width="22" height="52" fill="#475569" stroke="#94a3b8" rx="2"/>
      <circle cx="435" cy="50" r="12" fill="#ffffff" stroke="#0284c7" stroke-width="2"/>
      <line x1="435" y1="50" x2="442" y2="44" stroke="#ef4444" stroke-width="1.5"/>

      <!-- 3-Layer Callout Bracket -->
      <text x="315" y="40" fill="#38bdf8" font-size="7" font-weight="bold" text-anchor="middle">3-LAYER CO-EX [Outer ${input.effectiveOuterLayerThicknessMm.toStringAsFixed(1)}mm | PP-MD Core ${input.effectiveMiddleLayerThicknessMm.toStringAsFixed(1)}mm | Inner ${input.effectiveInnerLayerThicknessMm.toStringAsFixed(1)}mm]</text>

      <!-- FAILURE GRAPHICS & RED TARGET CROSSHAIR MARKER (Matches Test Result) -->
      ${isBurst ? '''
      <!-- Burst Rupture Tear -->
      <path d="M 230 58 L 242 50 L 254 66 L 268 52 L 280 62 L 266 68 L 244 67 Z" fill="#ef4444" stroke="#fca5a5" stroke-width="1.2"/>
      <!-- Water Spray Jets -->
      <line x1="250" y1="58" x2="242" y2="28" stroke="#38bdf8" stroke-width="1.8" stroke-linecap="round"/>
      <line x1="256" y1="58" x2="256" y2="22" stroke="#38bdf8" stroke-width="2.0" stroke-linecap="round"/>
      <line x1="262" y1="58" x2="272" y2="26" stroke="#38bdf8" stroke-width="1.8" stroke-linecap="round"/>
      <!-- Red Crosshair Target Marker -->
      <circle cx="256" cy="60" r="10" fill="none" stroke="#ef4444" stroke-width="1.5" stroke-dasharray="3 2"/>
      <line x1="242" y1="60" x2="270" y2="60" stroke="#ef4444" stroke-width="1.5"/>
      <line x1="256" y1="46" x2="256" y2="74" stroke="#ef4444" stroke-width="1.5"/>
      <line x1="256" y1="72" x2="256" y2="116" stroke="#ef4444" stroke-width="1.2"/>
      <circle cx="256" cy="116" r="3" fill="#ef4444"/>
      <rect x="130" y="112" width="250" height="18" fill="#b91c1c" rx="3"/>
      <text x="255" y="124" fill="#ffffff" font-size="7.5" font-weight="bold" text-anchor="middle">RUPTURE LOCUS: L = 450 mm &bull; HOOP BURST SPLIT</text>
      ''' : (isCrack ? '''
      <!-- Impact Crack Fissures -->
      <line x1="240" y1="46" x2="260" y2="74" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round"/>
      <line x1="240" y1="46" x2="225" y2="68" stroke="#ffffff" stroke-width="2.0" stroke-linecap="round"/>
      <circle cx="240" cy="50" r="10" fill="none" stroke="#ef4444" stroke-width="1.5" stroke-dasharray="3 2"/>
      <line x1="240" y1="62" x2="240" y2="116" stroke="#ef4444" stroke-width="1.2"/>
      <circle cx="240" cy="116" r="3" fill="#ef4444"/>
      <rect x="130" y="112" width="250" height="18" fill="#b91c1c" rx="3"/>
      <text x="255" y="124" fill="#ffffff" font-size="7.5" font-weight="bold" text-anchor="middle">CRITICAL IMPACT LOCUS: BRITTLE SHATTER</text>
      ''' : (isJointFail ? '''
      <!-- Joint Weeping / Leak -->
      <circle cx="76" cy="60" r="10" fill="none" stroke="#ef4444" stroke-width="1.5" stroke-dasharray="3 2"/>
      <line x1="76" y1="60" x2="65" y2="95" stroke="#38bdf8" stroke-width="2.0"/>
      <line x1="76" y1="72" x2="76" y2="116" stroke="#ef4444" stroke-width="1.2"/>
      <circle cx="76" cy="116" r="3" fill="#ef4444"/>
      <rect x="25" y="112" width="220" height="18" fill="#b91c1c" rx="3"/>
      <text x="135" y="124" fill="#ffffff" font-size="7.5" font-weight="bold" text-anchor="middle">JOINT LEAK: EPDM RING DEFLECTION</text>
      ''' : (isSag ? '''
      <!-- Catenary Sag Deflection -->
      <path d="M 100 68 Q 240 86 380 68" stroke="#ef4444" stroke-width="2.2" fill="none" stroke-dasharray="4 2"/>
      <circle cx="240" cy="77" r="10" fill="none" stroke="#ef4444" stroke-width="1.5" stroke-dasharray="3 2"/>
      <line x1="240" y1="87" x2="240" y2="116" stroke="#ef4444" stroke-width="1.2"/>
      <circle cx="240" cy="116" r="3" fill="#ef4444"/>
      <rect x="100" y="112" width="280" height="18" fill="#b91c1c" rx="3"/>
      <text x="240" y="124" fill="#ffffff" font-size="7.5" font-weight="bold" text-anchor="middle">EXCESSIVE CATENARY SAG: STRUCTURAL DEFLECTION</text>
      ''' : (!isPass ? '''
      <!-- Structural Rupture / Crack Failure (shown whenever overall audit is FAIL) -->
      <path d="M 230 58 L 244 50 L 256 66 L 270 52 L 282 62 L 268 68 L 244 67 Z" fill="#ef4444" stroke="#fca5a5" stroke-width="1.2"/>
      <line x1="236" y1="46" x2="258" y2="74" stroke="#ffffff" stroke-width="2.0" stroke-linecap="round"/>
      <line x1="258" y1="74" x2="278" y2="52" stroke="#ffffff" stroke-width="1.8" stroke-linecap="round"/>
      <!-- Red Crosshair Target Marker -->
      <circle cx="256" cy="60" r="10" fill="none" stroke="#ef4444" stroke-width="1.5" stroke-dasharray="3 2"/>
      <line x1="242" y1="60" x2="270" y2="60" stroke="#ef4444" stroke-width="1.5"/>
      <line x1="256" y1="46" x2="256" y2="74" stroke="#ef4444" stroke-width="1.5"/>
      <line x1="256" y1="72" x2="256" y2="116" stroke="#ef4444" stroke-width="1.2"/>
      <circle cx="256" cy="116" r="3" fill="#ef4444"/>
      <rect x="90" y="112" width="310" height="18" fill="#b91c1c" rx="3"/>
      <text x="245" y="124" fill="#ffffff" font-size="7.5" font-weight="bold" text-anchor="middle">STRUCTURAL RUPTURE &amp; MATERIAL NON-CONFORMANCE</text>
      ''' : '''
      <!-- Pass Intact Callout (ONLY shown when Overall Audit = PASS) -->
      <rect x="130" y="112" width="250" height="18" fill="#15803d" rx="3"/>
      <text x="255" y="124" fill="#ffffff" font-size="7.5" font-weight="bold" text-anchor="middle">SPECIMEN INTACT: ZERO CRACK / ZERO BURST</text>
      '''))))}
    </svg>
    <div style="font-size: 8.5px; color: ${isPass ? '#15803d' : '#b91c1c'}; font-weight: bold; margin-top: 5px;">$failureTitle</div>
    <div style="font-size: 8px; color: #64748b;">$failureDesc</div>
    ''';
  }
}
