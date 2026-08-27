// Copia fatt.html (fonte da verdade) para site-public/index.html (publish dir do Netlify).
// site-public/config.js NÃO é tocado por este script — é gerenciado à parte.
const fs = require('fs');
const path = require('path');

const src = path.join(__dirname, '..', 'fatt.html');
const dest = path.join(__dirname, '..', 'site-public', 'index.html');

fs.copyFileSync(src, dest);
console.log('site-public/index.html atualizado a partir de fatt.html');
