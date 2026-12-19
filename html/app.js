(() => {
'use strict';
const root = document.getElementById('root'), dot = document.getElementById('dot'), menu = document.getElementById('menu');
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
  arrow: 'M5 12h14M13 6l6 6-6 6', 'arrow-left': 'M19 12H5M11 6l-6 6 6 6', chev: 'M9 6l6 6-6 6', dot: 'M12 13a1 1 0 1 0 0-2 1 1 0 0 0 0 2z',
};
const ALIAS = { 'gas-pump': 'fuel', 'cart-shopping': 'cart', 'shopping-cart': 'cart', 'sack-dollar': 'dollar', 'money-bill': 'dollar', 'dollar-sign': 'dollar', 'money-bill-wave': 'dollar',
  'magnifying-glass': 'search', 'circle-info': 'info', 'door-open': 'door', 'door-closed': 'door', 'unlock-keyhole': 'unlock', 'lock-open': 'unlock', 'hand-holding': 'hand', 'hand-pointer': 'hand',
  'car-side': 'car', 'taxi': 'car', 'truck-pickup': 'truck', 'users': 'user', 'person': 'user', 'id-card': 'user', 'comment': 'comments', 'comment-dots': 'comments', 'toolbox': 'wrench', 'screwdriver-wrench': 'wrench',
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

window.addEventListener('message', e => {
  const d = e.data;
  if (d.action === 'show') {
    const c = d.dot || {};
    dot.style.width = dot.style.height = (c.size || 7) + 'px';
    root.classList.remove('hidden', 'focus'); focused = false; menu.replaceChildren(); dot.classList.remove('hit');
  } else if (d.action === 'hide') {
    root.classList.add('hidden'); root.classList.remove('focus'); focused = false; menu.replaceChildren();
  } else if (d.action === 'focus') {
    focused = !!d.on; root.classList.toggle('focus', focused);
  } else if (d.action === 'update') {
    dot.classList.toggle('hit', !!d.hit);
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
