const Map<String, String> kCdIconViewBox = {
  'a-empty': '0 0 200 200',
  'a-plate': '0 0 240 90',
  'a-yape': '0 0 48 32',
  'a-visa': '0 0 48 32',
  'a-mark': '0 0 120 96',
  'a-map': '0 0 400 200',
  'a-card': '0 0 320 196',
  'a-ruta': '0 0 400 300',
};

const Map<String, String> kCdIconBody = {
  'i-search': '<circle cx="11" cy="11" r="7"/><path d="M16.5 16.5 21 21"/>',
  'i-bell':
      '<path d="M18 15.5V10a6 6 0 1 0-12 0v5.5L4.5 18h15L18 15.5Z"/><path d="M9.5 21h5"/>',
  'i-bag':
      '<path d="M5.5 8h13l1 12.5h-15L5.5 8Z"/><path d="M9 10V6.8a3 3 0 0 1 6 0V10"/>',
  'i-home': '<path d="M4 10.8 12 4l8 6.8V20h-5.5v-5.4h-5V20H4v-9.2Z"/>',
  'i-ticket':
      '<path d="M3.5 7.5h17v3.2a1.8 1.8 0 0 0 0 3.6v3.2h-17v-3.2a1.8 1.8 0 0 0 0-3.6V7.5Z"/><path d="M13.5 8.6v1.7m0 3.4v1.7"/>',
  'i-heart':
      '<path d="M12 20s-7.5-4.6-7.5-9.4A4.1 4.1 0 0 1 12 8a4.1 4.1 0 0 1 7.5 2.6C19.5 15.4 12 20 12 20Z"/>',
  'i-book': '<path d="M6.5 3.5h11v17l-5.5-4-5.5 4v-17Z"/>',
  'i-user':
      '<circle cx="12" cy="8.2" r="3.9"/><path d="M4.8 20.2a7.2 7.2 0 0 1 14.4 0"/>',
  'i-back': '<path d="M14.5 5 8 12l6.5 7"/>',
  'i-chev': '<path d="M9.5 5 16 12l-6.5 7"/>',
  'i-down': '<path d="M5 9.5 12 16l7-6.5"/>',
  'i-close': '<path d="M6 6 18 18M18 6 6 18"/>',
  'i-plus': '<path d="M12 5.5v13M5.5 12h13"/>',
  'i-minus': '<path d="M5.5 12h13"/>',
  'i-check': '<path d="m5 12.5 4.8 4.8L19 7.6"/>',
  'i-star':
      '<path d="m12 3.6 2.7 5.5 6 .9-4.3 4.2 1 6-5.4-2.8-5.4 2.8 1-6L3.3 10l6-.9L12 3.6Z" fill="currentColor" stroke="none"/>',
  'i-pin':
      '<path d="M12 21s6.5-6.1 6.5-10.6a6.5 6.5 0 0 0-13 0C5.5 14.9 12 21 12 21Z"/><circle cx="12" cy="10.2" r="2.4"/>',
  'i-grid':
      '<circle cx="7" cy="7" r="1.8" fill="currentColor" stroke="none"/><circle cx="12" cy="7" r="1.8" fill="currentColor" stroke="none"/><circle cx="17" cy="7" r="1.8" fill="currentColor" stroke="none"/><circle cx="7" cy="12" r="1.8" fill="currentColor" stroke="none"/><circle cx="12" cy="12" r="1.8" fill="currentColor" stroke="none"/><circle cx="17" cy="12" r="1.8" fill="currentColor" stroke="none"/><circle cx="7" cy="17" r="1.8" fill="currentColor" stroke="none"/><circle cx="12" cy="17" r="1.8" fill="currentColor" stroke="none"/><circle cx="17" cy="17" r="1.8" fill="currentColor" stroke="none"/>',
  'i-cow':
      '<path d="M4.4 9.3c0-1.9.6-3.4 1.5-3.4.8 0 1.3.7 1.6 1.7h9c.3-1 .8-1.7 1.6-1.7.9 0 1.5 1.5 1.5 3.4 0 1.4-.7 2.2-1.6 2.5-.2 3.3-2.6 5.8-5.9 5.8s-5.7-2.5-5.9-5.8C5.1 11.5 4.4 10.7 4.4 9.3Z"/><path d="M10 13.2h.01M14 13.2h.01" stroke-linecap="round" stroke-width="2.4"/>',
  'i-chick':
      '<path d="M15.6 4.5c2.3 0 4 1.9 4 4.3 0 4.6-3.6 10.7-8.4 10.7-3.4 0-6.2-2.6-6.2-6 0-3.7 2.9-6.3 6.3-6.3.8 0 1.5.1 2.1.4.4-1.8 1.2-3.1 2.2-3.1Z"/><path d="M9 12.4h.01" stroke-linecap="round" stroke-width="2.2"/>',
  'i-cheese':
      '<path d="M3.5 12.2 13.4 6a1 1 0 0 1 1.5.9v1.4c0 .6.5 1 1.1 1h3a1.5 1.5 0 0 1 1.5 1.5v6.7a1.5 1.5 0 0 1-1.5 1.5H5a1.5 1.5 0 0 1-1.5-1.5v-5.3Z"/><path d="M8.6 14.4h.01M13 13.2h.01M12.2 16.6h.01" stroke-linecap="round" stroke-width="2.2"/>',
  'i-leaf':
      '<path d="M19.5 4.5C10 4.5 4.5 8.8 4.5 14.5c0 2.8 1.8 5 4.4 5 6 0 10.6-6 10.6-15Z"/><path d="M15.5 8.5 6.5 20"/>',
  'i-bacon':
      '<path d="M3.5 7.5c3-2.4 5-.6 8 .4s5.5-1 9-2.4v6.3c-3.3 1.6-6 3.3-9 2.3s-5-2.5-8-.2V7.5Z"/><path d="M3.5 14.5c3-2.3 5-.4 8 .5s5.7-.9 9-2.3"/>',
  'i-egg':
      '<path d="M12 3.6c3.6 0 6.6 5 6.6 9.3A6.6 6.6 0 0 1 12 19.5a6.6 6.6 0 0 1-6.6-6.6c0-4.3 3-9.3 6.6-9.3Z"/><circle cx="12" cy="12.4" r="2.6"/>',
  'i-fire':
      '<path d="M12 3.5s4.6 3.6 4.6 7.6c0 1.3-.6 2.4-1.5 3 .2-1.9-.8-3.5-2.1-4.4.3 2.3-1.6 3.2-2.4 4.7-.5.9-.4 2.2.4 3-1.6-.4-3.2-2-3.2-4.4C7.8 8.3 12 7.6 12 3.5Z"/><path d="M8 13.5c-.4.9-.6 1.8-.6 2.6a4.6 4.6 0 0 0 9.2 0c0-.8-.2-1.7-.6-2.6"/>',
  'i-clock': '<circle cx="12" cy="12" r="8.2"/><path d="M12 7.4V12l3.1 2"/>',
  'i-card':
      '<rect x="2.8" y="5.5" width="18.4" height="13" rx="2.6"/><path d="M2.8 10h18.4"/>',
  'i-apple':
      '<path d="M16.3 12.6c0-2.3 1.9-3.4 2-3.5-1.1-1.6-2.8-1.8-3.4-1.8-1.4-.2-2.8.9-3.5.9s-1.8-.8-3-.8c-1.5 0-3 .9-3.8 2.3-1.6 2.8-.4 7 1.2 9.3.8 1.1 1.7 2.4 2.9 2.3 1.2 0 1.6-.7 3-.7s1.8.7 3 .7c1.3 0 2.1-1.1 2.8-2.3.9-1.3 1.3-2.6 1.3-2.7 0 0-2.5-1-2.5-3.7Z" fill="currentColor" stroke="none"/><path d="M14.2 5.8c.6-.8 1.1-1.9 1-3-.9 0-2.1.6-2.8 1.5-.6.7-1.1 1.9-1 3 1 .1 2.1-.6 2.8-1.5Z" fill="currentColor" stroke="none"/>',
  'i-truck':
      '<path d="M2.8 6.5h10.4v9.8H2.8V6.5Z"/><path d="M13.2 10h3.4l3.6 3.3v3h-7V10Z"/><circle cx="7" cy="18.4" r="1.9"/><circle cx="17" cy="18.4" r="1.9"/>',
  'i-tag':
      '<path d="M11.4 3.5H20v8.6l-8.9 8.9-8.6-8.6 8.9-8.9Z"/><circle cx="16" cy="8" r="1.6"/>',
  'i-logout':
      '<path d="M14 7.5V5.2H4.5v13.6H14V16.5"/><path d="M10 12h9.5m0 0-3-3m3 3-3 3"/>',
  'i-edit': '<path d="M16.5 4.5 19.5 7.5 9 18H6v-3L16.5 4.5Z"/>',
  'i-repeat':
      '<path d="M4.5 11a7.5 7.5 0 0 1 12.8-5.3M19.5 13a7.5 7.5 0 0 1-12.8 5.3"/><path d="M17.5 2.6v3.4h-3.4M6.5 21.4V18H9.9"/>',
  'i-grill':
      '<path d="M3.5 6.5h17a8.5 8.5 0 0 1-17 0Z"/><path d="M8.5 14.5 7 21M15.5 14.5 17 21M12 15v6"/>',
  'i-moto':
      '<circle cx="5.4" cy="17" r="3.1"/><circle cx="18.6" cy="17" r="3.1"/><path d="M8.5 17h6.6l-3-7h4.4"/><path d="M12.1 10 9.6 6.8H6.8"/>',
  'a-empty':
      '<ellipse cx="100" cy="168" rx="62" ry="9" fill="#1C1819"/><path d="M52 66h96l-9 92a12 12 0 0 1-12 11H73a12 12 0 0 1-12-11L52 66Z" fill="#1A1718" stroke="#2D2829" stroke-width="3"/><path d="M78 70V50a22 22 0 0 1 44 0v20" fill="none" stroke="#2D2829" stroke-width="3" stroke-linecap="round"/><path d="M84 110h32M84 130h22" stroke="#312B2C" stroke-width="5" stroke-linecap="round"/>',
  'a-plate':
      '<ellipse cx="120" cy="52" rx="110" ry="30" fill="#F1F1F1"/><ellipse cx="120" cy="46" rx="110" ry="30" fill="#FBFBFB"/><ellipse cx="120" cy="46" rx="84" ry="21" fill="#F3F3F3"/>',
  'a-yape':
      '<rect width="48" height="32" rx="7" fill="#742384"/><path d="M14 10.5l5.2 7.1V22h3.3v-4.4l5.2-7.1h-3.8l-3 4.5-3-4.5H14Z" fill="#fff"/><circle cx="33.5" cy="14" r="2.4" fill="#fff"/><path d="M30.4 21.6c0-1.7 1.4-3 3.1-3s3.1 1.3 3.1 3v1.1h-6.2v-1.1Z" fill="#fff"/>',
  'a-visa':
      '<rect width="48" height="32" rx="7" fill="#1A1F71"/><path d="M20.3 20.9h-2.6l1.6-9.8h2.6l-1.6 9.8Zm9.4-9.6c-.5-.2-1.3-.4-2.3-.4-2.6 0-4.4 1.3-4.4 3.2 0 1.4 1.3 2.2 2.3 2.6 1 .5 1.4.8 1.4 1.2 0 .6-.8.9-1.5.9-1 0-1.6-.1-2.4-.5l-.3-.2-.4 2.2c.6.3 1.7.5 2.8.5 2.8 0 4.6-1.3 4.6-3.3 0-1.1-.7-2-2.2-2.7-.9-.4-1.5-.7-1.5-1.2 0-.4.5-.8 1.5-.8.9 0 1.5.2 2 .4l.2.1.4-2Zm6.7-.2h-2c-.6 0-1.1.2-1.4.8l-3.9 9h2.8l.6-1.5h3.4l.3 1.5h2.5l-2.3-9.8Zm-3.2 6.3 1.1-2.8.4 2.8h-1.5Zm-18.6-6.3-2.6 6.7-.3-1.4c-.5-1.6-2-3.4-3.6-4.3l2.4 8.8h2.8l4.2-9.8h-2.9Z" fill="#fff"/>',
  'a-mark':
      '<path d="M22 62h76" stroke="currentColor" stroke-width="7" stroke-linecap="round" fill="none"/><path d="M26 58a34 34 0 0 1 68 0Z" fill="currentColor" stroke="none"/><circle cx="60" cy="18" r="6" fill="currentColor" stroke="none"/><path d="M8 74h40M20 86h34M2 50h14" stroke="currentColor" stroke-width="6" stroke-linecap="round" fill="none" opacity=".85"/>',
  'a-map':
      '<rect width="400" height="200" fill="#15191C"/><path d="M0 64h400M0 138h400M86 0v200M248 0v200" stroke="#1E2429" stroke-width="13"/><path d="M0 102h400M168 0v200M330 0v200" stroke="#1B2126" stroke-width="7"/><rect x="96" y="12" width="62" height="42" rx="5" fill="#1C2A22"/><rect x="268" y="150" width="52" height="38" rx="5" fill="#1C2A22"/><rect x="12" y="150" width="60" height="38" rx="5" fill="#1A2025"/><rect x="262" y="12" width="56" height="42" rx="5" fill="#1A2025"/><path d="M40 180 L40 102 L168 102 L168 64 L300 64" fill="none" stroke="#F2532B" stroke-width="5" stroke-linecap="round" stroke-dasharray="1 14" opacity=".9"/>',
  'a-card':
      '<rect width="320" height="196" rx="22" fill="#1E1A1B"/><path d="M0 150c90-26 170 10 320-34v58a22 22 0 0 1-22 22H22A22 22 0 0 1 0 174Z" fill="#F2532B" opacity=".16"/><circle cx="268" cy="44" r="22" fill="#F2532B" opacity=".85"/><circle cx="292" cy="44" r="22" fill="#FFB06A" opacity=".55"/><rect x="28" y="62" width="44" height="32" rx="6" fill="#4A403A"/><path d="M38 70h24M38 78h24M38 86h14" stroke="#776A61" stroke-width="2.4" stroke-linecap="round"/>',
  'a-ruta':
      '<rect width="400" height="300" fill="#15191C"/><path d="M0 78h400M0 176h400M0 252h400M72 0v300M206 0v300M322 0v300" stroke="#1E2429" stroke-width="14"/><path d="M0 126h400M138 0v300M268 0v300" stroke="#1B2126" stroke-width="7"/><rect x="84" y="14" width="42" height="50" rx="6" fill="#1C2A22"/><rect x="220" y="190" width="88" height="48" rx="6" fill="#1C2A22"/><rect x="12" y="190" width="46" height="48" rx="6" fill="#1A2025"/><rect x="336" y="92" width="52" height="70" rx="6" fill="#1A2025"/>',
};
