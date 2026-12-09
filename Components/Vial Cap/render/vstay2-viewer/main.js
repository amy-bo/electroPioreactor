// Vial cap V-stay 2 viewer: bundled with esbuild into one self-contained HTML file (build.mjs).
import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { STLLoader } from 'three/examples/jsm/loaders/STLLoader.js';
import { RoomEnvironment } from 'three/examples/jsm/environments/RoomEnvironment.js';
import { mergeVertices, toCreasedNormals } from 'three/examples/jsm/utils/BufferGeometryUtils.js';

const PARTS = window.__PARTS__;           // name -> base64(gzip(binary STL))
const META = window.__META__ || {};
const params = new URLSearchParams(location.hash.slice(1) || location.search.slice(1));

// ---------------------------------------------------------------- renderer
const stage = document.getElementById('stage');
const renderer = new THREE.WebGLRenderer({ antialias: true, stencil: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.localClippingEnabled = true;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.05;
renderer.setClearColor(0xf2f3f5, 1);
stage.appendChild(renderer.domElement);

const scene = new THREE.Scene();
const pmrem = new THREE.PMREMGenerator(renderer);
scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
const key = new THREE.DirectionalLight(0xffffff, 1.4); key.position.set(-60, 120, -90); scene.add(key);
const fill = new THREE.DirectionalLight(0xffffff, 0.5); fill.position.set(80, 40, 60); scene.add(fill);
scene.add(new THREE.HemisphereLight(0xffffff, 0xd8dbe0, 0.45));

const camera = new THREE.PerspectiveCamera(32, 1, 1, 2000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true; controls.dampingFactor = 0.08;
controls.minDistance = 25; controls.maxDistance = 600;

// OpenSCAD Z-up -> three Y-up. OpenSCAD +Y (the cap's front, septum window) becomes three -Z.
function makeRoot(xOffset) {
  const r = new THREE.Group(); r.rotation.x = -Math.PI / 2; r.position.x = xOffset; scene.add(r); return r;
}

// ---------------------------------------------------------------- materials
const M = {
  pccf:    () => new THREE.MeshStandardMaterial({ color: 0x1c1e22, roughness: 0.62, metalness: 0.0 }),
  septum:  () => new THREE.MeshStandardMaterial({ color: 0xece5d8, roughness: 0.85 }),
  steel:   () => new THREE.MeshStandardMaterial({ color: 0xd3d6db, roughness: 0.28, metalness: 1.0 }),
  dowel:   () => new THREE.MeshStandardMaterial({ color: 0xe2e5ea, roughness: 0.18, metalness: 1.0 }),
  nut:     () => new THREE.MeshStandardMaterial({ color: 0xb9bdc4, roughness: 0.4, metalness: 1.0 }),
  mmo:     () => new THREE.MeshStandardMaterial({ color: 0x4b4752, roughness: 0.55, metalness: 0.6 }),
  ti:      () => new THREE.MeshStandardMaterial({ color: 0xa9adb5, roughness: 0.35, metalness: 1.0 }),
  hub:     () => new THREE.MeshStandardMaterial({ color: 0x88aa48, roughness: 0.5, transparent: true, opacity: 0.85 }),
  silicone:() => new THREE.MeshStandardMaterial({ color: 0xf0a23c, roughness: 0.45, transparent: true, opacity: 0.92 }),
  glass:   () => new THREE.MeshPhysicalMaterial({ color: 0xe4f4f6, roughness: 0.06, metalness: 0, transparent: true, opacity: 0.16, depthWrite: false, side: THREE.DoubleSide }),
};
const CAP_COLOURS = { pccf: 0x3a3d44, septum: 0xd9d0c0, steel: 0x9aa0a8, dowel: 0xa8aeb6, nut: 0x8e939b, mmo: 0x3c3842, ti: 0x8a8f98, silicone: 0xe08a20 };

// what each part is (hover label)
const INFO = {
  old_cap:  ['AEP0.2 cap (as printed)', 'PC-CF, one piece. Round journal bores, 0.33 mm clear of the electrode'],
  v2_cap:   ['V-stay 2 cap (proposed)', 'PC-CF, one piece. Flat 90° V the full column height; bar channels; rear nut slots'],
  pot_cap:  ['V-stay 2 cap, potted (draft)', 'As V-stay 2 plus the potting gallery, wells and witness vents'],
  pot_silicone: ['Potting silicone (shown coloured)', 'One rear injection port → gallery → a well round every needle and electrode → four witness vents'],
  septum:   ['Silicone septum', 'Seals the vial mouth, the electrodes and the needles'],
  cathode:  ['Cathode', '316 stainless rod, 6 mm'],
  anode:    ['Anode (MMO-coated)', 'MMO-coated titanium tube, 6 mm OD, 4 mm bore carries CO₂'],
  anode_ti: ['Anode (bare Ti)', 'The uncoated top of the anode tube'],
  needles:  ['Needles', '16 G stainless'],
  hubs:     ['Luer hubs', ''],
  glass:    ['40 ml vial', ''],
  screw:    ['M3 knurled thumb screw', 'DIN 464, M3 x 8, with washer. One per electrode'],
  old_nut:  ['M3 hex nut', 'AEP0.2: pocket opens downward, under the band'],
  v2_nut:   ['M3 square nut', 'DIN 562, 5.5 x 1.8 mm. Slides into a slot open to the rear'],
  bar:      ['Pressure bar', 'Stainless dowel pin 3 x 20 mm (ISO 8734). The screw presses it; it pushes the electrode into the V along 20 mm'],
};
function infoFor(name) {
  if (INFO[name]) return INFO[name];
  if (name.includes('screw')) return INFO.screw;
  if (name.startsWith('old_nut')) return INFO.old_nut;
  if (name.includes('nut')) return INFO.v2_nut;
  if (name.includes('bar')) return INFO.bar;
  return [name, ''];
}
function matFor(name) {
  if (name.endsWith('_cap')) return 'pccf';
  if (name === 'septum') return 'septum';
  if (name === 'anode') return 'mmo';
  if (name === 'anode_ti') return 'ti';
  if (name === 'hubs') return 'hub';
  if (name === 'glass') return 'glass';
  if (name === 'pot_silicone') return 'silicone';
  if (name.includes('bar')) return 'dowel';
  if (name.includes('nut')) return 'nut';
  return 'steel';
}
// exploded view: how each loose part goes in (OpenSCAD mm, in the root's frame)
function explodeVec(name) {
  if (name.endsWith('screw_p')) return [16, 0, 0];
  if (name.endsWith('screw_n')) return [-16, 0, 0];
  if (name.includes('nut')) return name.startsWith('old_') ? [0, 0, -9] : [0, -13, 0];
  if (name.includes('bar')) return [0, 0, 26];
  return null;
}

// ---------------------------------------------------------------- load
async function gunzip(b64) {
  const bin = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
  const ds = new DecompressionStream('gzip');
  const buf = await new Response(new Blob([bin]).stream().pipeThrough(ds)).arrayBuffer();
  return buf;
}
const loader = new STLLoader();
const geoms = {};
async function loadAll(progress) {
  const names = Object.keys(PARTS); let n = 0;
  for (const name of names) {
    let g = loader.parse(await gunzip(PARTS[name]));
    g.deleteAttribute('normal');
    g = mergeVertices(g, 1e-4);
    g = toCreasedNormals(g, (name === 'glass' ? 50 : 32) * Math.PI / 180);
    g.computeBoundingBox();
    geoms[name] = g;
    progress(++n / names.length);
  }
}

// ---------------------------------------------------------------- scene graph
// sets: one per design shown. Each entry: { root, meshes: [{name, mesh, mat, base, ex, caps}] }
const COMMON = ['septum', 'cathode', 'anode', 'anode_ti', 'needles', 'hubs', 'glass'];
const DESIGNS = {
  old: { label: 'AEP0.2 as printed', parts: ['old_cap', 'old_screw_p', 'old_screw_n', 'old_nut_p', 'old_nut_n', ...COMMON] },
  v2:  { label: 'V-stay 2 (proposed)', parts: ['v2_cap', 'v2_screw_p', 'v2_screw_n', 'v2_nut_p', 'v2_nut_n', 'v2_bar_p', 'v2_bar_n', ...COMMON] },
  pot: { label: 'V-stay 2, potted (draft)', parts: ['pot_cap', 'pot_silicone', 'v2_screw_p', 'v2_screw_n', 'v2_nut_p', 'v2_nut_n', 'v2_bar_p', 'v2_bar_n', ...COMMON] },
};
const GROUP_OF = (n) => n.endsWith('_cap') ? 'cap' : (n.includes('screw') || n.includes('nut')) ? 'screws' : n.includes('bar') ? 'bars'
  : (n === 'needles' || n === 'hubs') ? 'needles' : n === 'glass' ? 'vial' : (n === 'cathode' || n.startsWith('anode')) ? 'electrodes'
  : n === 'pot_silicone' ? 'silicone' : n === 'septum' ? 'septum' : 'other';

const state = {
  design: params.get('design') || 'v2',       // old | v2 | pot | compare
  cut: params.get('cut') || 'none',           // none | v | h | x
  cutPos: null,
  xray: params.get('xray') === '1',
  explode: params.get('explode') === '1' ? 1 : 0,
  show: { electrodes: true, screws: true, bars: true, needles: params.get('needles') !== '0', vial: params.get('vial') === '1', silicone: true, septum: true, cap: true, other: true },
};
const CUTS = {
  none: null,
  v: { label: 'Through the electrodes', normal: [0, 0, 1], def: 0, min: -14, max: 14, axis: 'OpenSCAD y', keepNote: 'front half removed' },
  h: { label: 'Through the screws', normal: [0, -1, 0], def: 33, min: 5, max: 40, axis: 'height', keepNote: 'top removed' },
  x: { label: 'Through a nut and its slot', normal: [-1, 0, 0], def: 12.8, min: -16, max: 17, axis: 'OpenSCAD x', keepNote: 'outer end removed' },
};
// world-space clipping plane (shared by every mesh)
const clipPlane = new THREE.Plane(new THREE.Vector3(0, 0, 1), 0);
const noPlanes = [];

let sets = [];
function clearSets() {
  for (const s of sets) { scene.remove(s.root); s.capRoot && scene.remove(s.capRoot); }
  sets = [];
}
let capOrder = 1;
function buildSet(designKey, xOffset) {
  const d = DESIGNS[designKey];
  const root = makeRoot(xOffset);
  const set = { key: designKey, root, meshes: [], x: xOffset };
  for (const name of d.parts) {
    const g = geoms[name]; if (!g) continue;
    const mk = matFor(name);
    const mat = M[mk]();
    mat.clippingPlanes = noPlanes;
    const mesh = new THREE.Mesh(g, mat);
    mesh.name = name; mesh.userData.info = infoFor(name);
    mesh.renderOrder = mk === 'glass' ? 50 : (mk === 'silicone' ? 40 : 20);
    root.add(mesh);
    const ex = explodeVec(name);
    // stencil cap for solids (not glass, not hubs)
    let caps = null;
    if (!['glass', 'hub'].includes(mk)) {
      const base = new THREE.MeshBasicMaterial({ depthWrite: false, depthTest: false, colorWrite: false, stencilWrite: true, stencilFunc: THREE.AlwaysStencilFunc });
      const back = base.clone(); back.side = THREE.BackSide; back.clippingPlanes = [clipPlane];
      back.stencilFail = back.stencilZFail = back.stencilZPass = THREE.IncrementWrapStencilOp;
      const front = base.clone(); front.side = THREE.FrontSide; front.clippingPlanes = [clipPlane];
      front.stencilFail = front.stencilZFail = front.stencilZPass = THREE.DecrementWrapStencilOp;
      const m0 = new THREE.Mesh(g, back), m1 = new THREE.Mesh(g, front);
      const order = capOrder++;
      m0.renderOrder = m1.renderOrder = order;
      mesh.add(m0); mesh.add(m1);
      const capMat = new THREE.MeshStandardMaterial({ color: CAP_COLOURS[mk] ?? 0x888888, roughness: 0.7, metalness: mk === 'pccf' || mk === 'septum' || mk === 'silicone' ? 0 : 0.6,
        stencilWrite: true, stencilRef: 0, stencilFunc: THREE.NotEqualStencilFunc,
        stencilFail: THREE.ReplaceStencilOp, stencilZFail: THREE.ReplaceStencilOp, stencilZPass: THREE.ReplaceStencilOp });
      const cap = new THREE.Mesh(new THREE.PlaneGeometry(400, 400), capMat);
      cap.renderOrder = order + 0.1;
      cap.onAfterRender = (r) => r.clearStencil();
      cap.userData.owner = mesh;
      scene.add(cap);
      caps = { m0, m1, cap };
    }
    set.meshes.push({ name, mesh, mk, ex, caps, group: GROUP_OF(name) });
  }
  return set;
}

// labels over each design in compare mode
const labelsEl = document.getElementById('labels');
function rebuild() {
  clearSets();
  for (const c of scene.children.filter((o) => o.userData.owner)) scene.remove(c);
  capOrder = 1;
  if (state.design === 'compare') {
    sets.push(buildSet('old', 21));
    sets.push(buildSet('v2', -21));
  } else sets.push(buildSet(state.design, 0));
  labelsEl.innerHTML = '';
  if (state.design === 'compare') for (const s of sets) {
    const el = document.createElement('div'); el.className = 'tag'; el.textContent = DESIGNS[s.key].label; labelsEl.appendChild(el); s.tag = el;
  }
  applyState();
}

function applyState() {
  const cut = CUTS[state.cut];
  if (cut) {
    if (state.cutPos == null) state.cutPos = cut.def;
    clipPlane.normal.set(...cut.normal);
    clipPlane.constant = state.cutPos;
  }
  for (const s of sets) for (const p of s.meshes) {
    const vis = !!state.show[p.group];
    p.mesh.visible = vis;
    const m = p.mesh.material;
    const isCap = p.mk === 'pccf';
    if (isCap) {
      m.transparent = state.xray; m.opacity = state.xray ? 0.2 : 1; m.depthWrite = !state.xray; m.needsUpdate = true;
      p.mesh.renderOrder = state.xray ? 45 : 20;
    }
    const clipThis = !!cut;
    m.clippingPlanes = clipThis ? [clipPlane] : noPlanes;
    if (p.caps) {
      const capOn = clipThis && vis && !(isCap && state.xray);
      p.caps.m0.visible = p.caps.m1.visible = capOn;
      p.caps.cap.visible = capOn;
    }
  }
  updateCapPlanes();
  syncUI();
}
function updateCapPlanes() {
  const n = clipPlane.normal, q = new THREE.Vector3(), target = new THREE.Vector3();
  clipPlane.coplanarPoint(q);
  for (const c of scene.children) if (c.userData.owner) {
    c.position.copy(q);
    c.lookAt(target.copy(q).sub(n));   // face the kept side's outside: normal points into the kept half, so look against it
  }
}

// ---------------------------------------------------------------- explode animation
let exT = state.explode, exGoal = state.explode;
function setExplodePositions(t) {
  const e = t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
  for (const s of sets) for (const p of s.meshes) if (p.ex) p.mesh.position.set(p.ex[0] * e, p.ex[1] * e, p.ex[2] * e);
}

// ---------------------------------------------------------------- camera views
// Positions in OpenSCAD coords (x right-as-seen-from-rear.., y front, z up) relative to the target, converted to three.
const VIEWS = {
  front: { dir: [0.0, 1, 0.28], dist: 1.0 },
  iso:   { dir: [-0.55, 1, 0.55], dist: 1.0 },
  rear:  { dir: [0.35, -1, 0.35], dist: 1.0 },
  side:  { dir: [-1, 0.0, 0.18], dist: 1.0 },
  right: { dir: [1, -0.35, 0.22], dist: 1.0 },
  top:   { dir: [0.0, 0.02, 1], dist: 1.0 },
};
function scadToThree(v) { return new THREE.Vector3(v[0], v[2], -v[1]); }
let camAnim = null;
function goView(key, instant) {
  const v = VIEWS[key]; if (!v) return;
  const compare = state.design === 'compare';
  const tgt = new THREE.Vector3(0, state.show.vial && !compare ? 5 : (state.cut === 'h' ? state.cutPos : 27), 0);
  const dist = (compare ? 200 : 150) * (state.show.vial && !compare ? 1.7 : 1) * v.dist * (state.cut !== 'none' && !compare ? 0.72 : 1);
  const dir = scadToThree(v.dir).normalize();
  const pos = tgt.clone().add(dir.multiplyScalar(dist));
  if (instant) { camera.position.copy(pos); controls.target.copy(tgt); controls.update(); return; }
  const p0 = camera.position.clone(), t0 = controls.target.clone();
  // duration so no turn is faster than ~60 deg/s
  const a0 = p0.clone().sub(t0).normalize(), a1 = pos.clone().sub(tgt).normalize();
  const ang = Math.acos(Math.min(1, Math.max(-1, a0.dot(a1)))) * 180 / Math.PI;
  const dur = Math.max(0.9, ang / 55);
  camAnim = { p0, t0, p1: pos, t1: tgt, r0: p0.distanceTo(t0), r1: dist, start: performance.now(), dur: dur * 1000 };
  state.view = key; syncUI();
}
function stepCam(now) {
  if (!camAnim) return;
  let t = Math.min(1, (now - camAnim.start) / camAnim.dur);
  const e = t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
  const tg = camAnim.t0.clone().lerp(camAnim.t1, e);
  // arc: slerp the direction, lerp the radius
  const d0 = camAnim.p0.clone().sub(camAnim.t0).normalize(), d1 = camAnim.p1.clone().sub(camAnim.t1).normalize();
  const q = new THREE.Quaternion().setFromUnitVectors(d0, d1);
  const qi = new THREE.Quaternion().slerp(q, e);
  const dir = d0.clone().applyQuaternion(qi);
  const r = camAnim.r0 + (camAnim.r1 - camAnim.r0) * e;
  camera.position.copy(tg).add(dir.multiplyScalar(r));
  controls.target.copy(tg);
  if (t >= 1) camAnim = null;
}

// ---------------------------------------------------------------- UI
const $ = (s) => document.querySelector(s);
const DESC = {
  old: 'As printed for AEP0.2. One thumb screw per electrode pushes it against a round bore with 0.33 mm clearance, so it can still tilt. The hex nut pocket opens downward, under the band.',
  v2: 'Same 37 mm rocket shape, one thumb screw per electrode. The screw presses a 3 × 20 mm stainless dowel (the pressure bar), which pushes the electrode into a flat 90° V that runs the full column height: three 20 mm line contacts, so it cannot tilt or splay. Square nuts slide in from the rear.',
  pot: 'V-stay 2 with silicone potting: one injection port at the rear feeds a gallery that runs through a well round every needle and electrode, skipping the septum window. Silicone at the four witness vents means every well is full.',
  compare: 'Left: AEP0.2 as printed. Right: V-stay 2. Same camera, same scale.',
};
function syncUI() {
  document.querySelectorAll('[data-design]').forEach((b) => b.setAttribute('aria-pressed', b.dataset.design === state.design));
  document.querySelectorAll('[data-cut]').forEach((b) => b.setAttribute('aria-pressed', b.dataset.cut === state.cut));
  document.querySelectorAll('[data-view]').forEach((b) => b.setAttribute('aria-pressed', b.dataset.view === state.view));
  document.querySelectorAll('[data-show]').forEach((b) => b.setAttribute('aria-pressed', !!state.show[b.dataset.show]));
  $('#xray').setAttribute('aria-pressed', state.xray);
  $('#explode').setAttribute('aria-pressed', exGoal === 1);
  $('#explode').textContent = exGoal === 1 ? 'Assemble' : 'Take apart';
  $('#sil').hidden = state.design !== 'pot';
  $('#bars').hidden = state.design === 'old';
  const cut = CUTS[state.cut];
  $('#cutrow').hidden = !cut;
  if (cut) { const r = $('#cutpos'); r.min = cut.min; r.max = cut.max; r.step = 0.1; r.value = state.cutPos; $('#cutval').textContent = (state.cut === 'h' ? state.cutPos : state.cutPos).toFixed(1) + ' mm'; }
  $('#desc').textContent = DESC[state.design];
}
document.querySelectorAll('[data-design]').forEach((b) => b.addEventListener('click', () => {
  const was = state.design === 'compare'; state.design = b.dataset.design; rebuild(); setExplodePositions(exT);
  if (was !== (state.design === 'compare')) goView(state.view || 'iso');
}));
document.querySelectorAll('[data-cut]').forEach((b) => b.addEventListener('click', () => {
  state.cut = b.dataset.cut; state.cutPos = CUTS[state.cut]?.def ?? null; applyState();
  if (state.cut === 'h') goView('top'); else if (state.cut === 'v' || state.cut === 'x') goView(state.cut === 'x' ? 'right' : 'front');
}));
document.querySelectorAll('[data-view]').forEach((b) => b.addEventListener('click', () => goView(b.dataset.view)));
document.querySelectorAll('[data-show]').forEach((b) => b.addEventListener('click', () => { state.show[b.dataset.show] = !state.show[b.dataset.show]; applyState(); if (b.dataset.show === 'vial') goView(state.view || 'iso'); }));
$('#xray').addEventListener('click', () => { state.xray = !state.xray; applyState(); });
$('#explode').addEventListener('click', () => { exGoal = exGoal ? 0 : 1; syncUI(); });
$('#cutpos').addEventListener('input', (e) => { state.cutPos = parseFloat(e.target.value); applyState(); });

// hover labels
const tip = $('#tip'), ray = new THREE.Raycaster(), mouse = new THREE.Vector2();
let lastMove = null;
renderer.domElement.addEventListener('pointermove', (e) => { lastMove = e; });
renderer.domElement.addEventListener('pointerleave', () => { lastMove = null; tip.classList.remove('show'); });
function hover() {
  if (!lastMove) return;
  const e = lastMove; lastMove = null;
  const r = renderer.domElement.getBoundingClientRect();
  mouse.set(((e.clientX - r.left) / r.width) * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1);
  ray.setFromCamera(mouse, camera);
  const targets = []; for (const s of sets) for (const p of s.meshes) if (p.mesh.visible && p.mk !== 'glass') targets.push(p.mesh);
  let hits = ray.intersectObjects(targets, false);
  if (CUTS[state.cut]) hits = hits.filter((h) => clipPlane.distanceToPoint(h.point) >= -0.01);
  if (state.xray) { const nonCap = hits.filter((h) => !h.object.name.endsWith('_cap')); if (nonCap.length) hits = nonCap; }
  if (!hits.length) { tip.classList.remove('show'); return; }
  const [t, s] = hits[0].object.userData.info;
  tip.innerHTML = `<b>${t}</b>${s ? `<span>${s}</span>` : ''}`;
  tip.style.transform = `translate(${Math.min(e.clientX + 14, innerWidth - 330)}px, ${e.clientY + 14}px)`;
  tip.classList.add('show');
}

// ---------------------------------------------------------------- loop
function resize() {
  const w = stage.clientWidth, h = stage.clientHeight;
  renderer.setSize(w, h, false); camera.aspect = w / h; camera.updateProjectionMatrix();
}
addEventListener('resize', resize);
let last = performance.now();
function frame(now) {
  const dt = Math.min(0.05, (now - last) / 1000); last = now;
  if (exT !== exGoal) { exT += Math.sign(exGoal - exT) * dt / 1.4; exT = Math.min(1, Math.max(0, exT)); setExplodePositions(exT); }
  stepCam(now);
  controls.update();
  hover();
  if (state.design === 'compare') for (const s of sets) if (s.tag) {
    const p = new THREE.Vector3(s.x, 48, 0).project(camera);
    s.tag.style.transform = `translate(-50%, -100%) translate(${(p.x * 0.5 + 0.5) * stage.clientWidth}px, ${(-p.y * 0.5 + 0.5) * stage.clientHeight}px)`;
  }
  renderer.render(scene, camera);
  requestAnimationFrame(frame);
}

(async function start() {
  const bar = $('#progress i');
  try {
    await loadAll((f) => { bar.style.width = (f * 100).toFixed(0) + '%'; });
  } catch (err) {
    $('#status .t').textContent = 'Could not load the model'; $('#status .s').textContent = String(err); return;
  }
  $('#status').classList.add('gone');
  resize();
  rebuild();
  if (params.get('cut') && CUTS[params.get('cut')]) { state.cutPos = params.has('pos') ? parseFloat(params.get('pos')) : CUTS[state.cut].def; applyState(); }
  setExplodePositions(exT);
  state.view = params.get('view') || 'iso';
  goView(state.view, true);
  if (params.get('ui') === '0') document.body.classList.add('still');
  document.body.dataset.ready = '1';
  requestAnimationFrame(frame);
})();
