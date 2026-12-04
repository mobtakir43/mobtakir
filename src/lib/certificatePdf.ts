import { jsPDF } from 'jspdf';
import { generateQR } from '@/lib/qr';

export type CertificateData = {
  certificateNumber: string;
  recipientName: string;
  trackTitle: string;
  issuedAt: string;
  verificationToken: string;
  completionMetadata: {
    lessons_total: number;
    lessons_completed: number;
    quizzes_total: number;
    quizzes_passed: number;
  };
};

// Brand palette
const NAVY = '#0b2545';
const NAVY_SOFT = '#1a3a5c';
const GOLD = '#c9a227';
const GOLD_DARK = '#a8841a';
const GOLD_LIGHT = '#e6c860';
const IVORY = '#fbf8f0';
const INK_SOFT = '#4a5868';

function formatArabicDate(isoDate: string): string {
  const date = new Date(isoDate);
  const months = [
    'جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان',
    'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  return `${date.getDate()} ${months[date.getMonth()]} ${date.getFullYear()}`;
}

function splitCertificateNumber(value: string, maxChars = 14): string[] {
  const parts = value.split('-');
  const lines: string[] = [];
  let line = '';
  for (const part of parts) {
    const candidate = line ? `${line}-${part}` : part;
    if (line && candidate.length > maxChars) {
      lines.push(line);
      line = part;
    } else {
      line = candidate;
    }
  }
  if (line) lines.push(line);
  return lines.length ? lines : [value];
}

function loadImage(src: string): Promise<HTMLImageElement> {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.onload = () => resolve(img);
    img.onerror = reject;
    img.src = src;
  });
}

/**
 * Pick the largest font size (in px) at which `text` fits within `maxWidth`
 * when drawn with the given canvas font family/weight.
 */
function fitFont(
  ctx: CanvasRenderingContext2D,
  text: string,
  maxWidth: number,
  startSize: number,
  minSize: number,
  weight: string,
  family: string
): number {
  let size = startSize;
  while (size > minSize) {
    ctx.font = `${weight} ${size}px ${family}`;
    if (ctx.measureText(text).width <= maxWidth) return size;
    size -= 0.5;
  }
  return minSize;
}

/** Draw a centered line of text, auto-fit to maxWidth. Returns the used font size. */
function drawFitCenter(
  ctx: CanvasRenderingContext2D,
  text: string,
  cx: number,
  y: number,
  maxWidth: number,
  startSize: number,
  minSize: number,
  weight: string,
  family: string,
  fill: string
): number {
  const size = fitFont(ctx, text, maxWidth, startSize, minSize, weight, family);
  ctx.font = `${weight} ${size}px ${family}`;
  ctx.fillStyle = fill;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'alphabetic';
  ctx.fillText(text, cx, y);
  return size;
}

/** Draw the QR matrix as dark modules on a white rounded square. */
function drawQR(ctx: CanvasRenderingContext2D, matrix: number[][], x: number, y: number, size: number) {
  const n = matrix.length;
  const cell = size / n;
  // Quiet zone background
  ctx.fillStyle = '#ffffff';
  ctx.fillRect(x - 2, y - 2, size + 4, size + 4);
  ctx.fillStyle = NAVY;
  for (let r = 0; r < n; r++) {
    for (let c = 0; c < n; c++) {
      if (matrix[r][c]) {
        ctx.fillRect(x + c * cell, y + r * cell, cell + 0.5, cell + 0.5);
      }
    }
  }
}

/** Ornamental corner flourish. */
function cornerOrnament(ctx: CanvasRenderingContext2D, x: number, y: number, size: number, flipX: boolean, flipY: boolean) {
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(flipX ? -1 : 1, flipY ? -1 : 1);
  ctx.strokeStyle = GOLD;
  ctx.lineWidth = 1.2;
  ctx.beginPath();
  ctx.moveTo(0, size);
  ctx.lineTo(0, 4);
  ctx.quadraticCurveTo(0, 0, 4, 0);
  ctx.lineTo(size, 0);
  ctx.stroke();
  // small dot
  ctx.fillStyle = GOLD_DARK;
  ctx.beginPath();
  ctx.arc(3, 3, 1.4, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
}

/**
 * Generate a certificate PDF (A4 landscape) with Arabic RTL text.
 * The certificate is rendered on a high-resolution canvas (preserving Arabic
 * shaping/ligatures) and embedded as a print-quality image in the PDF.
 */
export async function generateCertificatePDF(
  cert: CertificateData,
  logoDataUrl: string
): Promise<Blob> {
  const canvas = document.createElement('canvas');
  const scale = 4; // high DPI for crisp print
  const W = 297;
  const H = 210;
  canvas.width = W * scale;
  canvas.height = H * scale;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('Canvas context unavailable');
  ctx.scale(scale, scale);
  ctx.direction = 'rtl';

  // ---- Background: ivory with a soft radial vignette ----
  ctx.fillStyle = IVORY;
  ctx.fillRect(0, 0, W, H);
  const vignette = ctx.createRadialGradient(W / 2, H / 2, 80, W / 2, H / 2, W * 0.62);
  vignette.addColorStop(0, 'rgba(255,255,255,0)');
  vignette.addColorStop(1, 'rgba(180,160,110,0.07)');
  ctx.fillStyle = vignette;
  ctx.fillRect(0, 0, W, H);

  // Subtle geometric lattice (very faint)
  ctx.strokeStyle = 'rgba(201,162,39,0.05)';
  ctx.lineWidth = 0.4;
  for (let i = 24; i < W - 24; i += 18) {
    ctx.beginPath();
    ctx.moveTo(i, 22);
    ctx.lineTo(i, H - 22);
    ctx.stroke();
  }

  // ---- Outer gold border (double) ----
  ctx.strokeStyle = GOLD;
  ctx.lineWidth = 2.4;
  ctx.strokeRect(7, 7, W - 14, H - 14);
  ctx.strokeStyle = GOLD_DARK;
  ctx.lineWidth = 0.6;
  ctx.strokeRect(10, 10, W - 20, H - 20);

  // ---- Inner navy border ----
  const innerPad = 16;
  ctx.strokeStyle = NAVY;
  ctx.lineWidth = 1.1;
  ctx.strokeRect(innerPad, innerPad, W - innerPad * 2, H - innerPad * 2);
  // hairline inner accent
  ctx.strokeStyle = GOLD_LIGHT;
  ctx.lineWidth = 0.4;
  ctx.strokeRect(innerPad + 3, innerPad + 3, W - (innerPad + 3) * 2, H - (innerPad + 3) * 2);

  // ---- Corner ornaments ----
  cornerOrnament(ctx, 14, 14, 16, false, false);
  cornerOrnament(ctx, W - 14, 14, 16, true, false);
  cornerOrnament(ctx, 14, H - 14, 16, false, true);
  cornerOrnament(ctx, W - 14, H - 14, 16, true, true);

  // ---- Faint center watermark logo ----
  ctx.globalAlpha = 0.05;
  try {
    const wm = await loadImage(logoDataUrl);
    const wmSize = 95;
    ctx.drawImage(wm, W / 2 - wmSize / 2, H / 2 - wmSize / 2 - 4, wmSize, wmSize);
  } catch { /* skip */ }
  ctx.globalAlpha = 1;

  // ---- Content area bounds ----
  const left = 34;
  const right = W - 34;
  const contentW = right - left;
  const cx = W / 2;

  // ---- Logo (centered, top) ----
  let logoH = 0;
  try {
    const logo = await loadImage(logoDataUrl);
    const logoW = 30;
    logoH = 30;
    // keep aspect ratio (square logo expected); draw within a subtle gold ring
    const lx = cx - logoW / 2;
    const ly = 23;
    ctx.save();
    ctx.beginPath();
    ctx.arc(cx, ly + logoH / 2, logoW / 2 + 3, 0, Math.PI * 2);
    ctx.strokeStyle = GOLD;
    ctx.lineWidth = 1;
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx, ly + logoH / 2, logoW / 2 + 1.4, 0, Math.PI * 2);
    ctx.strokeStyle = GOLD_LIGHT;
    ctx.lineWidth = 0.5;
    ctx.stroke();
    ctx.restore();
    ctx.drawImage(logo, lx, ly, logoW, logoH);
  } catch { /* skip */ }

  // ---- Organization line (just under logo) ----
  ctx.fillStyle = NAVY_SOFT;
  ctx.font = '600 9px "Arial", sans-serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'alphabetic';
  ctx.fillText('ديوان مؤسسات الشباب — ولاية ميلة', cx, 61);
  ctx.fillStyle = INK_SOFT;
  ctx.font = '8px "Arial", sans-serif';
  ctx.fillText('منصة مُبْتَكِر للتعلم والإبداع', cx, 69);

  // ---- Title ----
  const titleY = 84;
  // gold divider above title
  ctx.strokeStyle = GOLD;
  ctx.lineWidth = 0.8;
  ctx.beginPath();
  ctx.moveTo(cx - 28, titleY - 9);
  ctx.lineTo(cx + 28, titleY - 9);
  ctx.stroke();
  drawFitCenter(ctx, 'شهادة إتمام مسار تدريبي', cx, titleY, contentW - 24, 15.3, 11, '700', 'Arial', NAVY);
  // gold divider below title
  ctx.strokeStyle = GOLD;
  ctx.lineWidth = 0.8;
  ctx.beginPath();
  ctx.moveTo(cx - 28, titleY + 6);
  ctx.lineTo(cx + 28, titleY + 6);
  ctx.stroke();

  // ---- Intro phrase ----
  ctx.fillStyle = INK_SOFT;
  ctx.font = '12px "Arial", sans-serif';
  ctx.textAlign = 'center';
  ctx.font = '8.5px "Arial", sans-serif';
  ctx.fillText('تشهد منصة مُبْتَكِر بأن', cx, 95);

  // ---- Recipient name (auto-fit, large) ----
  const nameY = 108;
  const nameSize = drawFitCenter(ctx, cert.recipientName, cx, nameY, contentW - 32, 15.3, 8.5, '700', 'Arial', NAVY);
  // under-name gold rule (width follows the text, capped)
  ctx.font = `700 ${nameSize}px Arial`;
  const nameW = Math.min(ctx.measureText(cert.recipientName).width + 24, contentW - 40);
  ctx.strokeStyle = GOLD;
  ctx.lineWidth = 1;
  ctx.beginPath();
  ctx.moveTo(cx - nameW / 2, nameY + 5);
  ctx.lineTo(cx + nameW / 2, nameY + 5);
  ctx.stroke();
  // small gold diamond centered on the rule
  ctx.fillStyle = GOLD_DARK;
  ctx.beginPath();
  ctx.moveTo(cx, nameY + 3);
  ctx.lineTo(cx + 2.4, nameY + 5);
  ctx.lineTo(cx, nameY + 7);
  ctx.lineTo(cx - 2.4, nameY + 5);
  ctx.closePath();
  ctx.fill();

  // ---- Completion phrase ----
  ctx.fillStyle = INK_SOFT;
  ctx.font = '12px "Arial", sans-serif';
  ctx.textAlign = 'center';
  ctx.font = '10px "Arial", sans-serif';
  ctx.fillText('قد أتمّ بنجاح جميع متطلبات المسار التدريبي', cx, 124);

  // ---- Track title (auto-fit) ----
  drawFitCenter(ctx, `«${cert.trackTitle}»`, cx, 138, contentW - 36, 9, 6, '700', 'Arial', NAVY_SOFT);

  // ---- Completion stats (centered pill) ----
  const meta = cert.completionMetadata;
  const statsText = `${meta.lessons_completed} دروس مكتملة   ·   ${meta.quizzes_passed} اختبارات مجتازة`;
  ctx.fillStyle = NAVY_SOFT;
  ctx.font = '7.5px "Arial", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText(statsText, cx, 150);

  // ============================
  // BOTTOM ROW: date | signature | number+QR
  // ============================
  const baseY = 182;

  // --- Center: signature ---
  const sigCx = cx;
  // "A.Z" stylized signature
  ctx.save();
  ctx.translate(sigCx, baseY - 17);
  ctx.rotate(-0.08);
  ctx.font = 'italic 700 16.2px "Georgia", "Times New Roman", serif';
  ctx.fillStyle = NAVY;
  ctx.textAlign = 'center';
  ctx.fillText('A.Z', 0, 0);
  ctx.restore();
  // signature underline
  ctx.strokeStyle = NAVY_SOFT;
  ctx.lineWidth = 0.7;
  ctx.beginPath();
  ctx.moveTo(sigCx - 20, baseY - 11);
  ctx.lineTo(sigCx + 20, baseY - 11);
  ctx.stroke();
  // trainer name
  ctx.fillStyle = NAVY;
  ctx.font = '700 11px "Arial", sans-serif';
  ctx.textAlign = 'center';
  ctx.font = '700 8.5px "Arial", sans-serif';
  ctx.fillText('أهراو زياد', sigCx, baseY - 3);
  // role
  ctx.fillStyle = INK_SOFT;
  ctx.font = 'italic 7.5px "Arial", sans-serif';
  ctx.fillText('مدرّب — منصة مُبْتَكِر', sigCx, baseY + 2);

  // --- Right (RTL start): date block ---
  const dateX = right;
  ctx.textAlign = 'right';
  ctx.fillStyle = INK_SOFT;
  ctx.font = '8px "Arial", sans-serif';
  ctx.fillText('تاريخ الإصدار', dateX, baseY - 14);
  ctx.fillStyle = NAVY;
  ctx.font = '700 12px "Arial", sans-serif';
  ctx.fillText(formatArabicDate(cert.issuedAt), dateX, baseY - 3);
  // --- Left (RTL end): certificate number + QR ---
  const qrSize = 18;
  const qrX = left;
  const qrY = baseY - 18;
  let qrMatrix: number[][] | null = null;
  try {
    qrMatrix = generateQR(cert.verificationToken, 'M');
  } catch { /* skip QR on failure */ }
  if (qrMatrix) drawQR(ctx, qrMatrix, qrX, qrY, qrSize);
  // number text to the right of QR (in RTL reading this sits left of QR)
  ctx.textAlign = 'left';
  ctx.fillStyle = INK_SOFT;
  ctx.font = '8px "Arial", sans-serif';
  ctx.fillText('رقم الشهادة', qrX + qrSize + 6, baseY - 12);
  ctx.fillStyle = NAVY;
  ctx.font = '700 7px "Arial", sans-serif';
  const certificateNumberLines = splitCertificateNumber(cert.certificateNumber);
  certificateNumberLines.slice(0, 2).forEach((line, index) => {
    ctx.fillText(line, qrX + qrSize + 6, baseY - 2 + index * 7);
  });

  // ---- Verification footer (very bottom, inside inner border) ----
  ctx.fillStyle = INK_SOFT;
  ctx.font = '7px "Arial", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText('يمكن التحقق من صحة هذه الشهادة عبر رمز التحقق أو رقم الشهادة في منصة مُبْتَكِر', cx, 188);

  // ---- Build the PDF ----
  const pdf = new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
  const imgData = canvas.toDataURL('image/jpeg', 0.97);
  pdf.addImage(imgData, 'JPEG', 0, 0, W, H);
  return pdf.output('blob');
}

export async function downloadCertificatePDF(cert: CertificateData, logoDataUrl: string) {
  const blob = await generateCertificatePDF(cert, logoDataUrl);
  const fileName = `شهادة_${cert.trackTitle}_${cert.certificateNumber}.pdf`
    .replace(/\s+/g, '_')
    .replace(/[<>:"/\\|?*]/g, '');

  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = fileName;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
