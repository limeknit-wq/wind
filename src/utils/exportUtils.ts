import * as XLSX from 'xlsx';
import { saveAs } from 'file-saver';
import apiClient from '../api/client';

interface ExportColumn {
  key: string;
  label: string;
}

/** DataTable의 중첩 columns 구조를 평탄화 (그룹헤더의 children → leaf columns) */
export function flattenColumns(columns: any[]): ExportColumn[] {
  const result: ExportColumn[] = [];
  for (const col of columns) {
    if (col.children && Array.isArray(col.children)) {
      for (const child of col.children) {
        if (child.children && Array.isArray(child.children)) {
          for (const gc of child.children) {
            result.push({ key: gc.key, label: `${col.label}_${child.label}_${gc.label}` });
          }
        } else {
          result.push({ key: child.key, label: `${col.label}_${child.label}` });
        }
      }
    } else {
      result.push({ key: col.key, label: col.label });
    }
  }
  return result;
}

/** 한글/한자/일본어 CJK 통합 영역은 영문 대비 ~2배 폭 차지. */
function isWideChar(ch: string): boolean {
  const code = ch.charCodeAt(0);
  return (
    (code >= 0x1100 && code <= 0x115F) ||      // Hangul Jamo
    (code >= 0x2E80 && code <= 0x9FFF) ||      // CJK Unified
    (code >= 0xAC00 && code <= 0xD7A3) ||      // Hangul Syllables
    (code >= 0xF900 && code <= 0xFAFF) ||      // CJK Compatibility
    (code >= 0xFE30 && code <= 0xFE4F) ||      // CJK Compatibility Forms
    (code >= 0xFF00 && code <= 0xFF60) ||      // Fullwidth Forms
    (code >= 0xFFE0 && code <= 0xFFE6)
  );
}

/** Excel `wch` 단위 폭 계산. 한글은 영문 2배로 가산. */
function displayWidth(s: string | number | null | undefined): number {
  const str = String(s ?? '');
  let w = 0;
  for (const ch of str) w += isWideChar(ch) ? 2 : 1;
  return w;
}

export function exportToExcel(
  data: Record<string, any>[],
  columns: ExportColumn[],
  filename: string
) {
  const headers = columns.map((c) => c.label);
  const rows = data.map((row) =>
    columns.map((c) => row[c.key] ?? '')
  );
  const ws = XLSX.utils.aoa_to_sheet([headers, ...rows]);

  // 컬럼 너비: max(header, 데이터 셀들) + 여유 2. 최소 10, 최대 50.
  ws['!cols'] = columns.map((c, idx) => {
    const headerW = displayWidth(c.label);
    let dataW = 0;
    for (const r of rows) {
      const w = displayWidth(r[idx]);
      if (w > dataW) dataW = w;
    }
    const wch = Math.min(50, Math.max(10, Math.max(headerW, dataW) + 2));
    return { wch };
  });

  // 행 높이: 헤더 22pt, 데이터 20pt (한글 가독성)
  ws['!rows'] = [
    { hpt: 22 },
    ...rows.map(() => ({ hpt: 20 })),
  ];

  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, ws, 'Sheet1');
  const buf = XLSX.write(wb, { bookType: 'xlsx', type: 'array' });
  saveAs(new Blob([buf], { type: 'application/octet-stream' }), `${filename}.xlsx`);
}

/**
 * 여러 시트를 하나의 Excel 파일로 내보내기
 * @param sheets  { name: 시트명, data: 행 배열, columns: 컬럼 정의 }[]
 * @param filename 저장 파일명 (확장자 제외)
 */
export function exportToExcelMultiSheet(
  sheets: { name: string; data: Record<string, any>[]; columns: ExportColumn[] }[],
  filename: string,
) {
  const wb = XLSX.utils.book_new();
  for (const sheet of sheets) {
    const headers = sheet.columns.map((c) => c.label);
    const rows = sheet.data.map((row) =>
      sheet.columns.map((c) => row[c.key] ?? '')
    );
    const ws = XLSX.utils.aoa_to_sheet([headers, ...rows]);
    ws['!cols'] = sheet.columns.map((c, idx) => {
      const headerW = displayWidth(c.label);
      let dataW = 0;
      for (const r of rows) {
        const w = displayWidth(r[idx]);
        if (w > dataW) dataW = w;
      }
      const wch = Math.min(50, Math.max(10, Math.max(headerW, dataW) + 2));
      return { wch };
    });
    ws['!rows'] = [{ hpt: 22 }, ...rows.map(() => ({ hpt: 20 }))];
    XLSX.utils.book_append_sheet(wb, ws, sheet.name);
  }
  const buf = XLSX.write(wb, { bookType: 'xlsx', type: 'array' });
  saveAs(new Blob([buf], { type: 'application/octet-stream' }), `${filename}.xlsx`);
}

export function exportToCsv(
  data: Record<string, any>[],
  columns: ExportColumn[],
  filename: string
) {
  const headers = columns.map((c) => c.label);
  const rows = data.map((row) =>
    columns.map((c) => {
      const val = row[c.key] ?? '';
      const str = String(val);
      // Escape CSV values that contain comma, quote, or newline
      if (str.includes(',') || str.includes('"') || str.includes('\n')) {
        return `"${str.replace(/"/g, '""')}"`;
      }
      return str;
    })
  );

  const BOM = '\uFEFF';
  const csv = BOM + [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
  saveAs(new Blob([csv], { type: 'text/csv;charset=utf-8' }), `${filename}.csv`);
}

/**
 * 서버사이드 CSV 다운로드 — axios blob 요청으로 기존 GlobalLoadingBar 자동 연동
 * @param url API 경로 (예: '/v1/commission/payment/detail-raw/download')
 * @param params 쿼리 파라미터
 * @param filename 저장 파일명 (확장자 포함)
 */
export async function downloadFromServer(
  url: string,
  params: Record<string, any>,
  filename: string,
) {
  const cleanParams: Record<string, string> = {};
  for (const [k, v] of Object.entries(params)) {
    if (v !== undefined && v !== null && v !== '') cleanParams[k] = String(v);
  }
  const res = await apiClient.get(url, {
    params: cleanParams,
    responseType: 'blob',
    skipLoading: true,
  } as any);
  saveAs(new Blob([res.data]), filename);
}
