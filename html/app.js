(() => {
'use strict';
const root = document.getElementById('root'), dot = document.getElementById('dot'), menu = document.getElementById('menu'), marks = document.getElementById('marks');
const NS = 'http://www.w3.org/2000/svg';
const P = {
  car: 'M5 17h14M3 13l2-6a2 2 0 0 1 2-1.4h10A2 2 0 0 1 19 7l2 6v4a1 1 0 0 1-1 1h-2v-2H6v2H4a1 1 0 0 1-1-1zM7 13h.01M17 13h.01',
  user: 'M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z',
  key: 'M21 2l-2 2m-7.6 7.6a5.5 5.5 0 1 1-7.8 7.8 5.5 5.5 0 0 1 7.8-7.8zm0 0L15.5 7.5m0 0l3 3L22 7l-3-3m-3.5 3.5L19 4',
  box: 'M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8',
  fuel: 'M4 21V5a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v16M3 21h12M14 9h2a2 2 0 0 1 2 2v5a1.5 1.5 0 0 0 3 0V8l-3-3',
  hand: 'M18 11V6a2 2 0 0 0-4 0M14 10V4a2 2 0 0 0-4 0v2M10 10.5V6a2 2 0 0 0-4 0v8M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.9-5.9-2.4L3.4 16a2 2 0 0 1 3.2-2.4L8 15',
  door: 'M13 4h3a2 2 0 0 1 2 2v14M2 20h3M13 20h9M10 12v.01M13 4.6L7 3a1 1 0 0 0-1 1v16h7z',
  lock: 'M6 11V8a6 6 0 0 1 12 0v3M5 11h14v10H5z', unlock: 'M6 11V8a6 6 0 0 1 11.5-2.4M5 11h14v10H5z',
  cart: 'M3 3h2l2.7 12.4a2 2 0 0 0 2 1.6h7.7a2 2 0 0 0 2-1.6L21 7H6M9 21h.01M18 21h.01',
  briefcase: 'M3 7h18v13H3zM8 7V4h8v3', comments: 'M21 12a8 8 0 0 1-11.6 7.1L3 21l1.9-5.4A8 8 0 1 1 21 12z',
  wrench: 'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.4 2.4-2.6-.6-.6-2.6z',
  heart: 'M12 21s-8-5.3-8-11a4.5 4.5 0 0 1 8-2.8A4.5 4.5 0 0 1 20 10c0 5.7-8 11-8 11z',
  dollar: 'M12 2v20M17 6H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6', search: 'M11 19a8 8 0 1 1 0-16 8 8 0 0 1 0 16zM21 21l-4.3-4.3',
  info: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 11v5M12 8v.01', trash: 'M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13',
  eye: 'M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z',
  truck: 'M2 6h12v10H2zM14 9h4l3 3v4h-7M6 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM17 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4z',
  phone: 'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z',
  flag: 'M5 21V4h13l-3 4.5L18 13H5', shield: 'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z', building: 'M5 21V3h14v18M3 21h18M9 7h2M13 7h2M9 11h2M13 11h2M10 21v-5h4v5',
  store: 'M4 10v11h16V10M3 10l2-6h14l2 6zM9 21v-6h6v6', card: 'M3 5h18v14H3zM3 10h18M7 15h3', coins: 'M9 13a6 3 0 1 0 0-6 6 3 0 0 0 0 6zM3 10v5c0 1.7 2.7 3 6 3s6-1.3 6-3v-5M15 11c3.3 0 6 1.3 6 3v3c0 1.7-2.7 3-6 3',
  vault: 'M3 4h18v15H3zM6 19v2M18 19v2M12 15.5a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 7.5v8M8 11.5h8', shirt: 'M8 3L2 7l3 4 2-1v11h10V10l2 1 3-4-6-4a4 4 0 0 1-8 0z', dice: 'M4 4h16v16H4zM8.5 8.5h.01M15.5 8.5h.01M12 12h.01M8.5 15.5h.01M15.5 15.5h.01',
  gem: 'M6 4h12l4 6-10 11L2 10zM2 10h20M12 21L8 10l4-6 4 6z', bell: 'M6 16V10a6 6 0 0 1 12 0v6l2 2H4zM10 21h4', anchor: 'M12 8a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5zM12 8v13M8 12h8M4 14a8 7 0 0 0 16 0',
  fire: 'M12 3c1 4 6 6 6 11a6 6 0 0 1-12 0c0-2 1-4 2-5 .5 1.5 1 2 2 2 0-3 0-5 2-8z', note: 'M4 4h16v10l-6 6H4zM14 20v-6h6', glass: 'M4 4h16l-8 9zM12 13v8M8 21h8', cuffs: 'M7 19a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM17 19a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM8 11l2-5h4l2 5',
  drop: 'M12 3s7 7 7 12a7 7 0 0 1-14 0c0-5 7-12 7-12z', recycle: 'M4 12a8 8 0 0 1 14-5l2 2M20 4v5h-5M20 12a8 8 0 0 1-14 5l-2-2M4 20v-5h5', lift: 'M4 3h16v18H4zM12 3v18M7 11l1.5-2 1.5 2M14 13l1.5 2 1.5-2',
  way: 'M12 4l8 15-8-4-8 4z',
  arrow: 'M5 12h14M13 6l6 6-6 6', 'arrow-left': 'M19 12H5M11 6l-6 6 6 6', chev: 'M9 6l6 6-6 6', dot: 'M12 13a1 1 0 1 0 0-2 1 1 0 0 0 0 2z',
};
const ALIAS = { 'gas-pump': 'fuel', 'cart-shopping': 'cart', 'shopping-cart': 'cart', 'sack-dollar': 'dollar', 'money-bill': 'dollar', 'dollar-sign': 'dollar', 'money-bill-wave': 'dollar',
  'magnifying-glass': 'search', 'circle-info': 'info', 'door-open': 'door', 'door-closed': 'door', 'unlock-keyhole': 'unlock', 'lock-open': 'unlock', 'hand-holding': 'hand', 'hand-pointer': 'hand',
  'car-side': 'car', 'taxi': 'car', 'truck-pickup': 'truck', 'users': 'user', 'person': 'user', 'id-card': 'user', 'comment': 'comments', 'comment-dots': 'comments', 'toolbox': 'wrench', 'screwdriver-wrench': 'wrench',
  'flag-checkered': 'flag', 'shield-halved': 'shield', 'credit-card': 'card', 'warehouse': 'building', 'shop': 'store', 'diamond': 'gem', 'note-sticky': 'note', 'martini-glass': 'glass', 'handcuffs': 'cuffs',
  'fill-drip': 'drop', 'fill': 'drop', 'elevator': 'lift', 'comment-dollar': 'comments', 'file-invoice-dollar': 'dollar', 'people-arrows': 'user', 'person-walking-arrow-right': 'user', 'thumbs-up': 'hand',
  'box-open': 'box', 'boxes-stacked': 'box', 'suitcase': 'briefcase', 'phone-volume': 'phone', 'heart-pulse': 'heart', 'kit-medical': 'heart', 'right-long': 'arrow', 'arrow-right': 'arrow', 'circle-chevron-right': 'arrow' };
function iconName(s) {
  if (!s) return 'dot';
  const parts = String(s).toLowerCase().split(/\s+/).filter(x => x.startsWith('fa-') && !['fa-solid', 'fa-regular', 'fa-brands', 'fa-light', 'fa-fw'].includes(x)).map(x => x.slice(3));
  const n = parts.length ? parts[parts.length - 1] : String(s).toLowerCase();
  const k = ALIAS[n] || n;
  return P[k] ? k : 'dot';
}
const svg = (name, color, size) => {
  const s = document.createElementNS(NS, 'svg');
  for (const [k, v] of Object.entries({ viewBox: '0 0 24 24', width: size || 18, height: size || 18, fill: 'none', stroke: color || 'currentColor', 'stroke-width': 1.8, 'stroke-linecap': 'round', 'stroke-linejoin': 'round', 'aria-hidden': 'true' })) s.setAttribute(k, v);
  const p = document.createElementNS(NS, 'path'); p.setAttribute('d', P[name]); s.append(p); return s;
};
const post = (n, b) => fetch('https://' + GetParentResourceName() + '/' + n, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(b || {}) });
let focused = false;

// Markers on the targets around the player. 'marks' says which there are, 'pos' moves them (see client/indicators.lua).
let shown = [];
const div = cls => { const e = document.createElement('div'); e.className = cls; return e; };
function setMarks(items) {
  const old = new Map(shown.map(m => [m.id, m]));
  shown = items.map(it => {
    const m = old.get(it.id) || { id: it.id, el: div('mark'), arrow: div('way') };
    old.delete(it.id);
    m.el.classList.toggle('near', !!it.near); m.arrow.classList.toggle('near', !!it.near);
    const disc = div('disc'); disc.append(svg(iconName(it.icon), it.color, 15));
    const parts = [disc];
    if (it.near && it.label) { const t = div('tag'); t.textContent = it.label + (it.more > 0 ? '  +' + it.more : ''); parts.push(t); }
    m.el.replaceChildren(...parts);
    if (!m.el.isConnected) { m.el.classList.add('off'); m.arrow.classList.add('off'); m.arrow.append(svg('way', null, 20)); marks.append(m.el, m.arrow); }
    return m;
  });
  for (const m of old.values()) { m.el.remove(); m.arrow.remove(); }
}
function placeMarks(p) {
  const aimed = p[p.length - 1], w = window.innerWidth, h = window.innerHeight;
  if (p.length !== shown.length * 3 + 1) return; // sent for an older list
  shown.forEach((m, i) => {
    const kind = p[i * 3], a = p[i * 3 + 1], b = p[i * 3 + 2];
    m.el.classList.toggle('off', kind !== 1); m.arrow.classList.toggle('off', kind !== 2);
    m.el.classList.toggle('aimed', aimed === i + 1);
    if (kind === 1) m.el.style.transform = 'translate(' + (a * w).toFixed(1) + 'px,' + (b * h).toFixed(1) + 'px)';
    if (kind === 2) m.arrow.style.transform = 'rotate(' + a + 'deg) translateY(-90px)';
  });
}

window.addEventListener('message', e => {
  const d = e.data;
  if (d.action === 'show') {
    const c = d.dot || {};
    dot.style.width = dot.style.height = (c.size || 7) + 'px';
    dot.style.setProperty('--dot', c.color || '#fff'); dot.style.setProperty('--dot-on', c.activeColor || 'var(--ac)');
    root.classList.remove('hidden', 'focus'); focused = false; menu.replaceChildren(); setMarks([]); root.classList.remove('hit'); dot.classList.remove('hit');
  } else if (d.action === 'hide') {
    root.classList.add('hidden'); root.classList.remove('focus'); focused = false; menu.replaceChildren(); setMarks([]);
  } else if (d.action === 'focus') {
    focused = !!d.on; root.classList.toggle('focus', focused);
  } else if (d.action === 'marks') {
    setMarks(Array.isArray(d.items) ? d.items : []);
  } else if (d.action === 'pos') {
    if (Array.isArray(d.p)) placeMarks(d.p);
  } else if (d.action === 'update') {
    dot.classList.toggle('hit', !!d.hit); root.classList.toggle('hit', !!d.hit);
    menu.replaceChildren(...d.items.map((it, i) => {
      const row = document.createElement('div');
      row.className = 'opt'; row.setAttribute('role', 'menuitem');
      row.append(svg(iconName(it.icon), it.color), Object.assign(document.createElement('span'), { textContent: it.label }));
      if (it.menu) { const c = svg('chev', null, 14); c.classList.add('chev'); row.append(c); }
      row.addEventListener('click', () => { if (focused) post('select', { index: i + 1 }); });
      return row;
    }));
  }
});
document.addEventListener('keydown', e => { if (focused && e.key === 'Escape') post('close'); });
document.addEventListener('contextmenu', e => { e.preventDefault(); if (focused) post('close'); });
})();
