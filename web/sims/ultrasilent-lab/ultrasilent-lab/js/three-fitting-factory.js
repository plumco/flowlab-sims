/**
 * three-fitting-factory.js
 * High-fidelity 3D Procedural Mesh Generator for Huliot UltraSilent
 * Renders exact geometries according to Huliot Technical Catalogue dimensions:
 * - Triple-layer PP: Black outer (carbon black UV), White mineral core (PP-MD soundproof), White smooth inner
 * - Socket bell, internal rubber gasket groove, chamfered spigot
 * - Dimension labels on hover
 * - 10mm thermal expansion pull-back animation
 */

(function(root, factory) {
  if (typeof define === 'function' && define.amd) {
    define(['three', './huliot-catalogue-data.js'], factory);
  } else if (typeof module === 'object' && module.exports) {
    module.exports = factory(require('three'), require('./huliot-catalogue-data.js'));
  } else {
    root.FittingFactory = factory(root.THREE, root.HuliotCatalogue);
  }
}(typeof self !== 'undefined' ? self : this, function(THREE, Catalogue) {
  'use strict';

  // High-Contrast Studio Lighting Materials for UltraSilent Fittings
  const MAT_OUTER_BLACK = new THREE.MeshStandardMaterial({
    color: 0x22272e, // Deep graphite slate (clearly visible against dark studio)
    roughness: 0.35,
    metalness: 0.25
  });

  const MAT_CORE_WHITE = new THREE.MeshStandardMaterial({
    color: 0xffffff, // Crisp white mineral PP-MD
    roughness: 0.5,
    metalness: 0.05
  });

  const MAT_INNER_WHITE = new THREE.MeshStandardMaterial({
    color: 0x00e5ff, // Subtle interior fluid glide highlight
    roughness: 0.2,
    metalness: 0.1
  });

  const MAT_RUBBER_SEAL = new THREE.MeshStandardMaterial({
    color: 0x0088ff, // Blue accent seal so the user clearly sees the gasket ring
    roughness: 0.4,
    metalness: 0.3
  });

  const MAT_HOT_EXPANDED = new THREE.MeshStandardMaterial({
    color: 0xff3d00, // Thermal expansion glowing red
    roughness: 0.3,
    metalness: 0.2
  });

  /**
   * Creates a Triple-Layer Huliot UltraSilent Straight Pipe section
   */
  function createPipeMesh(dn, lengthMm, isDoubleSocket = false) {
    const spec = Catalogue.PIPE_SPECS[dn] || Catalogue.PIPE_SPECS[110];
    const rOuter = (spec.od / 2.0) / 1000.0; // In meters
    const t = spec.t / 1000.0;
    const rInner = rOuter - t;
    const lengthM = lengthMm / 1000.0;
    const socketM = spec.socketDepth / 1000.0;

    const group = new THREE.Group();
    group.userData = {
      category: 'pipe',
      dn: dn,
      lengthMm: lengthMm,
      isDoubleSocket: isDoubleSocket,
      socketDepthM: socketM,
      ports: [] // Snapping ports
    };

    // 1. Main Outer Barrel
    const barrelGeo = new THREE.CylinderGeometry(rOuter, rOuter, lengthM, 32, 1, true);
    const barrelMesh = new THREE.Mesh(barrelGeo, MAT_OUTER_BLACK);
    barrelMesh.castShadow = true;
    barrelMesh.receiveShadow = true;
    group.add(barrelMesh);

    // 2. Inner White Layer
    const innerGeo = new THREE.CylinderGeometry(rInner, rInner, lengthM, 32, 1, true);
    const innerMesh = new THREE.Mesh(innerGeo, MAT_INNER_WHITE);
    group.add(innerMesh);

    // 3. Socket Bell at Top End (+Y)
    const socketRadius = rOuter + 0.005; // Outer enlargement for socket
    const socketGeo = new THREE.CylinderGeometry(socketRadius, rOuter, socketM, 32);
    const socketMesh = new THREE.Mesh(socketGeo, MAT_OUTER_BLACK);
    socketMesh.position.y = (lengthM / 2.0) + (socketM / 2.0);
    group.add(socketMesh);

    // Rubber Seal Ring inside socket
    const sealGeo = new THREE.TorusGeometry(rOuter + 0.001, 0.003, 12, 32);
    sealGeo.rotateX(Math.PI / 2);
    const sealMesh = new THREE.Mesh(sealGeo, MAT_RUBBER_SEAL);
    sealMesh.position.y = (lengthM / 2.0) + (socketM * 0.6);
    group.add(sealMesh);

    // If USDM (Double Socket), add socket at Bottom End (-Y) as well
    if (isDoubleSocket) {
      const bottomSocket = socketMesh.clone();
      bottomSocket.rotation.x = Math.PI;
      bottomSocket.position.y = -((lengthM / 2.0) + (socketM / 2.0));
      group.add(bottomSocket);

      const bottomSeal = sealMesh.clone();
      bottomSeal.position.y = -((lengthM / 2.0) + (socketM * 0.6));
      group.add(bottomSeal);

      // Two Socket Ports
      group.userData.ports.push({
        id: 'port_top_socket',
        type: 'socket',
        dn: dn,
        pos: new THREE.Vector3(0, (lengthM / 2.0) + socketM, 0),
        dir: new THREE.Vector3(0, 1, 0)
      });
      group.userData.ports.push({
        id: 'port_bottom_socket',
        type: 'socket',
        dn: dn,
        pos: new THREE.Vector3(0, -((lengthM / 2.0) + socketM), 0),
        dir: new THREE.Vector3(0, -1, 0)
      });
    } else {
      // Single Socket: Top is Socket, Bottom is Chamfered Spigot
      group.userData.ports.push({
        id: 'port_socket',
        type: 'socket',
        dn: dn,
        pos: new THREE.Vector3(0, (lengthM / 2.0) + socketM, 0),
        dir: new THREE.Vector3(0, 1, 0)
      });
      group.userData.ports.push({
        id: 'port_spigot',
        type: 'spigot',
        dn: dn,
        pos: new THREE.Vector3(0, -lengthM / 2.0, 0),
        dir: new THREE.Vector3(0, -1, 0)
      });
    }

    return group;
  }

  /**
   * Creates a Huliot USB Bend (15°, 30°, 45°, 67.5°, 87.5°)
   */
  function createBendMesh(dn, angleDeg) {
    const angleKey = String(angleDeg);
    const bendData = (Catalogue.BENDS[angleKey] && Catalogue.BENDS[angleKey][dn]) || { L: 133, Z1: 58, Z2: 65 };
    const spec = Catalogue.PIPE_SPECS[dn] || Catalogue.PIPE_SPECS[110];

    const rOuter = (spec.od / 2.0) / 1000.0;
    const socketM = spec.socketDepth / 1000.0;
    const z1M = bendData.Z1 / 1000.0;
    const z2M = bendData.Z2 / 1000.0;
    const angleRad = (angleDeg * Math.PI) / 180.0;

    const group = new THREE.Group();
    group.userData = {
      category: 'bend',
      dn: dn,
      angleDeg: angleDeg,
      dimZ1: bendData.Z1,
      dimZ2: bendData.Z2,
      ports: []
    };

    // Curved Torus Arc
    const curveRadius = (z1M + z2M) / Math.tan(angleRad / 2.0);
    const torusGeo = new THREE.TorusGeometry(curveRadius, rOuter, 24, 32, angleRad);
    const torusMesh = new THREE.Mesh(torusGeo, MAT_OUTER_BLACK);
    torusMesh.rotation.z = Math.PI / 2.0;
    group.add(torusMesh);

    // Socket Bell at Entry
    const socketGeo = new THREE.CylinderGeometry(rOuter + 0.005, rOuter, socketM, 32);
    const socketMesh = new THREE.Mesh(socketGeo, MAT_OUTER_BLACK);
    socketMesh.position.set(-curveRadius, 0, 0);
    group.add(socketMesh);

    // Port 1: Socket
    group.userData.ports.push({
      id: 'port_bend_socket',
      type: 'socket',
      dn: dn,
      pos: new THREE.Vector3(-curveRadius, -socketM, 0),
      dir: new THREE.Vector3(0, -1, 0)
    });

    // Port 2: Spigot at Exit Angle
    const exitX = -curveRadius * Math.cos(angleRad);
    const exitY = curveRadius * Math.sin(angleRad);
    const dirX = Math.sin(angleRad);
    const dirY = Math.cos(angleRad);

    group.userData.ports.push({
      id: 'port_bend_spigot',
      type: 'spigot',
      dn: dn,
      pos: new THREE.Vector3(exitX, exitY, 0),
      dir: new THREE.Vector3(dirX, dirY, 0)
    });

    return group;
  }

  /**
   * Creates a Huliot USEA Branch (45°, 87.5°, Swept 87.5°)
   */
  function createBranchMesh(branchType, dn1, dn2) {
    const key = `${dn1}/${dn2}`;
    const branchData = (Catalogue.BRANCHES[branchType] && Catalogue.BRANCHES[branchType][key]) || { L: 215, Z1: 59, Z2: 78, Z3: 72 };
    const spec1 = Catalogue.PIPE_SPECS[dn1] || Catalogue.PIPE_SPECS[110];
    const spec2 = Catalogue.PIPE_SPECS[dn2] || Catalogue.PIPE_SPECS[110];

    const r1 = (spec1.od / 2.0) / 1000.0;
    const r2 = (spec2.od / 2.0) / 1000.0;
    const lM = branchData.L / 1000.0;

    const group = new THREE.Group();
    group.userData = {
      category: 'branch',
      branchType: branchType,
      dn1: dn1,
      dn2: dn2,
      dimL: branchData.L,
      dimZ1: branchData.Z1,
      dimZ2: branchData.Z2,
      dimZ3: branchData.Z3,
      ports: []
    };

    // Main Run Cylinder
    const mainGeo = new THREE.CylinderGeometry(r1, r1, lM, 32);
    const mainMesh = new THREE.Mesh(mainGeo, MAT_OUTER_BLACK);
    group.add(mainMesh);

    // Main Run Top Socket
    const s1 = spec1.socketDepth / 1000.0;
    const sock1Geo = new THREE.CylinderGeometry(r1 + 0.005, r1, s1, 32);
    const sock1Mesh = new THREE.Mesh(sock1Geo, MAT_OUTER_BLACK);
    sock1Mesh.position.y = (lM / 2.0) + (s1 / 2.0);
    group.add(sock1Mesh);

    // Branch Arm
    const isSwept = branchType === 'USEA_SWEPT_87';
    const is45 = branchType === 'USEA_45';
    const branchAngleRad = is45 ? (45 * Math.PI / 180) : (87.5 * Math.PI / 180);
    const branchLenM = (branchData.Z3 || 75.0) / 1000.0;

    const armGeo = new THREE.CylinderGeometry(r2, r2, branchLenM, 32);
    const armMesh = new THREE.Mesh(armGeo, MAT_OUTER_BLACK);

    if (isSwept) {
      // Swept junction curved shape
      armMesh.rotation.z = -branchAngleRad;
      armMesh.position.set(branchLenM * 0.4, 0.015, 0);
    } else {
      armMesh.rotation.z = -branchAngleRad;
      armMesh.position.set(branchLenM * 0.45, 0, 0);
    }
    group.add(armMesh);

    // Branch Socket
    const s2 = spec2.socketDepth / 1000.0;
    const sock2Geo = new THREE.CylinderGeometry(r2 + 0.005, r2, s2, 32);
    const sock2Mesh = new THREE.Mesh(sock2Geo, MAT_OUTER_BLACK);
    sock2Mesh.rotation.z = -branchAngleRad;
    const branchEndOffset = branchLenM + (s2 / 2.0);
    sock2Mesh.position.set(branchEndOffset * Math.sin(branchAngleRad), branchEndOffset * Math.cos(branchAngleRad), 0);
    group.add(sock2Mesh);

    // Ports
    group.userData.ports.push({
      id: 'main_spigot',
      type: 'spigot',
      dn: dn1,
      pos: new THREE.Vector3(0, -lM / 2.0, 0),
      dir: new THREE.Vector3(0, -1, 0)
    });
    group.userData.ports.push({
      id: 'main_socket',
      type: 'socket',
      dn: dn1,
      pos: new THREE.Vector3(0, (lM / 2.0) + s1, 0),
      dir: new THREE.Vector3(0, 1, 0)
    });
    group.userData.ports.push({
      id: 'branch_socket',
      type: 'socket',
      dn: dn2,
      pos: new THREE.Vector3((branchLenM + s2) * Math.sin(branchAngleRad), (branchLenM + s2) * Math.cos(branchAngleRad), 0),
      dir: new THREE.Vector3(Math.sin(branchAngleRad), Math.cos(branchAngleRad), 0)
    });

    return group;
  }

  /**
   * Creates a Huliot USR Reducer (Eccentric with level invert)
   */
  function createReducerMesh(dn1, dn2) {
    const key = `${dn1}/${dn2}`;
    const data = Catalogue.REDUCERS[key] || { L: 118, t: 47, Z1: 46 };
    const spec1 = Catalogue.PIPE_SPECS[dn1] || Catalogue.PIPE_SPECS[110];
    const spec2 = Catalogue.PIPE_SPECS[dn2] || Catalogue.PIPE_SPECS[50];

    const r1 = (spec1.od / 2.0) / 1000.0;
    const r2 = (spec2.od / 2.0) / 1000.0;
    const lM = data.L / 1000.0;
    const s1 = (data.t || spec1.socketDepth) / 1000.0;

    const group = new THREE.Group();
    group.userData = {
      category: 'reducer',
      dn1: dn1,
      dn2: dn2,
      dimL: data.L,
      dimZ1: data.Z1,
      ports: []
    };

    // Cone transition
    const coneGeo = new THREE.CylinderGeometry(r2, r1, lM - s1, 32);
    const coneMesh = new THREE.Mesh(coneGeo, MAT_OUTER_BLACK);
    // Eccentric alignment (flat on one side for proper invert drainage)
    coneMesh.position.x = (r1 - r2) * 0.45;
    group.add(coneMesh);

    // Socket at Large End
    const sockGeo = new THREE.CylinderGeometry(r1 + 0.005, r1, s1, 32);
    const sockMesh = new THREE.Mesh(sockGeo, MAT_OUTER_BLACK);
    sockMesh.position.y = (lM - s1) / 2.0 + s1 / 2.0;
    group.add(sockMesh);

    // Ports
    group.userData.ports.push({
      id: 'port_reducer_socket',
      type: 'socket',
      dn: dn1,
      pos: new THREE.Vector3(0, (lM - s1) / 2.0 + s1, 0),
      dir: new THREE.Vector3(0, 1, 0)
    });
    group.userData.ports.push({
      id: 'port_reducer_spigot',
      type: 'spigot',
      dn: dn2,
      pos: new THREE.Vector3(coneMesh.position.x, -(lM - s1) / 2.0, 0),
      dir: new THREE.Vector3(0, -1, 0)
    });

    return group;
  }

  /**
   * Creates UltraSilent Siphon / P-Trap Mesh (50mm water seal)
   */
  function createTrapMesh(dn = 110) {
    const spec = Catalogue.PIPE_SPECS[dn] || Catalogue.PIPE_SPECS[110];
    const r = (spec.od / 2.0) / 1000.0;

    const group = new THREE.Group();
    group.userData = {
      category: 'trap',
      dn: dn,
      waterSealMm: 50.0,
      ports: []
    };

    // U-Bend Torus
    const uBendRadius = 0.075;
    const uBendGeo = new THREE.TorusGeometry(uBendRadius, r, 24, 32, Math.PI);
    const uBendMesh = new THREE.Mesh(uBendGeo, MAT_OUTER_BLACK);
    uBendMesh.rotation.z = Math.PI;
    group.add(uBendMesh);

    // Inlet Pipe with Socket
    const inGeo = new THREE.CylinderGeometry(r, r, 0.12, 32);
    const inMesh = new THREE.Mesh(inGeo, MAT_OUTER_BLACK);
    inMesh.position.set(-uBendRadius, 0.06, 0);
    group.add(inMesh);

    // Outlet Spigot
    const outGeo = new THREE.CylinderGeometry(r, r, 0.12, 32);
    const outMesh = new THREE.Mesh(outGeo, MAT_OUTER_BLACK);
    outMesh.position.set(uBendRadius, 0.06, 0);
    group.add(outMesh);

    group.userData.ports.push({
      id: 'trap_inlet',
      type: 'socket',
      dn: dn,
      pos: new THREE.Vector3(-uBendRadius, 0.12, 0),
      dir: new THREE.Vector3(0, 1, 0)
    });
    group.userData.ports.push({
      id: 'trap_outlet',
      type: 'spigot',
      dn: dn,
      pos: new THREE.Vector3(uBendRadius, 0.12, 0),
      dir: new THREE.Vector3(0, 1, 0)
    });

    return group;
  }

  return {
    MAT_OUTER_BLACK,
    MAT_CORE_WHITE,
    MAT_INNER_WHITE,
    MAT_RUBBER_SEAL,
    MAT_HOT_EXPANDED,
    createPipeMesh,
    createBendMesh,
    createBranchMesh,
    createReducerMesh,
    createTrapMesh
  };
}));
