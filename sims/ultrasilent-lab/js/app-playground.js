/**
 * app-playground.js
 * Master 3D Workbench Controller for Huliot UltraSilent Interactive Test Lab
 * Implements RoverKit (roverkit.vercel.app) style 3D interactive assembly:
 * - 3D Industrial Workbench Station with Table, Metric Grid, Vise, Support Column, Tools
 * - Step-by-Step Guided Assembly Carousel & Real-Time Checklist
 * - Holographic Ghost Target Indicators & Snap Rings
 * - Push-Fit Glide with 10mm Thermal Expansion Pull-Back Animation & Audio Click
 * - Exploded View Mode ('E' hotkey & button) showing internal blue lip seals
 * - Free 3D Workbench Sandbox with 360° Orbit, Drag Gizmo, Axis Toggles
 * - Test Arena with Dynamic Water Flow, Fraunhofer Acoustic dB Meter, 6 BAR Hydro-Test
 */

(function() {
  'use strict';

  // Core Three.js Variables
  let scene, camera, renderer, controls, transformControls, raycaster, mouse;
  let workbenchGroup = null;
  let ghostMesh = null;
  let activeDN = 110;
  let currentMode = 'guided_assembly'; // 'guided_assembly', 'free_build', 'test_arena'
  let currentStepIndex = 0;
  let isExploded = false;
  let originalPositions = new Map();

  // Active Placed Fittings on Workbench
  let placedFittings = [];
  let selectedFitting = null;

  // Physics & Simulation State
  let waterFlowRate = 1.0; // L/s
  let isWaterRunning = false;
  let hotWaterMode = false;
  let systemPressureBar = 0.0;
  let isTestingPressure = false;
  let waterParticles = null;

  // Animation Tween Queue
  let activeTweens = [];

  // DOM Elements
  let container3D, shelfContainer, dnContainer;
  let carouselTrack, stepSuperTitle, stepMainTitle, stepTagline, stepTechBox;
  let bomChipsRow, checklistItems, btnPrimaryAssembly, pillLabel, soundValEl, pressureValEl, toastEl;

  // 6 Defined Guided Assembly Steps (RoverKit Architecture)
  const GUIDED_STEPS = [
    {
      stepNum: '01',
      phase: 'BUILD',
      name: 'Base Stack Pipe',
      tagline: 'USEM 110 × 500mm Single Socket Pipe',
      techNote: 'Mount the vertical soil stack pipe into the workbench vise fixture. Verify the socket bell faces upward with the blue patented EPDM lip gasket seated.',
      bom: [
        { qty: '1×', name: 'USEM 110x500mm Pipe' },
        { qty: '1×', name: 'Blue Rubber Seal' },
        { qty: '1×', name: 'UltraLub 100g' }
      ],
      checklist: [
        'Secure spigot into workbench vise',
        'Inspect 15° factory spigot chamfer',
        'Verify blue rubber lip seal is seated in bell'
      ],
      fittingType: 'pipe',
      params: { dn: 110, lengthMm: 500, isDoubleSocket: false },
      targetPos: new THREE.Vector3(0, 0.02, -0.2),
      targetRot: new THREE.Euler(0, 0, 0),
      explodedOffset: new THREE.Vector3(0, -0.15, 0)
    },
    {
      stepNum: '02',
      phase: 'BUILD',
      name: 'Swifty Swept Wye',
      tagline: 'USEA Swept 87.5° (DN 110/75) Curved Anti-Choke',
      techNote: 'Insert the Swifty curved wye branch into the stack socket. The patented R65 swept radius smoothly directs waste inflow downwards, preventing hydraulic jump and protecting trap seals from siphonage.',
      bom: [
        { qty: '1×', name: 'USEA Swept 87.5° 110/75' },
        { qty: '2×', name: 'Blue Lip Seals' }
      ],
      checklist: [
        'Apply UltraLub to chamfered spigot',
        'Push fully into 110mm stack socket',
        'Pull back 10 mm for thermal expansion gap'
      ],
      fittingType: 'branch',
      params: { branchType: 'USEA_SWEPT_87', dn1: 110, dn2: 75 },
      targetPos: new THREE.Vector3(0, 0.51, -0.2),
      targetRot: new THREE.Euler(0, 0, 0),
      explodedOffset: new THREE.Vector3(0, 0.2, 0)
    },
    {
      stepNum: '03',
      phase: 'BUILD',
      name: 'Eccentric Reducer',
      tagline: 'USR 110/50 Level-Invert Flat Back (Page 25)',
      techNote: 'Install the level-invert eccentric reducer onto the branch socket. The flat back keeps the invert completely straight and smooth, preventing waste solids stagnation or pooling.',
      bom: [
        { qty: '1×', name: 'USR Reducer 110/50' },
        { qty: '1×', name: 'Blue Lip Seal' }
      ],
      checklist: [
        'Orient flat back downwards for level invert',
        'Push into socket with 10mm pull-back',
        'Verify zero internal obstruction'
      ],
      fittingType: 'reducer',
      params: { dn1: 50, dn2: 110 },
      targetPos: new THREE.Vector3(0.18, 0.62, -0.2),
      targetRot: new THREE.Euler(0, 0, -Math.PI / 2),
      explodedOffset: new THREE.Vector3(0.25, 0, 0)
    },
    {
      stepNum: '04',
      phase: 'BUILD',
      name: 'UltraSilent P-Trap',
      tagline: 'DN 50 (50mm Deep Water Seal EN 12056)',
      techNote: 'Connect the UltraSilent P-Trap. The smooth 50mm water barrier locks sewer gases and airborne bacteria out, while thick mineral PP walls prevent acoustic transmission.',
      bom: [
        { qty: '1×', name: 'UltraSilent P-Trap DN 50' }
      ],
      checklist: [
        'Align horizontal waste line with 1.5% fall',
        'Verify 50mm anti-evaporation seal depth'
      ],
      fittingType: 'trap',
      params: { dn: 50 },
      targetPos: new THREE.Vector3(0.38, 0.52, -0.2),
      targetRot: new THREE.Euler(0, 0, 0),
      explodedOffset: new THREE.Vector3(0.25, -0.1, 0)
    },
    {
      stepNum: '05',
      phase: 'BUILD',
      name: 'Acoustic Clamp',
      tagline: 'DN 110 Heavy Steel Clamp with EPDM Rubber',
      techNote: 'Secure the soil stack with the heavy-duty acoustic clamp. The EPDM rubber insert isolates vibration, reducing structure-borne noise transmission to the building fabric below 15 dB(A).',
      bom: [
        { qty: '1×', name: 'Acoustic Clamp DN 110' },
        { qty: '2×', name: 'M8 Rubber Isolation Bushings' }
      ],
      checklist: [
        'Place rubber sleeve around pipe',
        'Tighten twin hex bolts to 5 N·m torque',
        'Verify Fraunhofer noise rating'
      ],
      fittingType: 'clamp',
      params: { dn: 110 },
      targetPos: new THREE.Vector3(0, 0.35, -0.2),
      targetRot: new THREE.Euler(0, 0, 0),
      explodedOffset: new THREE.Vector3(-0.25, 0, 0)
    },
    {
      stepNum: '06',
      phase: 'SIMULATE',
      name: 'Flow & Hydro-Test',
      tagline: 'Live Flow Dynamics • Acoustic Meter • 6 BAR Hydro-Test',
      techNote: 'Assembly complete! Switch to Test Arena to run live wastewater simulation, measure real-time Fraunhofer acoustic decibels, and verify 6 BAR EN 1451 hydrostatic pressure integrity.',
      bom: [
        { qty: '1×', name: 'Fully Certified Stack' }
      ],
      checklist: [
        'Run 1.0 L/s tap water flow',
        'Verify Fraunhofer noise < 15 dB(A)',
        'Pump to 6.0 BAR pressure for 30 seconds'
      ],
      fittingType: null,
      params: {},
      targetPos: new THREE.Vector3(0, 0.45, -0.2),
      targetRot: new THREE.Euler(0, 0, 0)
    }
  ];

  function init() {
    container3D = document.getElementById('viewport3D');
    shelfContainer = document.getElementById('shelfItems');
    dnContainer = document.getElementById('dnSelector');
    carouselTrack = document.getElementById('carouselTrack');
    stepSuperTitle = document.getElementById('stepSuperTitle');
    stepMainTitle = document.getElementById('stepMainTitle');
    stepTagline = document.getElementById('stepTagline');
    stepTechBox = document.getElementById('stepTechBox');
    bomChipsRow = document.getElementById('bomChipsRow');
    checklistItems = document.getElementById('checklistItems');
    btnPrimaryAssembly = document.getElementById('btnPrimaryAssembly');
    pillLabel = document.getElementById('pillLabel');
    soundValEl = document.getElementById('soundMeterVal');
    pressureValEl = document.getElementById('pressureVal');
    toastEl = document.getElementById('toastAlert');

    initThree();
    setupDNSelector();
    populateShelf();
    setupCarousel();
    renderStepDetails(currentStepIndex);
    bindUIEvents();

    window.addEventListener('resize', onWindowResize);
    window.addEventListener('keydown', onKeyDown);
    animate();

    showToast('Huliot UltraSilent 3D Workbench ready! Step 1: Base Stack.');
  }

  function initThree() {
    scene = new THREE.Scene();
    scene.background = new THREE.Color(0x0c111c); // Deep studio navy

    // Realistic Three-Point Studio Lighting
    const ambientLight = new THREE.AmbientLight(0xffffff, 1.1);
    scene.add(ambientLight);

    const keyLight = new THREE.DirectionalLight(0xffffff, 1.4);
    keyLight.position.set(5, 14, 8);
    keyLight.castShadow = true;
    keyLight.shadow.mapSize.width = 2048;
    keyLight.shadow.mapSize.height = 2048;
    scene.add(keyLight);

    const rimLight = new THREE.DirectionalLight(0x00d2ff, 0.65);
    rimLight.position.set(-8, 6, -6);
    scene.add(rimLight);

    const fillLight = new THREE.DirectionalLight(0xffe0b2, 0.4);
    fillLight.position.set(0, 8, -6);
    scene.add(fillLight);

    // Subtle studio floor plane at Y = -0.85
    const floorGeo = new THREE.PlaneGeometry(16, 16);
    const floorMat = new THREE.MeshStandardMaterial({
      color: 0x090d15,
      roughness: 0.8,
      metalness: 0.2
    });
    const floor = new THREE.Mesh(floorGeo, floorMat);
    floor.rotation.x = -Math.PI / 2;
    floor.position.y = -0.855;
    floor.receiveShadow = true;
    scene.add(floor);

    // Create 3D Industrial Assembly Workbench
    if (typeof FittingFactory !== 'undefined' && FittingFactory.createAssemblyWorkbench) {
      workbenchGroup = FittingFactory.createAssemblyWorkbench();
      scene.add(workbenchGroup);
    }

    // Camera setup framing workbench nicely
    camera = new THREE.PerspectiveCamera(40, window.innerWidth / window.innerHeight, 0.05, 100);
    camera.position.set(0, 0.95, 1.85);

    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: false });
    renderer.setSize(window.innerWidth, window.innerHeight);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.shadowMap.enabled = true;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    container3D.appendChild(renderer.domElement);

    // OrbitControls (Smooth 360° rotation)
    if (typeof THREE.OrbitControls !== 'undefined') {
      controls = new THREE.OrbitControls(camera, renderer.domElement);
      controls.enableDamping = true;
      controls.dampingFactor = 0.08;
      controls.target.set(0, 0.45, -0.15);
      controls.minDistance = 0.3;
      controls.maxDistance = 6.0;
      controls.maxPolarAngle = Math.PI / 2 + 0.1;
      controls.update();
    }

    // TransformControls for direct fitting manipulation
    if (typeof THREE.TransformControls !== 'undefined') {
      transformControls = new THREE.TransformControls(camera, renderer.domElement);
      transformControls.size = 0.8;
      transformControls.addEventListener('dragging-changed', function(e) {
        if (controls) controls.enabled = !e.value;
      });
      transformControls.addEventListener('objectChange', function() {
        checkProximityAndGhostSnap();
      });
      scene.add(transformControls);
    }

    raycaster = new THREE.Raycaster();
    mouse = new THREE.Vector2();

    setupRaycasterSelection();
    setupWaterParticles();
  }

  function setupWaterParticles() {
    const pCount = 300;
    const pGeo = new THREE.BufferGeometry();
    const positions = new Float32Array(pCount * 3);
    const colors = new Float32Array(pCount * 3);

    for (let i = 0; i < pCount; i++) {
      positions[i * 3 + 0] = (Math.random() - 0.5) * 0.06;
      positions[i * 3 + 1] = Math.random() * 0.8 + 0.1;
      positions[i * 3 + 2] = -0.2 + (Math.random() - 0.5) * 0.06;

      colors[i * 3 + 0] = 0.0;
      colors[i * 3 + 1] = 0.7 + Math.random() * 0.3;
      colors[i * 3 + 2] = 1.0;
    }

    pGeo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
    pGeo.setAttribute('color', new THREE.BufferAttribute(colors, 3));

    const pMat = new THREE.PointsMaterial({
      size: 0.015,
      vertexColors: true,
      transparent: true,
      opacity: 0.0,
      blending: THREE.AdditiveBlending
    });

    waterParticles = new THREE.Points(pGeo, pMat);
    scene.add(waterParticles);
  }

  function updateWaterParticles() {
    if (!waterParticles) return;
    if (!isWaterRunning) {
      waterParticles.material.opacity = 0.0;
      return;
    }

    waterParticles.material.opacity = 0.85;
    const pos = waterParticles.geometry.attributes.position.array;
    const count = pos.length / 3;

    for (let i = 0; i < count; i++) {
      pos[i * 3 + 1] -= 0.015 * waterFlowRate; // Flow downwards through vertical stack
      if (pos[i * 3 + 1] < 0.05) {
        pos[i * 3 + 1] = 0.85; // Loop back to top
      }
    }
    waterParticles.geometry.attributes.position.needsUpdate = true;
  }

  function setupRaycasterSelection() {
    renderer.domElement.addEventListener('pointerdown', (e) => {
      const rect = renderer.domElement.getBoundingClientRect();
      mouse.x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
      mouse.y = -((e.clientY - rect.top) / rect.height) * 2 + 1;

      raycaster.setFromCamera(mouse, camera);
      const intersects = raycaster.intersectObjects(placedFittings, true);

      if (intersects.length > 0) {
        let obj = intersects[0].object;
        while (obj.parent && obj.parent !== scene && !obj.userData.category) {
          obj = obj.parent;
        }
        selectFitting(obj);
      }
    });
  }

  function selectFitting(mesh) {
    if (!mesh) return;
    selectedFitting = mesh;
    if (transformControls) {
      transformControls.attach(mesh);
    }
    showToast(`Selected: ${mesh.userData.category.toUpperCase()} (DN ${mesh.userData.dn || mesh.userData.dn1}). Drag to position or 360° rotate!`);
  }

  function setupCarousel() {
    carouselTrack.innerHTML = '';
    GUIDED_STEPS.forEach((step, idx) => {
      const card = document.createElement('div');
      card.className = `step-card ${idx === currentStepIndex ? 'active' : ''}`;
      card.dataset.index = idx;
      card.innerHTML = `
        <div class="step-card-num">${step.stepNum} ${step.phase}</div>
        <div class="step-card-title">${step.name}</div>
        <div class="step-card-status">${idx < currentStepIndex ? '✓ INSTALLED' : (idx === currentStepIndex ? 'CURRENT' : 'PENDING')}</div>
      `;
      card.addEventListener('click', () => {
        goToStep(idx);
      });
      carouselTrack.appendChild(card);
    });
  }

  function goToStep(idx) {
    if (idx < 0 || idx >= GUIDED_STEPS.length) return;
    currentStepIndex = idx;
    document.querySelectorAll('.step-card').forEach((c, i) => {
      c.classList.toggle('active', i === currentStepIndex);
      if (i < currentStepIndex) c.classList.add('completed');
    });

    renderStepDetails(currentStepIndex);
    updateGhostGuide(currentStepIndex);

    // If step 6 is selected, automatically activate Test Arena
    if (idx === 5) {
      setMode('test_arena');
    }
  }

  function renderStepDetails(idx) {
    const step = GUIDED_STEPS[idx];
    pillLabel.textContent = `WORKBENCH — Step ${idx + 1} · ${step.name}`;
    stepSuperTitle.textContent = `${step.stepNum} ${step.phase} · STEP ${idx + 1} OF ${GUIDED_STEPS.length}`;
    stepMainTitle.textContent = step.name.toUpperCase();
    stepTagline.textContent = step.tagline;
    stepTechBox.textContent = step.techNote;

    // Render BOM Chips
    bomChipsRow.innerHTML = '';
    step.bom.forEach(item => {
      const chip = document.createElement('div');
      chip.className = 'bom-chip';
      chip.innerHTML = `<span class="bom-qty">${item.qty}</span> <span>${item.name}</span>`;
      bomChipsRow.appendChild(chip);
    });

    // Render Checklist
    checklistItems.innerHTML = '';
    step.checklist.forEach((task, tIdx) => {
      const item = document.createElement('div');
      item.className = 'check-item';
      item.innerHTML = `<span>☐</span> <span>${task}</span>`;
      item.addEventListener('click', () => {
        item.classList.toggle('done');
        item.querySelector('span').textContent = item.classList.contains('done') ? '☑' : '☐';
      });
      checklistItems.appendChild(item);
    });

    // Button label
    btnPrimaryAssembly.textContent = idx === 5 ? '🧪 Run All Tests (Water & 6 BAR)' : `⚡ Install ${step.name} (10mm Push-Fit)`;
  }

  function updateGhostGuide(idx) {
    if (ghostMesh) {
      scene.remove(ghostMesh);
      ghostMesh = null;
    }

    const step = GUIDED_STEPS[idx];
    if (!step || !step.fittingType) return;

    // Create translucent holographic cyan ghost fitting at target position
    let realMesh = null;
    if (step.fittingType === 'pipe') {
      realMesh = FittingFactory.createPipeMesh(step.params.dn, step.params.lengthMm, step.params.isDoubleSocket);
    } else if (step.fittingType === 'branch') {
      realMesh = FittingFactory.createBranchMesh(step.params.branchType, step.params.dn1, step.params.dn2);
    } else if (step.fittingType === 'reducer') {
      realMesh = FittingFactory.createReducerMesh(step.params.dn1, step.params.dn2);
    } else if (step.fittingType === 'trap') {
      realMesh = FittingFactory.createTrapMesh(step.params.dn);
    } else if (step.fittingType === 'clamp') {
      realMesh = FittingFactory.createClampMesh(step.params.dn);
    }

    if (realMesh) {
      ghostMesh = realMesh.clone();
      const ghostMat = new THREE.MeshBasicMaterial({
        color: 0x00d2ff,
        wireframe: true,
        transparent: true,
        opacity: 0.35
      });

      ghostMesh.traverse(child => {
        if (child.isMesh) child.material = ghostMat;
      });

      ghostMesh.position.copy(step.targetPos);
      ghostMesh.rotation.copy(step.targetRot);
      scene.add(ghostMesh);
    }
  }

  function installGuidedStep(idx) {
    const step = GUIDED_STEPS[idx];
    if (!step) return;

    if (idx === 5) {
      // Step 6: Test Arena
      runFullValidationSequence();
      return;
    }

    // Check if this step is already installed
    const alreadyInstalled = placedFittings.some(f => f.userData.stepIndex === idx);
    if (alreadyInstalled) {
      showToast(`${step.name} is already installed on the workbench!`);
      return;
    }

    // Spawn fitting slightly offset above target
    let mesh;
    if (step.fittingType === 'pipe') {
      mesh = FittingFactory.createPipeMesh(step.params.dn, step.params.lengthMm, step.params.isDoubleSocket);
    } else if (step.fittingType === 'branch') {
      mesh = FittingFactory.createBranchMesh(step.params.branchType, step.params.dn1, step.params.dn2);
    } else if (step.fittingType === 'reducer') {
      mesh = FittingFactory.createReducerMesh(step.params.dn1, step.params.dn2);
    } else if (step.fittingType === 'trap') {
      mesh = FittingFactory.createTrapMesh(step.params.dn);
    } else if (step.fittingType === 'clamp') {
      mesh = FittingFactory.createClampMesh(step.params.dn);
    }

    if (!mesh) return;

    mesh.userData.stepIndex = idx;
    mesh.position.copy(step.targetPos).add(new THREE.Vector3(0, 0.25, 0.15)); // Floating above
    mesh.rotation.copy(step.targetRot);

    scene.add(mesh);
    placedFittings.push(mesh);
    originalPositions.set(mesh, { pos: step.targetPos.clone(), rot: step.targetRot.clone() });

    // Smooth Glide Tween: moves into socket + pulls back 10mm!
    animatePushFitGlide(mesh, step.targetPos, () => {
      // Mark checklist as done
      document.querySelectorAll('#checklistItems .check-item').forEach(item => {
        item.classList.add('done');
        item.querySelector('span').textContent = '☑';
      });

      // Advance to next step
      if (currentStepIndex < GUIDED_STEPS.length - 1) {
        setTimeout(() => {
          goToStep(currentStepIndex + 1);
        }, 800);
      }
    });
  }

  function animatePushFitGlide(mesh, targetPos, onComplete) {
    const startPos = mesh.position.clone();
    const bottomPos = targetPos.clone(); // Fully bottomed into socket
    const pullBackPos = targetPos.clone().add(new THREE.Vector3(0, 0.01, 0)); // 10mm expansion pull-back
    const startTime = performance.now();
    const duration = 650; // ms

    function updateGlide(currentTime) {
      const elapsed = currentTime - startTime;
      const progress = Math.min(elapsed / duration, 1.0);

      // Ease out cubic
      const ease = 1 - Math.pow(1 - progress, 3);

      if (progress < 0.8) {
        // Sliding down into bottom of socket
        const p1 = progress / 0.8;
        mesh.position.lerpVectors(startPos, bottomPos, p1);
      } else {
        // Authentic 10mm expansion pull-back!
        const p2 = (progress - 0.8) / 0.2;
        mesh.position.lerpVectors(bottomPos, pullBackPos, p2);
      }

      if (progress < 1.0) {
        requestAnimationFrame(updateGlide);
      } else {
        mesh.position.copy(pullBackPos);
        PlumbingAudio.playSnapSound();
        showToast(`⚡ Push-Fit Complete! 10mm Thermal Expansion Gap verified.`);
        PlumbingAudio.speak('Wah! Perfect joint!');
        if (onComplete) onComplete();
      }
    }

    requestAnimationFrame(updateGlide);
  }

  function toggleExplodedView() {
    isExploded = !isExploded;
    const btn = document.getElementById('btnExplodedView');
    btn.classList.toggle('active', isExploded);

    showToast(isExploded ? 'Exploded View: Inspecting blue lip seals & sockets!' : 'Assembled View: Fittings seated.');
    PlumbingAudio.playSnapSound();

    placedFittings.forEach((mesh) => {
      const idx = mesh.userData.stepIndex;
      const step = GUIDED_STEPS[idx];
      const orig = originalPositions.get(mesh);
      if (!orig) return;

      const offset = (step && step.explodedOffset) ? step.explodedOffset : new THREE.Vector3(0, 0.15, 0);
      const target = isExploded ? orig.pos.clone().add(offset) : orig.pos.clone();

      // Animate separation
      const start = mesh.position.clone();
      const startTime = performance.now();
      function updateExp(now) {
        const p = Math.min((now - startTime) / 450, 1.0);
        mesh.position.lerpVectors(start, target, p);
        if (p < 1.0) requestAnimationFrame(updateExp);
      }
      requestAnimationFrame(updateExp);
    });
  }

  function setMode(mode) {
    currentMode = mode;
    document.querySelectorAll('.mode-tab').forEach(tab => {
      tab.classList.toggle('active', tab.dataset.mode === mode);
    });

    const partsShelf = document.getElementById('partsShelf');
    const carouselBar = document.getElementById('stepCarouselBar');

    if (mode === 'guided_assembly') {
      partsShelf.style.display = 'flex';
      carouselBar.style.display = 'flex';
      goToStep(currentStepIndex);
      showToast('Guided Assembly Mode: Follow the step carousel to build the stack.');
    } else if (mode === 'free_build') {
      partsShelf.style.display = 'flex';
      carouselBar.style.display = 'none';
      if (ghostMesh) scene.remove(ghostMesh);
      showToast('Free Workbench Mode: Drag & drop any fitting from the catalogue.');
    } else if (mode === 'test_arena') {
      carouselBar.style.display = 'flex';
      partsShelf.style.display = 'none';
      if (ghostMesh) scene.remove(ghostMesh);
      runFullValidationSequence();
    }
  }

  function runFullValidationSequence() {
    isWaterRunning = true;
    document.getElementById('toggleWaterBtn').textContent = '🛑 Stop Water Flow';
    document.getElementById('toggleWaterBtn').className = 'action-btn danger';
    PlumbingAudio.playSplashSound();
    updateSoundMeter();

    // Camera smoothly swings to dynamic testing angle
    if (controls) {
      controls.target.set(0, 0.45, -0.2);
      camera.position.set(0.8, 0.7, 1.2);
      controls.update();
    }

    showToast('Test Arena Active: Water flow running at 1.0 L/s! Testing acoustics...');
    runPressureTest();
  }

  function runPressureTest() {
    isTestingPressure = true;
    PlumbingAudio.playPumpSound();
    showToast('Pressure pump active! Testing at 6 BAR for 30s...');

    let p = 0;
    const interval = setInterval(() => {
      p += 0.5;
      pressureValEl.textContent = `${p.toFixed(1)} BAR`;

      if (p >= 6.0) {
        clearInterval(interval);
        pressureValEl.textContent = '6.0 BAR (PASS)';
        pressureValEl.style.color = '#00e676';
        showToast('CERTIFIED PASS! Holds 6 BAR without leak. EN 1451 Compliant.');
        PlumbingAudio.speak('Badhaai ho! Pressure test pass ho gaya.');
      }
    }, 200);
  }

  function updateSoundMeter() {
    if (!isWaterRunning) {
      soundValEl.textContent = '0.0 dB(A)';
      soundValEl.style.color = '#8b9bb4';
      return;
    }

    let db = 10.0;
    if (waterFlowRate === 1.0) db = 12.2;
    else if (waterFlowRate === 2.0) db = 14.1; // Certified <15dB
    else if (waterFlowRate === 4.0) db = 18.8;

    soundValEl.textContent = `${db.toFixed(1)} dB(A)`;
    soundValEl.style.color = db < 15.0 ? '#00e676' : '#ffab00';
  }

  function checkProximityAndGhostSnap() {
    if (!selectedFitting || placedFittings.length <= 1) return;

    const mySpigot = selectedFitting.userData.ports.find(p => p.type === 'spigot') || selectedFitting.userData.ports[0];
    if (!mySpigot) return;

    placedFittings.forEach(other => {
      if (other === selectedFitting) return;
      other.userData.ports.forEach(port => {
        if (port.type === 'socket') {
          const worldSocketPos = other.position.clone().add(port.pos);
          const worldSpigotPos = selectedFitting.position.clone().add(mySpigot.pos);
          const dist = worldSpigotPos.distanceTo(worldSocketPos);

          if (dist < 0.08) {
            if (port.dn !== mySpigot.dn) {
              PlumbingAudio.playErrorSound();
              showToast(`Galat jod! Socket is DN ${port.dn} but spigot is DN ${mySpigot.dn}. Use USR Reducer!`);
              return;
            }

            const offset = port.pos.clone().sub(mySpigot.pos);
            selectedFitting.position.copy(other.position).add(offset);
            selectedFitting.position.y += 0.01; // 10mm pull-back

            PlumbingAudio.playSnapSound();
            showToast('⚡ Magnetic Push-Fit complete with 10mm pull-back! Audible CLICK.');
            PlumbingAudio.speak('Wah! Perfect joint!');
          }
        }
      });
    });
  }

  function setupDNSelector() {
    const dns = [32, 40, 50, 75, 90, 110, 125, 160, 200];
    dnContainer.innerHTML = '';

    dns.forEach(dn => {
      const chip = document.createElement('div');
      chip.className = `dn-chip ${dn === activeDN ? 'active' : ''}`;
      chip.textContent = `DN ${dn}`;
      chip.addEventListener('click', () => {
        document.querySelectorAll('.dn-chip').forEach(c => c.classList.remove('active'));
        chip.classList.add('active');
        activeDN = dn;
        populateShelf();
      });
      dnContainer.appendChild(chip);
    });
  }

  function populateShelf() {
    shelfContainer.innerHTML = '';

    // Pipes
    addFittingCard('USEM Pipe (1.0m)', `DN ${activeDN} × 1000mm (Single Socket)`, () => {
      spawnFitting('pipe', { dn: activeDN, lengthMm: 1000, isDoubleSocket: false });
    });

    addFittingCard('USDM Pipe (0.5m)', `DN ${activeDN} × 500mm (Double Socket)`, () => {
      spawnFitting('pipe', { dn: activeDN, lengthMm: 500, isDoubleSocket: true });
    });

    // Bends
    [15, 30, 45, 67.5, 87.5].forEach(a => {
      addFittingCard(`USB Bend ${a}°`, `DN ${activeDN} • Exact Z1/Z2`, () => {
        spawnFitting('bend', { dn: activeDN, angleDeg: a });
      });
    });

    // Branches & Sweeps
    if (activeDN === 110) {
      addFittingCard('USEA Swept 87.5° 110/75', 'Swifty Anti-Choke Curve R65', () => {
        spawnFitting('branch', { branchType: 'USEA_SWEPT_87', dn1: 110, dn2: 75 });
      });
      addFittingCard('USEA 45° Y-Branch 110/110', 'Full Bore 45° Wye (110Y)', () => {
        spawnFitting('branch', { branchType: 'USEA_45', dn1: 110, dn2: 110 });
      });
      addFittingCard('Huliot 110mm Aerator', 'Sovent Mixing Chamber', () => {
        spawnFitting('aerator', { dn: 110 });
      });
    }

    // Reducers
    addFittingCard(`USR Reducer ${activeDN}/50`, 'Eccentric Level-Invert (Page 25)', () => {
      spawnFitting('reducer', { dn1: 50, dn2: activeDN });
    });

    // P-Trap
    addFittingCard('UltraSilent P-Trap', `DN ${activeDN} (50mm Seal)`, () => {
      spawnFitting('trap', { dn: activeDN });
    });

    // Acoustic Clamp
    addFittingCard('Acoustic Heavy Clamp', `DN ${activeDN} EPDM Rubber Isolator`, () => {
      spawnFitting('clamp', { dn: activeDN });
    });
  }

  function addFittingCard(title, dims, onClick) {
    const card = document.createElement('div');
    card.className = 'fitting-card';
    card.innerHTML = `
      <div class="fitting-title">${title}</div>
      <div class="fitting-dims">${dims}</div>
    `;
    card.addEventListener('click', onClick);
    shelfContainer.appendChild(card);
  }

  function spawnFitting(type, params) {
    let mesh;
    if (type === 'pipe') {
      mesh = FittingFactory.createPipeMesh(params.dn, params.lengthMm, params.isDoubleSocket);
    } else if (type === 'bend') {
      mesh = FittingFactory.createBendMesh(params.dn, params.angleDeg);
    } else if (type === 'branch') {
      mesh = FittingFactory.createBranchMesh(params.branchType, params.dn1, params.dn2);
    } else if (type === 'reducer') {
      mesh = FittingFactory.createReducerMesh(params.dn1, params.dn2);
    } else if (type === 'trap') {
      mesh = FittingFactory.createTrapMesh(params.dn);
    } else if (type === 'clamp') {
      mesh = FittingFactory.createClampMesh(params.dn);
    } else if (type === 'aerator') {
      mesh = FittingFactory.createAeratorMesh(params.dn);
    }

    if (!mesh) return;

    // Place on table top
    const count = placedFittings.length;
    mesh.position.set((count % 3) * 0.35 - 0.35, 0.05, 0.1);

    scene.add(mesh);
    placedFittings.push(mesh);
    originalPositions.set(mesh, { pos: mesh.position.clone(), rot: mesh.rotation.clone() });
    selectFitting(mesh);
    PlumbingAudio.playSnapSound();
    showToast(`Spawned: ${mesh.userData.category.toUpperCase()} (DN ${mesh.userData.dn || mesh.userData.dn1}).`);
  }

  function bindUIEvents() {
    // Mode Switching
    document.querySelectorAll('.mode-tab').forEach(tab => {
      tab.addEventListener('click', () => {
        setMode(tab.dataset.mode);
      });
    });

    // Carousel Navigation Arrows
    document.getElementById('btnPrevStep').addEventListener('click', () => {
      goToStep(currentStepIndex - 1);
    });

    document.getElementById('btnNextStep').addEventListener('click', () => {
      goToStep(currentStepIndex + 1);
    });

    // Primary Assembly Button
    btnPrimaryAssembly.addEventListener('click', () => {
      installGuidedStep(currentStepIndex);
    });

    // Exploded View Button
    document.getElementById('btnExplodedView').addEventListener('click', toggleExplodedView);

    // Play/Animate Button
    document.getElementById('btnPlayAnimation').addEventListener('click', () => {
      goToStep(0);
      let stepIdx = 0;
      const animTimer = setInterval(() => {
        if (stepIdx < 5) {
          installGuidedStep(stepIdx);
          stepIdx++;
        } else {
          clearInterval(animTimer);
          goToStep(5);
        }
      }, 1200);
    });

    // 3D Controls
    document.getElementById('btnModeTranslate').addEventListener('click', () => {
      document.getElementById('btnModeTranslate').classList.add('active');
      document.getElementById('btnModeRotate').classList.remove('active');
      if (transformControls) transformControls.setMode('translate');
    });

    document.getElementById('btnModeRotate').addEventListener('click', () => {
      document.getElementById('btnModeRotate').classList.add('active');
      document.getElementById('btnModeTranslate').classList.remove('active');
      if (transformControls) transformControls.setMode('rotate');
    });

    document.getElementById('btnMakeHorizontal').addEventListener('click', () => {
      if (selectedFitting) {
        selectedFitting.rotation.set(0, 0, Math.PI / 2);
        PlumbingAudio.playSnapSound();
        showToast('Pipe set to Horizontal (Drainage Fall Mode).');
      }
    });

    document.getElementById('btnMakeVertical').addEventListener('click', () => {
      if (selectedFitting) {
        selectedFitting.rotation.set(0, 0, 0);
        PlumbingAudio.playSnapSound();
        showToast('Pipe set to Vertical (Soil Stack Mode).');
      }
    });

    document.getElementById('btnSnapClosest').addEventListener('click', () => {
      checkProximityAndGhostSnap();
    });

    document.getElementById('btnZoomIn').addEventListener('click', () => {
      if (controls) { camera.position.multiplyScalar(0.8); controls.update(); }
    });

    document.getElementById('btnZoomOut').addEventListener('click', () => {
      if (controls) { camera.position.multiplyScalar(1.25); controls.update(); }
    });

    document.getElementById('btnResetView').addEventListener('click', () => {
      if (controls) {
        camera.position.set(0, 0.95, 1.85);
        controls.target.set(0, 0.45, -0.15);
        controls.update();
      }
    });

    document.getElementById('btnDeleteSelected').addEventListener('click', () => {
      if (selectedFitting) {
        if (transformControls) transformControls.detach();
        scene.remove(selectedFitting);
        placedFittings = placedFittings.filter(f => f !== selectedFitting);
        selectedFitting = null;
        showToast('Selected fitting removed from workbench.');
      }
    });

    // Physics Controls
    document.getElementById('flowRateSelect').addEventListener('change', (e) => {
      waterFlowRate = parseFloat(e.target.value);
      updateSoundMeter();
      if (isWaterRunning) PlumbingAudio.playSplashSound();
    });

    document.getElementById('toggleWaterBtn').addEventListener('click', () => {
      isWaterRunning = !isWaterRunning;
      const btn = document.getElementById('toggleWaterBtn');
      btn.textContent = isWaterRunning ? '🛑 Stop Water Flow' : '🌊 Run Water Flow';
      btn.className = `action-btn ${isWaterRunning ? 'danger' : ''}`;
      if (isWaterRunning) PlumbingAudio.playSplashSound();
      updateSoundMeter();
    });

    document.getElementById('hotWaterBtn').addEventListener('click', () => {
      hotWaterMode = !hotWaterMode;
      const btn = document.getElementById('hotWaterBtn');
      btn.textContent = hotWaterMode ? '❄ Cool Down (20°C)' : '🔥 Hot Water (95°C)';
      placedFittings.forEach(mesh => {
        mesh.scale.set(hotWaterMode ? 1.02 : 1.0, hotWaterMode ? 1.02 : 1.0, hotWaterMode ? 1.02 : 1.0);
      });
      showToast(hotWaterMode ? '95°C Hot water running! Pipe expands 2%.' : 'Pipe returned to ambient 20°C.');
    });

    document.getElementById('pressureTestBtn').addEventListener('click', runPressureTest);

    document.getElementById('clearBtn').addEventListener('click', () => {
      placedFittings.forEach(f => scene.remove(f));
      placedFittings = [];
      if (ghostMesh) scene.remove(ghostMesh);
      showToast('Workbench reset.');
    });

    document.getElementById('exportBOMBtn').addEventListener('click', exportBOM);
  }

  function onKeyDown(e) {
    if (e.key === 'e' || e.key === 'E') {
      toggleExplodedView();
    } else if (e.key === 'ArrowRight') {
      goToStep(currentStepIndex + 1);
    } else if (e.key === 'ArrowLeft') {
      goToStep(currentStepIndex - 1);
    }
  }

  function exportBOM() {
    let bom = 'HULIOT ULTRASILENT - WORKBENCH BILL OF MATERIALS (BOM)\n';
    bom += '=======================================================\n';
    bom += `Date: ${new Date().toLocaleDateString()}\n`;
    bom += `Total Fittings on Workbench: ${placedFittings.length}\n\n`;

    placedFittings.forEach((f, idx) => {
      bom += `${idx + 1}. ${f.userData.category.toUpperCase()} - DN ${f.userData.dn || f.userData.dn1}\n`;
    });

    bom += '\nStandards: Certified to EN 1451 & Fraunhofer Acoustic Standard (<15 dB)\n';

    const blob = new Blob([bom], { type: 'text/plain;charset=utf-8;' });
    const link = document.createElement('a');
    link.href = URL.createObjectURL(blob);
    link.download = `Huliot_Workbench_BOM_${Date.now()}.txt`;
    link.click();
    showToast('BOM Exported successfully!');
  }

  function showToast(msg) {
    toastEl.textContent = msg;
    toastEl.style.display = 'block';
    setTimeout(() => { toastEl.style.display = 'none'; }, 3500);
  }

  function onWindowResize() {
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(window.innerWidth, window.innerHeight);
  }

  function animate() {
    requestAnimationFrame(animate);
    if (controls) controls.update();
    updateWaterParticles();
    renderer.render(scene, camera);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();