/**
 * 시책 변환 검증 하니스 — 실제 TS 포팅(configs + convertCommon)을 Node에서 그대로 실행.
 * 2601 시상 원본 엑셀을 각 보험사 config로 추출/병합하여 건수·누락시트·에러를 보고.
 * 실행: npx tsx sichaek_harness.mts "/Users/kimkinam/Desktop/megalife/시상_수수료/시상/2601"
 */
import * as XLSX from 'xlsx';
import * as fs from 'node:fs';
import * as path from 'node:path';
import { createRequire } from 'node:module';
import { ALL_CONFIGS } from './src/commission-cal/configs/index.ts';
import { processInsurance } from './src/commission-cal/convertCommon.ts';

// 하니스 한정: ESM 네임스페이스에 SSF 미노출 → CJS에서 보강 (브라우저 번들엔 존재)
const _req = createRequire(import.meta.url);
try { const cjs = _req('xlsx'); if (!(XLSX as any).SSF && cjs.SSF) (XLSX as any).SSF = cjs.SSF; } catch { /* noop */ }

const dir = process.argv[2] || '/Users/kimkinam/Desktop/megalife/시상_수수료/시상/2601';
const files = fs.readdirSync(dir).filter(f => /\.(xlsx|xls|xlsb)$/i.test(f) && !f.startsWith('~$'));

function matchConfig(filename: string) {
  // macOS 파일명은 NFD(자모분리) → NFC 정규화 후 비교
  const fn = filename.normalize('NFC');
  // 가장 긴 키워드 우선 매칭 (예: 'KB손해' vs 'KB')
  let best: { cfg: any; kw: string } | null = null;
  for (const cfg of ALL_CONFIGS) {
    for (const kw of cfg.fileKeywords) {
      if (fn.includes(kw.normalize('NFC'))) {
        if (!best || kw.length > best.kw.length) best = { cfg, kw };
      }
    }
  }
  return best?.cfg ?? null;
}

console.log(`\n=== 2601 시책 변환 검증 (${files.length} files) ===\n`);
const summary: any[] = [];

for (const f of files.sort()) {
  const cfg = matchConfig(f);
  if (!cfg) {
    console.log(`SKIP  (매칭없음)  ${f}`);
    continue;
  }
  const full = path.join(dir, f);
  try {
    const buf = fs.readFileSync(full);
    const wb = XLSX.read(buf, { type: 'buffer', dense: true, cellDates: true });
    const present = new Set(wb.SheetNames);
    const configured = cfg.sheets.map((s: any) => s.sheetName);
    const missing = configured.filter((s: string) => !present.has(s));
    const { rows } = processInsurance(wb, cfg);
    const status = rows.length > 0 ? 'OK ' : '⚠0건';
    console.log(`${status}  ${cfg.name.padEnd(8)} rows=${String(rows.length).padStart(6)}  sheets=${configured.length - missing.length}/${configured.length}  ${f}`);
    if (missing.length) console.log(`        └ 누락시트(${missing.length}): ${missing.join(' | ')}`);
    // 0건인데 시트는 존재 → '메가라이프'가 실제 어느 컬럼에 있는지 진단
    if (rows.length === 0 && missing.length < configured.length) {
      for (const sc of cfg.sheets as any[]) {
        if (!present.has(sc.sheetName)) continue;
        const arr = XLSX.utils.sheet_to_json<any[]>(wb.Sheets[sc.sheetName], { header: 1, defval: null });
        const cols = new Set<number>();
        for (let i = 0; i < Math.min(arr.length, 60); i++) {
          const r = arr[i]; if (!r) continue;
          for (let c = 0; c < r.length; c++) {
            if (r[c] != null && String(r[c]).normalize('NFC').trim() === '메가라이프') cols.add(c + 1);
          }
        }
        console.log(`        · '${sc.sheetName}': saupdan_col=${sc.colConfig.saupdan_col}, '메가라이프' 실제컬럼=[${[...cols].join(',') || '없음'}] (rows=${arr.length})`);
      }
    }
    summary.push({ insurer: cfg.name, file: f, rows: rows.length, missing: missing.length });
  } catch (e: any) {
    console.log(`ERR   ${cfg.name.padEnd(8)} ${f}\n        └ ${e?.message || e}`);
    summary.push({ insurer: cfg.name, file: f, rows: -1, error: String(e?.message || e) });
  }
}

console.log(`\n=== 요약 ===`);
const zero = summary.filter(s => s.rows === 0);
const err = summary.filter(s => s.rows === -1);
const withMissing = summary.filter(s => s.missing > 0);
console.log(`총 ${summary.length}건 처리 | 0건: ${zero.length} | 에러: ${err.length} | 누락시트 있음: ${withMissing.length}`);
if (zero.length) console.log(`⚠ 0건: ${zero.map(s => s.insurer + '(' + s.file.slice(0, 20) + ')').join(', ')}`);
if (err.length) console.log(`✗ 에러: ${err.map(s => s.insurer).join(', ')}`);
