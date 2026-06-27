import BasicTable from '../BasicTable';

export interface AuditEntry {
  _no?: number;
  timestamp: string;
  actor: string;
  action: string;
  target: string;
  detail?: string;
  ip?: string;
}

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'timestamp', label: '일시', width: 150 },
  { key: 'actor', label: '수행자', width: 110 },
  { key: 'action', label: '행위', width: 110 },
  { key: 'target', label: '대상', width: 180 },
  { key: 'detail', label: '상세', width: 240 },
  { key: 'ip', label: 'IP', width: 120 },
];

/** 감사로그 표시 패널 — 조회/결제/환불/발송/수정 등 행위 이력 */
export default function AuditLogPanel({ entries, title = '감사로그' }: { entries: AuditEntry[]; title?: string }) {
  const data = entries.map((e, i) => ({ ...e, _no: i + 1 }));
  return <BasicTable columns={columns} data={data} title={title} totalCount={data.length} scrollable />;
}
