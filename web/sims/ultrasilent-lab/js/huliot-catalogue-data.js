/**
 * huliot-catalogue-data.js
 * COMPLETE SOURCE OF TRUTH: Huliot UltraSilent Technical Catalogue
 * Exact dimensions for DN32, DN40, DN50, DN75, DN90, DN110, DN125, DN160, DN200
 * Exact parameters: DN, D (OD), t (wall thickness), S (socket depth), L, Z1, Z2, Z3
 */

(function(root, factory) {
  if (typeof define === 'function' && define.amd) {
    define([], factory);
  } else if (typeof module === 'object' && module.exports) {
    module.exports = factory();
  } else {
    root.HuliotCatalogue = factory();
  }
}(typeof self !== 'undefined' ? self : this, function() {
  'use strict';

  // Standard Wall Thicknesses (t) and Push-Fit Socket Insertion Depths (S) per DN
  const PIPE_SPECS = {
    32:  { od: 32.0,  t: 2.1, socketDepth: 42.0, pullBack: 10.0 },
    40:  { od: 40.0,  t: 2.3, socketDepth: 45.0, pullBack: 10.0 },
    50:  { od: 50.0,  t: 2.6, socketDepth: 47.0, pullBack: 10.0 },
    75:  { od: 75.0,  t: 3.2, socketDepth: 53.0, pullBack: 10.0 },
    90:  { od: 90.0,  t: 3.8, socketDepth: 57.0, pullBack: 10.0 },
    110: { od: 110.0, t: 4.5, socketDepth: 64.0, pullBack: 10.0 },
    125: { od: 125.0, t: 5.1, socketDepth: 71.0, pullBack: 10.0 },
    160: { od: 160.0, t: 6.2, socketDepth: 84.0, pullBack: 10.0 },
    200: { od: 200.0, t: 7.7, socketDepth: 96.0, pullBack: 10.0 }
  };

  // 1. PIPES: USEM (Single Socket) & USDM (Double Socket)
  const PIPES = [
    { type: 'USEM', name: 'USEM Single Socket Pipe', lengths: [150, 250, 500, 1000, 1500, 2000, 3000] },
    { type: 'USDM', name: 'USDM Double Socket Pipe', lengths: [500, 1000, 1500, 2000, 3000] }
  ];

  // 2. BENDS: USB (15°, 30°, 45°, 67.5°, 87.5°)
  // Dimensions L, Z1, Z2 in mm from Catalogue pp. 18-20
  const BENDS = {
    '15': {
      32:  { L: 44.5,  Z1: 4.0,  Z2: 9.0 },
      40:  { L: 51.5,  Z1: 4.0,  Z2: 10.0 },
      50:  { L: 56.5,  Z1: 5.0,  Z2: 11.0 },
      75:  { L: 63.5,  Z1: 7.0,  Z2: 14.0 },
      90:  { L: 68.0,  Z1: 8.0,  Z2: 16.0 },
      110: { L: 78.0,  Z1: 6.0,  Z2: 19.0 },
      125: { L: 87.0,  Z1: 12.0, Z2: 21.9 },
      160: { L: 99.0,  Z1: 8.0,  Z2: 22.0 },
      200: { L: 114.0, Z1: 15.0, Z2: 28.0 }
    },
    '30': {
      32:  { L: 47.0,  Z1: 5.0,  Z2: 10.0 },
      40:  { L: 53.0,  Z1: 6.0,  Z2: 12.0 },
      50:  { L: 60.0,  Z1: 8.0,  Z2: 15.0 },
      75:  { L: 68.0,  Z1: 11.0, Z2: 18.0 },
      90:  { L: 75.0,  Z1: 13.0, Z2: 22.0 },
      110: { L: 86.0,  Z1: 17.0, Z2: 28.0 },
      125: { L: 96.0,  Z1: 20.0, Z2: 32.0 },
      160: { L: 112.0, Z1: 24.0, Z2: 38.0 },
      200: { L: 132.0, Z1: 29.0, Z2: 45.0 }
    },
    '45': {
      32:  { L: 47.5,  Z1: 5.0,  Z2: 10.0 },
      40:  { L: 54.5,  Z1: 7.0,  Z2: 13.0 },
      50:  { L: 59.5,  Z1: 8.0,  Z2: 14.0 },
      75:  { L: 72.0,  Z1: 14.0, Z2: 22.0 },
      90:  { L: 81.0,  Z1: 21.0, Z2: 27.5 },
      110: { L: 94.0,  Z1: 25.0, Z2: 33.5 },
      125: { L: 108.0, Z1: 28.0, Z2: 40.0 },
      160: { L: 126.0, Z1: 36.0, Z2: 52.0 },
      200: { L: 152.0, Z1: 46.0, Z2: 65.0 }
    },
    '67.5': {
      32:  { L: 54.0,  Z1: 10.0, Z2: 14.0 },
      40:  { L: 62.0,  Z1: 14.0, Z2: 18.0 },
      50:  { L: 70.0,  Z1: 18.0, Z2: 23.0 },
      75:  { L: 86.0,  Z1: 25.0, Z2: 32.0 },
      90:  { L: 98.0,  Z1: 30.0, Z2: 38.0 },
      110: { L: 115.0, Z1: 40.0, Z2: 49.0 },
      125: { L: 130.0, Z1: 48.0, Z2: 58.0 },
      160: { L: 158.0, Z1: 60.0, Z2: 74.0 },
      200: { L: 190.0, Z1: 75.0, Z2: 92.0 }
    },
    '87.5': {
      32:  { L: 59.0,  Z1: 15.0, Z2: 19.0 },
      40:  { L: 68.0,  Z1: 19.0, Z2: 24.0 },
      50:  { L: 79.0,  Z1: 25.0, Z2: 30.0 },
      75:  { L: 100.0, Z1: 40.0, Z2: 44.0 },
      90:  { L: 115.0, Z1: 49.0, Z2: 54.0 },
      110: { L: 133.0, Z1: 58.0, Z2: 65.0 },
      125: { L: 152.0, Z1: 67.0, Z2: 76.0 },
      160: { L: 188.0, Z1: 85.0, Z2: 96.0 },
      200: { L: 228.0, Z1: 108.0, Z2: 122.0 }
    }
  };

  // 3. BRANCHES: USEA 45°, USEA 87.5°, USEA Swept 87.5°, USED Corner, USDA Double 67.5°/87.5°
  // Dimensions L, Z1, Z2, Z3 in mm from Catalogue pp. 21-24
  const BRANCHES = {
    'USEA_87': {
      '32/32':   { L: 94.0,  Z1: 9.0,  Z2: 42.0, Z3: 40.0 },
      '40/40':   { L: 111.0, Z1: 13.0, Z2: 64.0, Z3: 64.5 },
      '50/40':   { L: 112.5, Z1: 32.3, Z2: 31.0, Z3: 62.0 },
      '50/50':   { L: 112.5, Z1: 31.0, Z2: 30.0, Z3: 62.0 },
      '75/50':   { L: 170.0, Z1: 58.0, Z2: 55.0, Z3: 60.0 },
      '75/75':   { L: 114.5, Z1: 58.0, Z2: 55.0, Z3: 55.0 },
      '90/50':   { L: 205.0, Z1: 69.0, Z2: 76.0, Z3: 83.0 },
      '90/90':   { L: 178.0, Z1: 46.0, Z2: 52.0, Z3: 55.0 },
      '110/50':  { L: 137.5, Z1: 32.0, Z2: 65.0, Z3: 36.5 },
      '110/75':  { L: 178.0, Z1: 45.0, Z2: 72.0, Z3: 52.0 },
      '110/110': { L: 215.0, Z1: 59.0, Z2: 78.0, Z3: 72.0 },
      '125/110': { L: 220.0, Z1: 62.0, Z2: 82.0, Z3: 74.0 },
      '125/125': { L: 225.0, Z1: 78.0, Z2: 73.0, Z3: 72.0 },
      '160/110': { L: 245.0, Z1: 65.0, Z2: 98.0, Z3: 88.0 },
      '160/160': { L: 276.0, Z1: 97.0, Z2: 87.0, Z3: 144.0 },
      '200/160': { L: 315.0, Z1: 105.0, Z2: 122.0, Z3: 130.0 },
      '200/200': { L: 360.0, Z1: 125.0, Z2: 138.0, Z3: 152.0 }
    },
    'USEA_45': {
      '32/32':   { L: 108.0, Z1: 12.0, Z2: 55.0, Z3: 55.0 },
      '40/40':   { L: 125.0, Z1: 14.0, Z2: 65.0, Z3: 65.0 },
      '50/50':   { L: 145.0, Z1: 18.0, Z2: 78.0, Z3: 78.0 },
      '75/50':   { L: 165.0, Z1: 14.0, Z2: 95.0, Z3: 92.0 },
      '75/75':   { L: 195.0, Z1: 24.0, Z2: 110.0, Z3: 110.0 },
      '90/50':   { L: 185.0, Z1: 15.0, Z2: 108.0, Z3: 102.0 },
      '90/90':   { L: 225.0, Z1: 28.0, Z2: 128.0, Z3: 128.0 },
      '110/50':  { L: 185.0, Z1: 17.0, Z2: 125.0, Z3: 115.0 },
      '110/75':  { L: 220.0, Z1: 22.0, Z2: 138.0, Z3: 132.0 },
      '110/110': { L: 260.0, Z1: 38.0, Z2: 158.0, Z3: 158.0 },
      '125/110': { L: 275.0, Z1: 35.0, Z2: 168.0, Z3: 162.0 },
      '125/125': { L: 295.0, Z1: 42.0, Z2: 182.0, Z3: 182.0 },
      '160/110': { L: 298.0, Z1: 32.0, Z2: 195.0, Z3: 185.0 },
      '160/160': { L: 365.0, Z1: 52.0, Z2: 232.0, Z3: 232.0 },
      '200/160': { L: 395.0, Z1: 48.0, Z2: 265.0, Z3: 250.0 },
      '200/200': { L: 440.0, Z1: 65.0, Z2: 290.0, Z3: 290.0 }
    },
    'USEA_SWEPT_87': {
      '110/110': { L: 245.0, Z1: 52.0, Z2: 82.0, Z3: 88.0, sweepRadius: 65.0 },
      '110/50':  { L: 165.0, Z1: 30.0, Z2: 68.0, Z3: 50.0, sweepRadius: 40.0 },
      '160/110': { L: 285.0, Z1: 62.0, Z2: 105.0, Z3: 110.0, sweepRadius: 75.0 },
      '160/160': { L: 320.0, Z1: 85.0, Z2: 118.0, Z3: 140.0, sweepRadius: 90.0 }
    },
    'USED_CORNER_87': {
      '110/110/110': { L: 215.0, Z1: 59.0, Z2: 78.0, Z3: 78.0, angle: 90 }
    },
    'USDA_DOUBLE_87': {
      '110/110/110': { L: 215.0, Z1: 59.0, Z2: 78.0, Z3: 78.0, angle: 180 },
      '110/50/50':   { L: 137.5, Z1: 32.0, Z2: 65.0, Z3: 65.0, angle: 180 }
    },
    'USDA_DOUBLE_67': {
      '110/110/110': { L: 235.0, Z1: 42.0, Z2: 112.0, Z3: 112.0, angle: 180 }
    }
  };

  // 4. INSPECTION PIPE USRE
  const INSPECTION_PIPES = {
    50:  { L: 145.0, capDia: 60.0 },
    75:  { L: 175.0, capDia: 85.0 },
    110: { L: 225.0, capDia: 125.0 },
    125: { L: 240.0, capDia: 140.0 },
    160: { L: 280.0, capDia: 175.0 },
    200: { L: 335.0, capDia: 220.0 }
  };

  // 5. COUPLERS & SLEEVES: USMM, USU, USLL
  const COUPLERS = {
    'USMM': {
      32:  { L: 90.0,  Z: 6.0 },
      40:  { L: 95.0,  Z: 5.0 },
      50:  { L: 100.0, Z: 6.0 },
      75:  { L: 112.0, Z: 6.0 },
      90:  { L: 120.0, Z: 6.0 },
      110: { L: 135.0, Z: 7.0 },
      125: { L: 150.0, Z: 8.0 },
      160: { L: 176.0, Z: 8.0 },
      200: { L: 202.0, Z: 10.0 }
    },
    'USU': { // Sleeve (No inner stop ring)
      50:  { L: 100.0 },
      75:  { L: 112.0 },
      110: { L: 135.0 },
      125: { L: 150.0 },
      160: { L: 176.0 },
      200: { L: 202.0 }
    },
    'USLL': { // Long Socket
      110: { L: 220.0, socketDepth: 160.0 },
      160: { L: 270.0, socketDepth: 190.0 }
    }
  };

  // 6. REDUCER USR (Every single combination listed in requirements)
  // Exact catalogue dimensions L, t, Z1
  const REDUCERS = {
    '40/32':   { dn1: 40,  dn2: 32,  L: 48.0,  t: 42.0, Z1: 14.0 },
    '50/32':   { dn1: 50,  dn2: 32,  L: 65.0,  t: 42.0, Z1: 15.0 },
    '50/40':   { dn1: 50,  dn2: 40,  L: 64.0,  t: 42.0, Z1: 15.0 },
    '75/50':   { dn1: 75,  dn2: 50,  L: 85.0,  t: 47.0, Z1: 26.0 },
    '90/50':   { dn1: 90,  dn2: 50,  L: 97.0,  t: 47.0, Z1: 34.0 },
    '110/40':  { dn1: 110, dn2: 40,  L: 118.0, t: 45.0, Z1: 52.0 },
    '110/50':  { dn1: 110, dn2: 50,  L: 118.0, t: 47.0, Z1: 46.0 },
    '110/75':  { dn1: 110, dn2: 75,  L: 106.0, t: 52.0, Z1: 34.0 },
    '110/90':  { dn1: 110, dn2: 90,  L: 101.0, t: 55.0, Z1: 29.0 },
    '125/110': { dn1: 125, dn2: 110, L: 106.0, t: 64.0, Z1: 29.0 },
    '160/110': { dn1: 160, dn2: 110, L: 137.0, t: 64.0, Z1: 84.0 },
    '160/125': { dn1: 160, dn2: 125, L: 140.0, t: 55.0, Z1: 74.0 },
    '200/160': { dn1: 200, dn2: 160, L: 165.0, t: 84.0, Z1: 95.0 }
  };

  // 7. SIPHONS & TRAPS
  const SIPHONS = {
    'USSW':  { dn: 50, rubberInlet: 40, desc: 'Technical Bend 90° for Basin Siphon' },
    'USSWL': { dn: 50, rubberInlet: 40, desc: 'Long Technical Bend for Wall Siphon' },
    'USS':   { dn: 50, rubberInlet: 40, desc: 'Straight Siphon Connector' },
    'PTRAP': { dn: 110, waterSeal: 50.0, desc: 'UltraSilent P-Trap (50mm water seal)' },
    'STRAP': { dn: 110, waterSeal: 50.0, desc: 'UltraSilent S-Trap' }
  };

  // 8. END CAPS & LONG WC BEND
  const SPECIALS = {
    'USM':   { dns: [32, 40, 50, 75, 90, 110, 125, 160, 200], desc: 'Socket End Cap' },
    'USSBL': { dn: 110, angle: 87.5, L: 280.0, desc: 'Long WC Bend 87.5°' }
  };

  // 9. ACCESSORIES
  const ACCESSORIES = [
    { id: 'ACOUSTIC_CLAMP', name: 'Acoustic Double Clamp (Structure-borne Noise <15dB)', targetDN: [50, 75, 110, 160] },
    { id: 'PRESSURE_CLAMP', name: 'Pressure Clamp (6 BAR Certified Hydraulic Resistance)', targetDN: [50, 75, 110, 160] },
    { id: 'LOCK_SEAL',      name: 'Lock Seal (Anti-pullout Retaining Ring)', targetDN: [110, 160] },
    { id: 'END_LOCK',       name: 'End Lock (Testing Plug Lock for 6 BAR)', targetDN: [110, 160] },
    { id: 'ULTRA_SEAL',     name: 'Ultra Seal EPDM Lip Ring Gasket', targetDN: [32, 40, 50, 75, 90, 110, 125, 160, 200] },
    { id: 'LUBRICANT',      name: 'Huliot Silicone Joint Lubricant (150g / 250g)', universal: true }
  ];

  return {
    PIPE_SPECS,
    PIPES,
    BENDS,
    BRANCHES,
    INSPECTION_PIPES,
    COUPLERS,
    REDUCERS,
    SIPHONS,
    SPECIALS,
    ACCESSORIES
  };
}));
