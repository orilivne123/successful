// Motion kit for scene and overlay files:  import * as kit from '/kit.js';
// Everything is a pure function of t (seconds), so any frame can be drawn on its own.
export const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
export const at = (t, start, dur) => clamp((t - start) / dur);            // 0..1 progress of one move
export const lerp = (a, b, k) => a + (b - a) * k;
export const out = k => 1 - Math.pow(2, -10 * k) * (k < 1 ? 1 : 0);      // arrivals: fast, long tail
export const inn = k => k * k * k;                                        // exits: accelerate
export const inOut = k => k < .5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2; // camera moves
export const back = (k, s = 1.6) => 1 + (s + 1) * Math.pow(k - 1, 3) + s * Math.pow(k - 1, 2); // small overshoot
// seeded random, so a re-render gives the same picture
export const rand = i => { const x = Math.sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };

const rtl = s => /[\u0590-\u06FF]/.test(s);
export function text(ctx, s, x, y, o = {}) {
  ctx.save();
  ctx.font = `${o.weight || 800} ${o.size || 72}px ${o.font || 'Tahoma, "Segoe UI", Arial, sans-serif'}`;
  ctx.textAlign = o.align || 'center'; ctx.textBaseline = 'middle'; ctx.lineJoin = 'round';
  ctx.direction = rtl(s) ? 'rtl' : 'ltr';
  const max = o.max || ctx.canvas.width * 0.82, w = ctx.measureText(s).width;
  ctx.translate(x, y); if (w > max) ctx.scale(max / w, max / w);
  if (o.stroke) { ctx.lineWidth = o.strokeWidth || (o.size || 72) * .16; ctx.strokeStyle = o.stroke; ctx.strokeText(s, 0, 0); }
  ctx.fillStyle = o.color || '#fff'; ctx.fillText(s, 0, 0);
  ctx.restore();
}
// words arrive one after another (never letter by letter: Hebrew and Arabic read as words)
export function reveal(ctx, s, x, y, t, o = {}) {
  const size = o.size || 72, words = s.split(' '), step = o.step ?? .08;
  ctx.save(); ctx.font = `${o.weight || 800} ${size}px Tahoma, "Segoe UI", Arial, sans-serif`;
  const gap = ctx.measureText(' ').width, widths = words.map(w => ctx.measureText(w).width);
  ctx.restore();
  const total = widths.reduce((a, b) => a + b, 0) + gap * (words.length - 1);
  const k = Math.min(1, (o.max || ctx.canvas.width * .82) / total), dir = rtl(s) ? -1 : 1;
  let edge = x - dir * total * k / 2;
  words.forEach((w, i) => {
    const p = out(at(t, i * step, .35)), cx = edge + dir * widths[i] * k / 2;
    edge += dir * (widths[i] + gap) * k;
    if (p <= 0) return;
    ctx.save(); ctx.globalAlpha = p;
    text(ctx, w, cx, y + (1 - p) * size * .35, { ...o, size: size * k, max: 1e9, color: o.accent && o.accent.word === i ? o.accent.color : o.color });
    ctx.restore();
  });
}
export function card(ctx, x, y, w, h, o = {}) {
  ctx.save();
  if (o.shadow !== false) { ctx.shadowColor = 'rgba(0,0,0,.35)'; ctx.shadowBlur = 50; ctx.shadowOffsetY = 24; }
  ctx.fillStyle = o.color || '#fff'; ctx.beginPath(); ctx.roundRect(x, y, w, h, o.radius ?? 36); ctx.fill();
  ctx.restore();
}
// draws an image or video frame covering a box, with rounded corners
export function cover(ctx, el, x, y, w, h, o = {}) {
  const ew = el.videoWidth || el.naturalWidth || el.width, eh = el.videoHeight || el.naturalHeight || el.height;
  const k = Math.max(w / ew, h / eh) * (o.zoom || 1);
  ctx.save(); ctx.beginPath(); ctx.roundRect(x, y, w, h, o.radius || 0); ctx.clip();
  ctx.drawImage(el, x + (w - ew * k) * (o.fx ?? .5), y + (h - eh * k) * (o.fy ?? .5), ew * k, eh * k);
  ctx.restore();
}
// slow drifting glow, so a held frame is never dead still
export function glow(ctx, t, W, H, base = '#0b0b12', colors = ['#ff7a45', '#6a5cff']) {
  ctx.fillStyle = base; ctx.fillRect(0, 0, W, H);
  colors.forEach((c, i) => {
    const x = W * (.3 + .4 * i) + Math.sin(t * .6 + i * 2) * W * .08, y = H * (.3 + .35 * i) + Math.cos(t * .5 + i) * H * .05;
    const g = ctx.createRadialGradient(x, y, 0, x, y, W * .75);
    g.addColorStop(0, c + '55'); g.addColorStop(1, c + '00');
    ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  });
}
