.pragma library

const DEG = Math.PI / 180;
const L = (a, b) => ({ t: 'L', a, b });
const A = (c, r, a0, a1) => ({ t: 'A', c, r, a0, a1 });
const P = (prims, closed) => ({ prims, closed: !!closed });

function pt(p, t) {
  if (p.t === 'L') return [p.a[0] + (p.b[0] - p.a[0]) * t, p.a[1] + (p.b[1] - p.a[1]) * t];
  const a = (p.a0 + (p.a1 - p.a0) * t) * DEG;
  return [p.c[0] + p.r * Math.cos(a), p.c[1] + p.r * Math.sin(a)];
}
function plen(p) {
  if (p.t === 'L') return Math.hypot(p.b[0] - p.a[0], p.b[1] - p.a[1]);
  return Math.abs(p.a1 - p.a0) * DEG * p.r;
}
function moveP(p, dx, dy) {
  if (p.t === 'L') return L([p.a[0] + dx, p.a[1] + dy], [p.b[0] + dx, p.b[1] + dy]);
  return A([p.c[0] + dx, p.c[1] + dy], p.r, p.a0, p.a1);
}
const fmt = n => String(Math.round(n * 1000) / 1000);

function svgD(path) {
  const pr = path.prims;
  if (!pr.length) return '';
  let s0 = pt(pr[0], 0);
  let d = 'M' + fmt(s0[0]) + ' ' + fmt(s0[1]);
  for (const p of pr) {
    if (p.t === 'L') {
      const e = pt(p, 1);
      d += 'L' + fmt(e[0]) + ' ' + fmt(e[1]);
    } else {
      const span = Math.abs(p.a1 - p.a0);
      const n = Math.max(1, Math.ceil(span / 179));
      const sweep = p.a1 > p.a0 ? 1 : 0;
      for (let i = 1; i <= n; i++) {
        const e = pt(p, i / n);
        d += 'A' + fmt(p.r) + ' ' + fmt(p.r) + ' 0 0 ' + sweep + ' ' + fmt(e[0]) + ' ' + fmt(e[1]);
      }
    }
  }
  if (path.closed) d += 'Z';
  return d;
}

function rrect(x0, y0, x1, y1, r) {
  r = Math.min(r, (x1 - x0) / 2, (y1 - y0) / 2);
  const pr = [];
  const ln = (a, b) => { if (Math.hypot(b[0] - a[0], b[1] - a[1]) > 1e-6) pr.push(L(a, b)); };
  ln([x0 + r, y0], [x1 - r, y0]);
  if (r > 0) pr.push(A([x1 - r, y0 + r], r, -90, 0));
  ln([x1, y0 + r], [x1, y1 - r]);
  if (r > 0) pr.push(A([x1 - r, y1 - r], r, 0, 90));
  ln([x1 - r, y1], [x0 + r, y1]);
  if (r > 0) pr.push(A([x0 + r, y1 - r], r, 90, 180));
  ln([x0, y1 - r], [x0, y0 + r]);
  if (r > 0) pr.push(A([x0 + r, y0 + r], r, 180, 270));
  return P(pr, true);
}
const circle = (c, r) => P([A(c, r, 0, 360)], true);
function poly(pts, closed) {
  const pr = [];
  for (let i = 0; i < pts.length - 1; i++) pr.push(L(pts[i], pts[i + 1]));
  if (closed) pr.push(L(pts[pts.length - 1], pts[0]));
  return P(pr, closed);
}

function massCenter(paths) {
  let sx = 0, sy = 0, sw = 0, x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
  for (const path of paths) for (const p of path.prims) {
    const n = 48, l = plen(p) / n;
    for (let i = 0; i < n; i++) {
      const q = pt(p, (i + 0.5) / n);
      sx += q[0] * l; sy += q[1] * l; sw += l;
    }
    for (let i = 0; i <= n; i++) {
      const q = pt(p, i / n);
      x0 = Math.min(x0, q[0]); y0 = Math.min(y0, q[1]); x1 = Math.max(x1, q[0]); y1 = Math.max(y1, q[1]);
    }
  }
  return { mass: [sx / sw, sy / sw], box: [(x0 + x1) / 2, (y0 + y1) / 2] };
}
function balance(paths, axes) {
  const m = massCenter(paths);
  const dx = axes.includes('x') ? 12 - (m.mass[0] + m.box[0]) / 2 : 0;
  const dy = axes.includes('y') ? 12 - (m.mass[1] + m.box[1]) / 2 : 0;
  return paths.map(pa => P(pa.prims.map(p => moveP(p, dx, dy)), pa.closed));
}

const SLASH = [[4, 4], [20, 20]];

function build(name, o) {
  const sw = o.sw, out = [];
  const S = (path, tone, w) => out.push({ d: svgD(path), mode: 'stroke', tone: tone || 'main', w: w || sw });
  const F = (path, tone) => out.push({ d: svgD(path), mode: 'fill', tone: tone || 'main', w: 0 });
  const B = (path, tone, w) => out.push({ d: svgD(path), mode: 'both', tone: tone || 'main', w });
  const slashed = paths => {
    for (const pa of paths) S(pa);
    S(poly(SLASH), 'cut', sw * 2);
    S(poly(SLASH));
  };
  const lv = Math.max(0, Math.min(1, o.level));
  switch (name) {
    case 'wifi': {
      const c = [12, 18.5], rd = sw * 0.8, gap = (13.5 - rd - sw * 2.5) / 3;
      const radii = [0, 1, 2].map(i => rd + gap + sw / 2 + i * (sw + gap));
      const n = lv <= 0 ? 0 : Math.min(3, Math.ceil(lv * 3 - 1e-9));
      const arcs = radii.map(r => P([A(c, r, -135, -45)]));
      if (o.off) {
        slashed(arcs);
        F(circle(c, rd));
      } else {
        arcs.forEach((a, i) => { if (i < n) S(a); });
        F(circle(c, rd));
      }
      break;
    }
    case 'battery': {
      const tone = o.low && !o.charging ? 'red' : 'main';
      const x0 = 2, x1 = 19.75, y0 = 6, y1 = 18, r = 3.25;
      S(rrect(x0, y0, x1, y1, r), tone);
      const nx = x1 + sw * 0.9;
      S(poly([[nx, 10.25], [nx, 13.75]]), tone);
      const gp = sw * 0.5;
      const ix0 = x0 + sw / 2 + gp, ix1 = x1 - sw / 2 - gp, iy0 = y0 + sw / 2 + gp, iy1 = y1 - sw / 2 - gp;
      const fw = lv * (ix1 - ix0);
      if (fw > 0.01) {
        const fr = Math.min(Math.max(r - sw / 2 - gp, 0.6), (iy1 - iy0) / 2, fw / 2);
        F(rrect(ix0, iy0, ix0 + fw, iy1, fr), tone);
      }
      if (o.charging) {
        const halo = gp * 2.4;
        if (o.bolt === 'line') {
          const bolt = poly([[13.5, 3.5], [9.5, 12.5], [14.5, 11.5], [10.5, 20.5]]);
          S(bolt, 'cut', sw + halo);
          S(bolt, tone === 'red' ? 'main' : tone);
        } else {
          const N = [[0.6, 0], [0.06, 0.56], [0.46, 0.56], [0.4, 1], [0.94, 0.44], [0.54, 0.44]];
          const bolt = poly(N.map(([u, v]) => [12 + (u - 0.5) * 10, 3.75 + v * 16.5]), true);
          B(bolt, 'cut', sw * 0.5 + halo);
          B(bolt, tone === 'red' ? 'main' : tone, sw * 0.5);
        }
      }
      break;
    }
    case 'volume': {
      S(poly([[3, 9.5], [6, 9.5], [10, 5.5], [10, 18.5], [6, 14.5], [3, 14.5]], true));
      const c = [10, 12];
      if (o.off) {
        S(poly([[14, 9], [20, 15]])); S(poly([[14, 15], [20, 9]]));
      } else {
        const n = lv <= 0 ? 0 : lv < 0.5 ? 1 : 2;
        [6.5, 11].forEach((r, i) => {
          const w = P([A(c, r, -45, 45)]);
          if (i < n) S(w);
        });
      }
      break;
    }
    case 'mic': {
      const parts = [rrect(9, 2.5, 15, 13.5, 3), P([A([12, 10.5], 6.5, 0, 180)]), poly([[12, 17], [12, 21]])];
      if (o.off) slashed(parts); else parts.forEach(p => S(p));
      break;
    }
    case 'brightness': {
      S(circle([12, 12], 4));
      const len = Math.max(0.01, 2.5 * lv);
      for (let k = 0; k < 8; k++) {
        const a = k * 45 * DEG, ca = Math.cos(a), sa = Math.sin(a);
        S(poly([[12 + 8 * ca, 12 + 8 * sa], [12 + (8 + len) * ca, 12 + (8 + len) * sa]]));
      }
      break;
    }
    case 'bluetooth': {
      const rune = poly([[6.75, 7.5], [17.25, 16.5], [12, 21], [12, 3], [17.25, 7.5], [6.75, 16.5]]);
      if (o.off) slashed([rune]);
      else {
        S(rune);
        if (o.connected) { F(circle([3.75, 12], sw * 0.6)); F(circle([20.25, 12], sw * 0.6)); }
      }
      break;
    }
    case 'power':
      S(P([A([12, 12], 8, -52, 232)]));
      S(poly([[12, 2.5], [12, 10.5]]));
      break;
    case 'lock': {
      const ps = balance([
        rrect(5, 10, 19, 20.5, 2.5),
        P([L([8, 10], [8, 7]), A([12, 7], 4, 180, 360), L([16, 7], [16, 10])]),
        poly([[12, 14], [12, 16.5]])
      ], 'y');
      ps.forEach(p => S(p));
      break;
    }
    case 'logout':
      S(P([L([10.5, 4], [6.5, 4]), A([6.5, 6], 2, 270, 180), L([4.5, 6], [4.5, 18]), A([6.5, 18], 2, 180, 90), L([6.5, 20], [10.5, 20])]));
      S(poly([[9.5, 12], [19.5, 12]]));
      S(poly([[16, 8.5], [19.5, 12], [16, 15.5]]));
      break;
    case 'suspend': {
      const c1 = [12, 12], r1 = 8.5, c2 = [17.5, 7], r2 = 7.5;
      const dx = c2[0] - c1[0], dy = c2[1] - c1[1], d = Math.hypot(dx, dy);
      const a = (d * d + r1 * r1 - r2 * r2) / (2 * d);
      const base1 = Math.atan2(dy, dx) / DEG, h1 = Math.acos(a / r1) / DEG;
      const base2 = Math.atan2(-dy, -dx) / DEG, h2 = Math.acos((d - a) / r2) / DEG;
      const moon = P([A(c1, r1, base1 + h1, base1 - h1 + 360), A(c2, r2, base2 + h2, base2 - h2)], true);
      balance([moon], 'xy').forEach(p => S(p));
      break;
    }
    case 'reboot': {
      const c = [12, 12], r = 8, a0 = -30, a1 = 250;
      const aa = a1 * DEG, e = [c[0] + r * Math.cos(aa), c[1] + r * Math.sin(aa)];
      const tx = -Math.sin(aa), ty = Math.cos(aa);
      const tip = [e[0] + tx * 3, e[1] + ty * 3];
      const back = Math.atan2(-ty, -tx);
      const wing = sg => { const b = back + sg * 45 * DEG; return [tip[0] + 4 * Math.cos(b), tip[1] + 4 * Math.sin(b)]; };
      balance([P([A(c, r, a0, a1), L(e, tip)]), poly([wing(1), tip, wing(-1)])], 'xy').forEach(p => S(p));
      break;
    }
    case 'mouse':
      S(rrect(6.5, 3, 17.5, 21, 5.5));
      S(poly([[12, 6.5], [12, 9.5]]));
      break;
    case 'keyboard':
      S(rrect(2.5, 6, 21.5, 18, 2.5));
      [7, 12, 17].forEach(x => S(poly([[x, 10], [x + 0.01, 10]])));
      S(poly([[8, 14], [16, 14]]));
      break;
    case 'headset':
      S(P([A([12, 13], 8, 180, 360)]));
      S(rrect(2.5, 13, 7.5, 20.5, 2));
      S(rrect(16.5, 13, 21.5, 20.5, 2));
      break;
    case 'controller': {
      const k = [[8, 6], [16, 6], [19.6, 7.3], [21.4, 12.5], [21.2, 17.3], [19, 18.8], [16.6, 16.6], [15, 15.6], [9, 15.6], [7.4, 16.6], [5, 18.8], [2.8, 17.3], [2.6, 12.5], [4.4, 7.3]];
      let d = 'M' + fmt(k[0][0]) + ' ' + fmt(k[0][1]);
      for (let i = 0; i < k.length; i++) {
        const p0 = k[(i - 1 + k.length) % k.length], p1 = k[i], p2 = k[(i + 1) % k.length], p3 = k[(i + 2) % k.length];
        const c1 = [p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6];
        const c2 = [p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6];
        d += 'C' + [c1, c2, p2].map(q => fmt(q[0]) + ' ' + fmt(q[1])).join(' ');
      }
      out.push({ d: d + 'Z', mode: 'stroke', tone: 'main', w: sw });
      S(poly([[6.6, 10.8], [9.4, 10.8]])); S(poly([[8, 9.4], [8, 12.2]]));
      S(poly([[15, 12.1], [15.01, 12.1]])); S(poly([[17.6, 9.7], [17.61, 9.7]]));
      break;
    }
    case 'chevron-left':
    case 'chevron-right':
    case 'chevron-up':
    case 'chevron-down': {
      const base = [[14.5, 6], [8.5, 12], [14.5, 18]];
      const rot = { 'chevron-left': 0, 'chevron-up': 90, 'chevron-right': 180, 'chevron-down': 270 }[name] * DEG;
      const pts = base.map(([x, y]) => [12 + (x - 12) * Math.cos(rot) - (y - 12) * Math.sin(rot), 12 + (x - 12) * Math.sin(rot) + (y - 12) * Math.cos(rot)]);
      balance([poly(pts)], 'xy').forEach(p => S(p));
      break;
    }
    case 'external':
      S(P([L([10.5, 6], [6.5, 6]), A([6.5, 8.5], 2.5, 270, 180), L([4, 8.5], [4, 17.5]), A([6.5, 17.5], 2.5, 180, 90), L([6.5, 20], [15.5, 20]), A([15.5, 17.5], 2.5, 90, 0), L([18, 17.5], [18, 13.5])]));
      S(poly([[11, 13], [20, 4]]));
      S(poly([[14, 4], [20, 4], [20, 10]]));
      break;
    case 'plus':
      S(poly([[12, 5], [12, 19]])); S(poly([[5, 12], [19, 12]]));
      break;
    case 'close':
      S(poly([[6, 6], [18, 18]])); S(poly([[18, 6], [6, 18]]));
      break;
    case 'equalizer': {
      const parts = [
        poly([[5.5, 4], [5.5, 20]]),
        poly([[12, 4], [12, 20]]),
        poly([[18.5, 4], [18.5, 20]]),
        poly([[3.5, 9], [7.5, 9]]),
        poly([[10, 15], [14, 15]]),
        poly([[16.5, 8], [20.5, 8]])
      ];
      if (o.off) slashed(parts); else parts.forEach(p => S(p));
      break;
    }
    case 'keep-awake':
      S(circle([12, 12], 8));
      F(circle([12, 12], 3.4), o.off ? 'main' : 'peach');
      break;
    case 'vpn': {
      const shield = o.connected
        ? 'M19 9.2 V6 L12 3 L5 6 V11.5 C5 15.8 7.6 19.1 10.6 20.5'
        : 'M12 3 L19 6 V11.5 C19 16.2 15.9 19.6 12 21 C8.1 19.6 5 16.2 5 11.5 V6 Z';
      out.push({ d: shield, mode: 'stroke', tone: 'main', w: sw });
      break;
    }
    case 'bookmark':
      S(poly([[6.5, 4.5], [17.5, 4.5], [17.5, 19.8], [12, 15.8], [6.5, 19.8]], true));
      break;
  }
  return out;
}
