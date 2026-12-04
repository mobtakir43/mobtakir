// Visual test harness for the certificate generator.
// Renders the certificate to a PNG using node-canvas (same 2D API as the browser),
// so we can inspect layout/overlap without a real browser.
const { createCanvas, loadImage } = require('canvas');
const fs = require('fs');
const path = require('path');

// Patch global Image to node-canvas Image
global.Image = loadImage;
global.document = {
  createElement: (tag) => {
    if (tag === 'canvas') {
      const c = createCanvas(100, 100);
      return c;
    }
    return {};
  },
};

// Inline port of the QR generator (CommonJS) to avoid TS import resolution.
// We'll require the compiled approach by transpiling on the fly.
const ts = require('child_process').execSync('npx -y esbuild src/lib/qr.ts --bundle --format=cjs --platform=node --outfile=/tmp/qr.cjs 2>&1', { encoding: 'utf8' });
const qr = require('/tmp/qr.cjs');

const NAVY = '#0b2545';
const NAVY_SOFT = '#1a3a5c';
const GOLD = '#c9a227';
const GOLD_DARK = '#a8841a';
const GOLD_LIGHT = '#e6c860';
const IVORY = '#fbf8f0';
const IVORY_DEEP = '#f3edd9';
const INK = '#1c2536';
const INK_SOFT = '#4a5868';
const LINE = '#d8cba0';

function formatArabicDate(isoDate) {
  const date = new Date(isoDate);
  const months = ['جانفي','فيفري','مارس','أفريل','ماي','جوان','جويلية','أوت','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
  return `${date.getDate()} ${months[date.getMonth()]} ${date.getFullYear()}`;
}

function fitFont(ctx, text, maxWidth, startSize, minSize, weight, family) {
  let size = startSize;
  while (size > minSize) {
    ctx.font = `${weight} ${size}px ${family}`;
    if (ctx.measureText(text).width <= maxWidth) return size;
    size -= 0.5;
  }
  return minSize;
}
function drawFitCenter(ctx, text, cx, y, maxWidth, startSize, minSize, weight, family, fill) {
  const size = fitFont(ctx, text, maxWidth, startSize, minSize, weight, family);
  ctx.font = `${weight} ${size}px ${family}`;
  ctx.fillStyle = fill;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'alphabetic';
  ctx.fillText(text, cx, y);
  return size;
}
function drawQR(ctx, matrix, x, y, size) {
  const n = matrix.length;
  const cell = size / n;
  ctx.fillStyle = '#ffffff';
  ctx.fillRect(x - 2, y - 2, size + 4, size + 4);
  ctx.fillStyle = NAVY;
  for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) if (matrix[r][c]) ctx.fillRect(x + c*cell, y + r*cell, cell+0.5, cell+0.5);
}
function cornerOrnament(ctx, x, y, size, flipX, flipY) {
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(flipX ? -1 : 1, flipY ? -1 : 1);
  ctx.strokeStyle = GOLD;
  ctx.lineWidth = 1.2;
  ctx.beginPath();
  ctx.moveTo(0, size); ctx.lineTo(0, 4);
  ctx.quadraticCurveTo(0, 0, 4, 0); ctx.lineTo(size, 0);
  ctx.stroke();
  ctx.fillStyle = GOLD_DARK;
  ctx.beginPath(); ctx.arc(3, 3, 1.4, 0, Math.PI*2); ctx.fill();
  ctx.restore();
}

async function render(cert, logoPath, outPng) {
  const scale = 4;
  const W = 297, H = 210;
  const canvas = createCanvas(W*scale, H*scale);
  const ctx = canvas.getContext('2d');
  ctx.scale(scale, scale);
  ctx.direction = 'rtl';

  ctx.fillStyle = IVORY; ctx.fillRect(0,0,W,H);
  const vg = ctx.createRadialGradient(W/2,H/2,80,W/2,H/2,W*0.62);
  vg.addColorStop(0,'rgba(255,255,255,0)'); vg.addColorStop(1,'rgba(180,160,110,0.07)');
  ctx.fillStyle = vg; ctx.fillRect(0,0,W,H);
  ctx.strokeStyle = 'rgba(201,162,39,0.05)'; ctx.lineWidth = 0.4;
  for (let i=24;i<W-24;i+=18){ ctx.beginPath(); ctx.moveTo(i,22); ctx.lineTo(i,H-22); ctx.stroke(); }

  ctx.strokeStyle = GOLD; ctx.lineWidth = 2.4; ctx.strokeRect(7,7,W-14,H-14);
  ctx.strokeStyle = GOLD_DARK; ctx.lineWidth = 0.6; ctx.strokeRect(10,10,W-20,H-20);
  ctx.strokeStyle = NAVY; ctx.lineWidth = 1.1; ctx.strokeRect(16,16,W-32,H-32);
  ctx.strokeStyle = GOLD_LIGHT; ctx.lineWidth = 0.4; ctx.strokeRect(19,19,W-38,H-38);

  cornerOrnament(ctx,14,14,16,false,false);
  cornerOrnament(ctx,W-14,14,16,true,false);
  cornerOrnament(ctx,14,H-14,16,false,true);
  cornerOrnament(ctx,W-14,H-14,16,true,true);

  ctx.globalAlpha = 0.05;
  try { const wm = await loadImage(logoPath); const s=95; ctx.drawImage(wm, W/2-s/2, H/2-s/2-4, s, s); } catch(e){ console.log('wm fail', e.message); }
  ctx.globalAlpha = 1;

  const left=34, right=W-34, contentW=right-left, cx=W/2;

  let logoH=0;
  try {
    const logo = await loadImage(logoPath);
    const lw=30, lh=30, ly=23;
    ctx.save();
    ctx.beginPath(); ctx.arc(cx, ly+lh/2, lw/2+3, 0, Math.PI*2); ctx.strokeStyle=GOLD; ctx.lineWidth=1; ctx.stroke();
    ctx.beginPath(); ctx.arc(cx, ly+lh/2, lw/2+1.4, 0, Math.PI*2); ctx.strokeStyle=GOLD_LIGHT; ctx.lineWidth=0.5; ctx.stroke();
    ctx.restore();
    ctx.drawImage(logo, cx-lw/2, ly, lw, lh);
  } catch(e){ console.log('logo fail', e.message); }

  ctx.fillStyle = NAVY_SOFT; ctx.font='600 9px "Arial","DejaVu Sans",sans-serif'; ctx.textAlign='center'; ctx.textBaseline='alphabetic';
  ctx.fillText('ديوان مؤسسات الشباب — ولاية ميلة', cx, 61);
  ctx.fillStyle = INK_SOFT; ctx.font='8px "Arial","DejaVu Sans",sans-serif';
  ctx.fillText('منصة مُبْتَكِر للتعلم والإبداع', cx, 69);

  const titleY=84;
  ctx.strokeStyle=GOLD; ctx.lineWidth=0.8; ctx.beginPath(); ctx.moveTo(cx-28,titleY-9); ctx.lineTo(cx+28,titleY-9); ctx.stroke();
  drawFitCenter(ctx,'شهادة إتمام مسار تدريبي',cx,titleY,contentW-24,15.3,11,'700','Arial',NAVY);
  ctx.strokeStyle=GOLD; ctx.lineWidth=0.8; ctx.beginPath(); ctx.moveTo(cx-28,titleY+6); ctx.lineTo(cx+28,titleY+6); ctx.stroke();

  ctx.fillStyle=INK_SOFT; ctx.font='12px "Arial","DejaVu Sans",sans-serif'; ctx.textAlign='center';
  ctx.font='8.5px "Arial","DejaVu Sans",sans-serif'; ctx.fillText('تشهد منصة مُبْتَكِر بأن', cx, 95);

  const nameY=108;
  const nameSize=drawFitCenter(ctx, cert.recipientName, cx, nameY, contentW-32, 15.3, 8.5, '700', 'Arial', NAVY);
  ctx.font=`700 ${nameSize}px Arial`;
  const nameW=Math.min(ctx.measureText(cert.recipientName).width+24, contentW-40);
  ctx.strokeStyle=GOLD; ctx.lineWidth=1; ctx.beginPath(); ctx.moveTo(cx-nameW/2,nameY+5); ctx.lineTo(cx+nameW/2,nameY+5); ctx.stroke();
  ctx.fillStyle=GOLD_DARK; ctx.beginPath(); ctx.moveTo(cx,nameY+3); ctx.lineTo(cx+2.4,nameY+5); ctx.lineTo(cx,nameY+7); ctx.lineTo(cx-2.4,nameY+5); ctx.closePath(); ctx.fill();

  ctx.fillStyle=INK_SOFT; ctx.font='12px "Arial","DejaVu Sans",sans-serif'; ctx.textAlign='center';
  ctx.font='9px "Arial","DejaVu Sans",sans-serif'; ctx.fillText('قد أتمّ بنجاح جميع متطلبات المسار التدريبي', cx, 124);

  drawFitCenter(ctx, `«${cert.trackTitle}»`, cx, 138, contentW-36, 9, 6, '700', 'Arial', NAVY_SOFT);

  const meta=cert.completionMetadata;
  const statsText=`${meta.lessons_completed} دروس مكتملة   ·   ${meta.quizzes_passed} اختبارات مجتازة`;
  ctx.fillStyle=NAVY_SOFT; ctx.font='7.5px "Arial","DejaVu Sans",sans-serif'; ctx.textAlign='center';
  ctx.fillText(statsText, cx, 150);

  const baseY=182;
  const sigCx=cx;
  ctx.save(); ctx.translate(sigCx, baseY-17); ctx.rotate(-0.08);
  ctx.font='italic 700 16.2px "Georgia","Times New Roman",serif'; ctx.fillStyle=NAVY; ctx.textAlign='center';
  ctx.fillText('A.Z', 0, 0); ctx.restore();
  ctx.strokeStyle=NAVY_SOFT; ctx.lineWidth=0.7; ctx.beginPath(); ctx.moveTo(sigCx-20,baseY-11); ctx.lineTo(sigCx+20,baseY-11); ctx.stroke();
  ctx.fillStyle=NAVY; ctx.font='700 11px "Arial","DejaVu Sans",sans-serif'; ctx.textAlign='center';
  ctx.font='700 8.5px "Arial","DejaVu Sans",sans-serif'; ctx.fillText('أهراو زياد', sigCx, baseY-3);
  ctx.fillStyle=INK_SOFT; ctx.font='italic 7.5px "Arial","DejaVu Sans",sans-serif';
  ctx.fillText('مدرّب — منصة مُبْتَكِر', sigCx, baseY+2);

  const dateX=right;
  ctx.textAlign='right'; ctx.fillStyle=INK_SOFT; ctx.font='8px "Arial","DejaVu Sans",sans-serif';
  ctx.fillText('تاريخ الإصدار', dateX, baseY-14);
  ctx.fillStyle=NAVY; ctx.font='700 12px "Arial","DejaVu Sans",sans-serif';
  ctx.fillText(formatArabicDate(cert.issuedAt), dateX, baseY-3);

  const qrSize=18, qrX=left, qrY=baseY-18;
  let qrMatrix=null;
  try { qrMatrix = qr.generateQR(cert.verificationToken, 'M'); } catch(e){ console.log('qr fail', e.message); }
  if (qrMatrix) drawQR(ctx, qrMatrix, qrX, qrY, qrSize);
  ctx.textAlign='left'; ctx.fillStyle=INK_SOFT; ctx.font='8px "Arial","DejaVu Sans",sans-serif';
  ctx.fillText('رقم الشهادة', qrX+qrSize+6, baseY-12);
  ctx.fillStyle=NAVY; ctx.font='700 7px "Arial","DejaVu Sans",sans-serif';
  const certificateNumberLines = cert.certificateNumber.match(/.{1,14}/g) || [cert.certificateNumber];
  certificateNumberLines.slice(0, 2).forEach((line, index) => ctx.fillText(line, qrX+qrSize+6, baseY-2+index*7));

  ctx.fillStyle=INK_SOFT; ctx.font='7px "Arial","DejaVu Sans",sans-serif'; ctx.textAlign='center';
  ctx.fillText('يمكن التحقق من صحة هذه الشهادة عبر رمز التحقق أو رقم الشهادة في منصة مُبْتَكِر', cx, 188);

  fs.writeFileSync(outPng, canvas.toBuffer('image/png'));
  console.log('Wrote', outPng, canvas.width+'x'+canvas.height);
}

const logo = fs.readFileSync(path.join(__dirname, '../public/mb.png'));
const cases = [
  { name: 'normal', cert: { certificateNumber:'MBT-2026-0001', recipientName:'يونس بن علي', trackTitle:'مقدمة في الذكاء الاصطناعي', issuedAt:'2026-10-19', verificationToken:'vk7Q2mZ9pR4sT8wX1aBc3dEf5gHi7jKl', completionMetadata:{lessons_total:8,lessons_completed:8,quizzes_total:6,quizzes_passed:6} } },
  { name: 'long-name', cert: { certificateNumber:'MBT-2026-0002', recipientName:'عبد الرحمن بن محمد بن عمر الإدريسي الحسني', trackTitle:'ريادة الأعمال والمشاريع المبتكرة', issuedAt:'2026-10-19', verificationToken:'ab12cd34ef56gh78ij90kl12mn34op56qr78st90uv12wx34yz', completionMetadata:{lessons_total:8,lessons_completed:8,quizzes_total:6,quizzes_passed:6} } },
  { name: 'long-track', cert: { certificateNumber:'MBT-2026-0003', recipientName:'ليلى', trackTitle:'القيادة وتطوير الذات وإدارة الفريق وبناء المهارات القيادية للشباب', issuedAt:'2026-10-19', verificationToken:'t1k2en3', completionMetadata:{lessons_total:7,lessons_completed:7,quizzes_total:5,quizzes_passed:5} } },
];

(async () => {
  for (const c of cases) {
    await render(c.cert, logo, `/tmp/cert-${c.name}.png`);
  }
})();
