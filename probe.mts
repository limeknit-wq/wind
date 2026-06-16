import * as XLSX from 'xlsx';
import * as fs from 'node:fs';
import * as path from 'node:path';

const dir = '/Users/kimkinam/Desktop/megalife/시상_수수료/시상/2601';
const targets = process.argv.slice(2); // 파일명 부분문자열들

for (const f of fs.readdirSync(dir)) {
  const fn = f.normalize('NFC');
  if (!targets.some(t => fn.includes(t))) continue;
  if (!/\.(xlsx|xls|xlsb)$/i.test(f)) continue;
  console.log(`\n###### ${fn}`);
  const wb = XLSX.read(fs.readFileSync(path.join(dir, f)), { type: 'buffer', dense: true });
  for (const sn of wb.SheetNames) {
    const arr = XLSX.utils.sheet_to_json<any[]>(wb.Sheets[sn], { header: 1, defval: null });
    // '메가' 부분일치 셀 위치 수집
    const hits: { row: number; col: number; val: string }[] = [];
    for (let i = 0; i < arr.length; i++) {
      const r = arr[i]; if (!r) continue;
      for (let c = 0; c < r.length; c++) {
        const v = r[c]; if (v == null) continue;
        const s = String(v).normalize('NFC');
        if (s.includes('메가')) hits.push({ row: i + 1, col: c + 1, val: s.slice(0, 20) });
      }
    }
    const colDist: Record<number, string> = {};
    for (const h of hits) if (!colDist[h.col]) colDist[h.col] = h.val;
    console.log(`  [${sn.normalize('NFC')}] rows=${arr.length} '메가'셀=${hits.length} 컬럼별샘플=${JSON.stringify(colDist)}`);
  }
}
