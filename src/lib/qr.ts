// Minimal QR Code generator (byte mode, ECC level L, up to ~100 bytes).
// Produces a square monochrome module matrix suitable for canvas rendering.
// Sufficient for short verification tokens/URLs on certificates.

type ECLevel = 'L' | 'M' | 'Q' | 'H';

const ECC_CODEWORDS: Record<ECLevel, number[]> = {
  L: [7, 10, 15, 20, 26, 36, 40, 48, 60, 72, 80, 96, 104, 120, 132, 144, 168, 180, 196, 224, 224, 252, 270, 300, 312, 336, 360, 390, 420, 480, 504, 546],
  M: [10, 16, 26, 36, 48, 64, 72, 88, 110, 130, 150, 176, 198, 216, 240, 280, 308, 338, 364, 416, 442, 476, 504, 560, 588, 644, 700, 728, 816, 868, 924, 980],
  Q: [13, 22, 36, 52, 72, 96, 108, 132, 160, 192, 224, 260, 288, 320, 360, 408, 448, 504, 546, 600, 644, 690, 750, 810, 870, 952, 1020, 1050, 1140, 1200, 1290, 1350],
  H: [17, 28, 44, 64, 88, 112, 130, 156, 192, 224, 264, 308, 352, 384, 432, 480, 532, 588, 650, 700, 750, 816, 900, 960, 1050, 1110, 1200, 1260, 1350, 1440, 1530, 1620],
};

// Galois field tables for Reed-Solomon
const GF_EXP: number[] = new Array(512);
const GF_LOG: number[] = new Array(256);
(function initGF() {
  let x = 1;
  for (let i = 0; i < 255; i++) {
    GF_EXP[i] = x;
    GF_LOG[x] = i;
    x <<= 1;
    if (x & 0x100) x ^= 0x11d;
  }
  GF_EXP[255] = GF_EXP[0];
  for (let i = 255; i < 512; i++) GF_EXP[i] = GF_EXP[i - 255];
})();

function gfMul(a: number, b: number): number {
  if (a === 0 || b === 0) return 0;
  return GF_EXP[GF_LOG[a] + GF_LOG[b]];
}

function rsGeneratorPoly(degree: number): number[] {
  let poly = [1];
  for (let i = 0; i < degree; i++) {
    const next = new Array(poly.length + 1).fill(0);
    for (let j = 0; j < poly.length; j++) {
      next[j] ^= poly[j];
      next[j + 1] ^= gfMul(poly[j], GF_EXP[i]);
    }
    poly = next;
  }
  return poly;
}

function rsEncode(data: number[], eccCount: number): number[] {
  const gen = rsGeneratorPoly(eccCount);
  const buf = data.concat(new Array(eccCount).fill(0));
  for (let i = 0; i < data.length; i++) {
    const coef = buf[i];
    if (coef !== 0) {
      for (let j = 0; j < gen.length; j++) {
        buf[i + j] ^= gfMul(gen[j], coef);
      }
    }
  }
  return buf.slice(data.length);
}

function bitsPush(arr: number[], val: number, len: number) {
  for (let i = len - 1; i >= 0; i--) arr.push((val >> i) & 1);
}

function bytesToBits(bytes: number[]): number[] {
  const bits: number[] = [];
  for (const b of bytes) bitsPush(bits, b, 8);
  return bits;
}

function selectVersion(dataLen: number, ec: ECLevel): number {
  const table = ECC_CODEWORDS[ec];
  for (let v = 1; v <= table.length; v++) {
    const totalDataCodewords = getTotalDataCodewords(v, ec);
    if (totalDataCodewords * 8 >= dataLen + 4 + getCharCountBits(v)) return v;
  }
  throw new Error('QR data too long');
}

function getTotalDataCodewords(version: number, ec: ECLevel): number {
  const totalCodewords = getTotalCodewords(version);
  const ecCodewords = ECC_CODEWORDS[ec][version - 1];
  return totalCodewords - ecCodewords;
}

function getTotalCodewords(version: number): number {
  // total data codewords per version
  const table = [26, 44, 70, 100, 134, 172, 196, 242, 292, 346, 404, 466, 532, 581, 655, 733, 815, 901, 991, 1085, 1156, 1258, 1364, 1474, 1589, 1718, 1804, 1933, 2085, 2181, 2358, 2479];
  return table[version - 1];
}

function getCharCountBits(version: number): number {
  return version < 10 ? 8 : 16;
}

const ALIGN_POS: number[][] = [
  [], [6, 18], [6, 22], [6, 26], [6, 30], [6, 34],
  [6, 22, 38], [6, 24, 42], [6, 26, 46], [6, 28, 50],
];

function buildMatrix(version: number, ec: ECLevel, bits: number[]): number[][] {
  const size = 17 + 4 * version;
  const m: number[][] = [];
  for (let i = 0; i < size; i++) m.push(new Array(size).fill(null) as (number | null)[] as number[]);
  // null = unset, we use -1 for function patterns

  // Finder + separators
  const placeFinder = (r: number, c: number) => {
    for (let dr = -1; dr <= 7; dr++) {
      for (let dc = -1; dc <= 7; dc++) {
        const rr = r + dr, cc = c + dc;
        if (rr < 0 || rr >= size || cc < 0 || cc >= size) continue;
        const inner = (dr >= 0 && dr <= 6 && dc >= 0 && dc <= 6);
        if (!inner) { if (m[rr][cc] === null) m[rr][cc] = -1; continue; }
        const isWhite = (dr === 0 || dr === 6 || dc === 0 || dc === 6) ? false
          : (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4) ? false : true;
        m[rr][cc] = isWhite ? 0 : 1;
      }
    }
  };
  placeFinder(0, 0);
  placeFinder(0, size - 7);
  placeFinder(size - 7, 0);

  // Timing patterns
  for (let i = 8; i < size - 8; i++) {
    if (m[6][i] === null) m[6][i] = i % 2 === 0 ? 1 : 0;
    if (m[i][6] === null) m[i][6] = i % 2 === 0 ? 1 : 0;
  }

  // Alignment patterns
  const pos = ALIGN_POS[version] || [];
  for (let i = 0; i < pos.length; i++) {
    for (let j = 0; j < pos.length; j++) {
      const r = pos[i], c = pos[j];
      if (m[r][c] !== null) continue;
      for (let dr = -2; dr <= 2; dr++) {
        for (let dc = -2; dc <= 2; dc++) {
          const rr = r + dr, cc = c + dc;
          const isDark = (Math.abs(dr) === 2 || Math.abs(dc) === 2) ? false
            : (dr === 0 && dc === 0) ? true : false;
          m[rr][cc] = isDark ? 1 : 0;
        }
      }
    }
  }

  // Format info placeholder (dark module)
  m[size - 8][8] = 1;
  m[8][size - 8] = 1;

  // Reserve format areas
  for (let i = 0; i < 9; i++) {
    if (m[8][i] === null) m[8][i] = -1;
    if (m[i][8] === null) m[i][8] = -1;
  }
  for (let i = 0; i < 8; i++) {
    if (m[8][size - 1 - i] === null) m[8][size - 1 - i] = -1;
    if (m[size - 1 - i][8] === null) m[size - 1 - i][8] = -1;
  }

  // Place data bits (snake pattern)
  let bitIdx = 0;
  let upward = true;
  for (let col = size - 1; col > 0; col -= 2) {
    if (col === 6) col--;
    for (let i = 0; i < size; i++) {
      const r = upward ? size - 1 - i : i;
      for (let k = 0; k < 2; k++) {
        const c = col - k;
        if (m[r][c] === null) {
          m[r][c] = bitIdx < bits.length ? bits[bitIdx] : 0;
          bitIdx++;
        }
      }
    }
    upward = !upward;
  }

  // Apply mask 0 (i+j) % 2 === 0
  for (let r = 0; r < size; r++) {
    for (let c = 0; c < size; c++) {
      if (m[r][c] === -1) { m[r][c] = 0; continue; }
      if (m[r][c] === null) continue;
      if ((r + c) % 2 === 0) m[r][c] ^= 1;
    }
  }

  // Format info bits for mask 0, EC level L
  const ecBits = { L: 0b01, M: 0b00, Q: 0b11, H: 0b10 }[ec];
  const f = (ecBits << 3) | 0; // 5 bits: ec(2)+mask(3)
  let r = f;
  for (let i = 0; i < 10; i++) {
    r = (r << 1) & 0x3ff;
    if (r & 0x200) r ^= 0x1ed;
  }
  const fmtBits = ((f << 10) | r) ^ 0x5412;
  // Place format bits
  for (let i = 0; i < 6; i++) m[8][i] = (fmtBits >> i) & 1;
  m[8][7] = (fmtBits >> 6) & 1;
  m[8][8] = (fmtBits >> 7) & 1;
  m[7][8] = (fmtBits >> 8) & 1;
  for (let i = 9; i < 15; i++) m[14 - i][8] = (fmtBits >> i) & 1;
  for (let i = 0; i < 8; i++) m[size - 1 - i][8] = (fmtBits >> i) & 1;
  m[8][size - 8] = (fmtBits >> 7) & 1;
  for (let i = 8; i < 15; i++) m[8][size - 15 + i] = (fmtBits >> i) & 1;

  // Clear unset cells
  for (let r = 0; r < size; r++) for (let c = 0; c < size; c++) if (m[r][c] === null) m[r][c] = 0;

  return m;
}

export function generateQR(text: string, ec: ECLevel = 'L'): number[][] {
  const bytes = new TextEncoder().encode(text);
  const bits: number[] = [];
  // Byte mode
  bitsPush(bits, 0b0100, 4);
  bitsPush(bits, bytes.length, getCharCountBits(1));
  for (const b of bytes) bitsPush(bits, b, 8);
  // Terminator + pad
  const version = selectVersion(bytes.length + 2 + getCharCountBits(1) / 8, ec);
  const totalBits = getTotalDataCodewords(version, ec) * 8;
  bitsPush(bits, 0, Math.min(4, totalBits - bits.length));
  while (bits.length % 8 !== 0) bits.push(0);
  const dataBytes: number[] = [];
  for (let i = 0; i < bits.length; i += 8) {
    let b = 0;
    for (let j = 0; j < 8; j++) b = (b << 1) | bits[i + j];
    dataBytes.push(b);
  }
  const totalData = getTotalDataCodewords(version, ec);
  const pad = [0xEC, 0x11];
  let pi = 0;
  while (dataBytes.length < totalData) dataBytes.push(pad[pi++ % 2]);
  const ecCount = ECC_CODEWORDS[ec][version - 1];
  const ecc = rsEncode(dataBytes, ecCount);
  const all = dataBytes.concat(ecc);
  const allBits = bytesToBits(all);
  return buildMatrix(version, ec, allBits);
}
