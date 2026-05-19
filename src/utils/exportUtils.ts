import * as XLSX from 'xlsx';
import { saveAs } from 'file-saver';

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

  // Auto-fit column widths
  ws['!cols'] = columns.map((c) => ({
    wch: Math.max(c.label.length * 2, 10),
  }));

  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, ws, 'Sheet1');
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
