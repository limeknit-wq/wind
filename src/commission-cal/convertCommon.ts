import * as XLSX from 'xlsx';
import type {
  ColConfig,
  SheetConfig,
  InsuranceConfig,
  ExtractedRow,
} from './types';

const TARGET_COMPANY = '메가라이프';
const SPECIAL_NAMES = new Set([
  '고종현', '황도일', '백영민', '송례섭', '최성민', '강영민',
]);

/* ── 유틸 ── */

export function truncate10(val: number | null | undefined): number {
  if (!val) return 0;
  return Math.trunc(val / 10) * 10;
}

export function safeStr(val: unknown): string {
  if (val == null) return '';
  return String(val).trim();
}

export function safeNum(val: unknown): number {
  if (val == null) return 0;
  const n = Number(val);
  return Number.isFinite(n) ? n : 0;
}

export function formatDate(val: unknown): string {
  if (val == null) return '';
  if (val instanceof Date) {
    const y = val.getFullYear();
    const m = String(val.getMonth() + 1).padStart(2, '0');
    const d = String(val.getDate()).padStart(2, '0');
    return `${y}${m}${d}`;
  }
  const s = String(val).trim();
  if (s.length === 8 && /^\d{8}$/.test(s)) return s;
  if (s.length >= 10 && s[4] === '-') return s.slice(0, 4) + s.slice(5, 7) + s.slice(8, 10);
  // Excel serial number
  if (/^\d{5}$/.test(s) && (XLSX as any).SSF?.parse_date_code) {
    const d = XLSX.SSF.parse_date_code(Number(s));
    if (d) {
      return `${d.y}${String(d.m).padStart(2, '0')}${String(d.d).padStart(2, '0')}`;
    }
  }
  return s;
}

/* ── 범용 시트 추출 ── */

function cellVal(row: any[], colIndex1Based: number): unknown {
  return row[colIndex1Based - 1] ?? null;
}

export function extractSheetGeneric(
  ws: XLSX.WorkSheet,
  headerRow: number,
  colConfig: ColConfig,
  insuranceName: string,
  opts: {
    지급회차?: number;
    상태?: string;
    비고?: string;
    상품종류?: string;
    구분?: string;
    isRefund?: boolean;
    premiumMultiplier?: number;
  } = {},
): ExtractedRow[] {
  const {
    지급회차 = 1,
    상태 = '신규',
    비고 = '',
    상품종류 = '장기',
    구분 = '시상(현금)',
    premiumMultiplier = 1,
  } = opts;

  const allRows = XLSX.utils.sheet_to_json<any[]>(ws, { header: 1, defval: null });
  const result: ExtractedRow[] = [];
  const dataStart = headerRow; // 0-based index = headerRow (since header is at headerRow-1 in 0-based)

  for (let i = dataStart; i < allRows.length; i++) {
    const r = allRows[i];
    if (!r) continue;

    const 사업단 = cellVal(r, colConfig.saupdan_col);
    if (!사업단 || String(사업단).trim() !== TARGET_COMPANY) continue;

    const bjCol = colConfig.bonjeom_col;
    const 본점시상Raw = bjCol == null ? 0 : safeNum(cellVal(r, bjCol));
    const fc시상Raw = safeNum(cellVal(r, colConfig.fc_col));
    if (본점시상Raw === 0 && fc시상Raw === 0) continue;

    const 본점시상 = truncate10(본점시상Raw);
    const fc시상 = truncate10(fc시상Raw);

    // 증권번호
    const certCol = colConfig.cert_col;
    let 증권번호 = '';
    if (certCol) {
      const raw = safeStr(cellVal(r, certCol));
      증권번호 = raw.replace(/-/g, '').replace(/^0+/, '');
    }

    // 계약일자
    const dateCol = colConfig.date_col;
    const 계약일자 = dateCol ? formatDate(cellVal(r, dateCol)) : '';

    // 상품명
    const productCol = colConfig.product_col;
    const 상품명 = productCol ? safeStr(cellVal(r, productCol)) : '';

    // 보험료
    const premiumCol = colConfig.premium_col;
    const 보험료 = premiumCol ? safeNum(cellVal(r, premiumCol)) * premiumMultiplier : 0;

    // 계약상태
    const statusCol = colConfig.status_col;
    const row상태 = statusCol ? safeStr(cellVal(r, statusCol)) : '';

    // 계약자명
    const contractorCol = colConfig.contractor_col;
    const 계약자명 = contractorCol ? safeStr(cellVal(r, contractorCol)) : '';

    // 지급회차
    const roundCol = colConfig.round_col;
    let row회차 = 지급회차;
    if (roundCol) {
      const rawRound = cellVal(r, roundCol);
      if (rawRound != null) {
        const parsed = parseInt(String(rawRound), 10);
        if (Number.isFinite(parsed)) row회차 = parsed;
      }
    }

    result.push({
      사원코드_M: safeStr(cellVal(r, colConfig.code_col)),
      사원명: safeStr(cellVal(r, colConfig.name_col)),
      보험사: insuranceName,
      증권번호,
      계약일자,
      상품명,
      보험료,
      환산보험료: '',
      지급회차: row회차,
      지급수수료: fc시상,
      계약자명,
      상품종류,
      구분,
      상태: statusCol && row상태 ? row상태 : 상태,
      비고,
      본부: safeStr(cellVal(r, colConfig.bonbu_col)),
      지점: safeStr(cellVal(r, colConfig.jijeom_col)),
      팀: '',
      본점시상,
      FC시상: fc시상,
    });
  }
  return result;
}

/* ── 증권번호별 합산 ── */

export function mergeRowsByCert(rows: ExtractedRow[]): ExtractedRow[] {
  const merged = new Map<string, ExtractedRow>();
  const order: ({ type: 'merged'; key: string } | { type: 'solo'; row: ExtractedRow })[] = [];

  for (const row of rows) {
    const code = row.사원코드 || row.사원코드_M || '';
    const cert = row.증권번호;
    const ins = row.보험사;

    if (!cert) {
      order.push({ type: 'solo', row });
      continue;
    }

    const key = `${code}\0${cert}\0${ins}`;
    if (!merged.has(key)) {
      const clone = { ...row };
      clone.본점시상 = row.본점시상 || 0;
      clone.FC시상 = row.FC시상 || 0;
      clone.지급수수료 = row.FC시상 || 0;
      merged.set(key, clone);
      order.push({ type: 'merged', key });
    } else {
      const m = merged.get(key)!;
      m.본점시상 = (m.본점시상 || 0) + (row.본점시상 || 0);
      m.FC시상 = (m.FC시상 || 0) + (row.FC시상 || 0);
      for (const field of ['계약일자', '상품명', '보험료', '계약자명', '증권번호'] as const) {
        if (!m[field] && row[field]) {
          (m as any)[field] = row[field];
        }
      }
    }
  }

  // 합산된 행의 지급수수료 = FC시상 합산
  for (const mrow of merged.values()) {
    mrow.지급수수료 = mrow.FC시상;
  }

  const result: ExtractedRow[] = [];
  for (const entry of order) {
    if (entry.type === 'merged') {
      const row = merged.get(entry.key);
      if (row) {
        result.push(row);
        merged.delete(entry.key);
      }
    } else {
      result.push(entry.row);
    }
  }
  return result;
}

/* ── 출력 워크북 생성 ── */

const OUTPUT_HEADERS = [
  '사원코드', '사원명', '보험사', '증권번호', '계약일자', '상품명',
  '보험료', '환산보험료', '지급회차', '지급수수료',
  '사업단장코드', '사업단장명', '지사장코드', '지사장명',
  '지점장코드', '지점장명', '팀장코드', '팀장명',
  '사업단장수수료', '지사장수수료', '지점장수수료', '팀장수수료',
  '계약자명', '상품종류', '구분', '상태', '비고',
  '본부', '지점', '팀',
  '본점시상', 'FC시상', '상태2',
  '본점반영', '본점지급율', 'FC반영',
  '해촉구분', '해촉일자', '비고2', '검색용 증번',
];

export function buildOutputWorkbook(rows: ExtractedRow[]): XLSX.WorkBook {
  const data: any[][] = [OUTPUT_HEADERS];

  for (const row of rows) {
    let fc반영: number = row.FC시상;
    if (SPECIAL_NAMES.has(row.사원명)) {
      fc반영 = (row.본점시상 || 0) + (row.FC시상 || 0);
    }

    data.push([
      row.사원코드 ?? '',
      row.사원명,
      row.보험사,
      row.증권번호,
      row.계약일자,
      row.상품명,
      row.보험료,
      row.환산보험료,
      row.지급회차,
      row.지급수수료,
      '', '', '', '', '', '', '', '', // 사업단장~팀장
      '', '', '', '',                  // 수수료
      row.계약자명,
      row.상품종류,
      row.구분,
      row.상태,
      row.비고,
      row.본부,
      row.지점,
      row.팀,
      row.본점시상,
      row.FC시상,
      (row.FC시상 || 0) >= 0 ? '정상' : row.상태,
      '', // 본점반영
      '', // 본점지급율
      fc반영,
      row.해촉구분 ?? '',
      row.해촉일자 ?? '',
      '', // 비고2
      row.증권번호, // 검색용 증번
    ]);
  }

  const wb = XLSX.utils.book_new();
  const ws = XLSX.utils.aoa_to_sheet(data);
  XLSX.utils.book_append_sheet(wb, ws, '기유지수수료업로드');
  return wb;
}

/* ── 보험사 1개 처리 파이프라인 ── */

export function extractAllSheets(
  dataWb: XLSX.WorkBook,
  config: InsuranceConfig,
): ExtractedRow[] {
  const allRows: ExtractedRow[] = [];

  for (const sc of config.sheets) {
    const ws = dataWb.Sheets[sc.sheetName];
    if (!ws) continue;

    if (sc.customExtract) {
      const rawRows = XLSX.utils.sheet_to_json<any[]>(ws, { header: 1, defval: null });
      const extracted = sc.customExtract(rawRows, sc.headerRow, config.name);
      allRows.push(...extracted);
    } else {
      const extracted = extractSheetGeneric(ws, sc.headerRow, sc.colConfig, config.name, {
        지급회차: sc.지급회차,
        상태: sc.상태,
        비고: sc.비고,
        상품종류: sc.상품종류,
        구분: sc.구분,
        isRefund: sc.isRefund,
        premiumMultiplier: sc.premiumMultiplier,
      });
      allRows.push(...extracted);
    }
  }

  return allRows;
}

export function processInsurance(
  dataWb: XLSX.WorkBook,
  config: InsuranceConfig,
): { rows: ExtractedRow[]; outputWb: XLSX.WorkBook } {
  // 1. 시트별 추출
  const allRows = extractAllSheets(dataWb, config);

  // 2. 사원코드 기본 세팅 (사원 매칭은 서버에서 처리)
  for (const row of allRows) {
    row.사원코드 = row.사원코드_M;
  }

  // 3. 증권번호별 합산
  const merged = mergeRowsByCert(allRows);

  // 4. 출력 워크북 생성
  const outputWb = buildOutputWorkbook(merged);

  return { rows: merged, outputWb };
}
