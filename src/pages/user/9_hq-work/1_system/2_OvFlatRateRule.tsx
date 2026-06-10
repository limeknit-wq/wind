import { useState, useEffect, useCallback } from 'react';
import { commissionApi } from '../../../../api/5_commission';

interface OvRule {
  SEQ: number;
  규정단위: string | null;
  지점코드: string | null;
  FC코드: string | null;
  증권번호: string | null;
  조직명: string | null;
  FC명: string | null;
  보종: string | null;
  보험사코드: string | null;
  적용구분: string;
  시작일: string;
  종료일: string;
  OV비율: number;
  OV기준: string;
  OV산출방식: string;
  OV수령자코드: string | null;
  OV수령자직책: string | null;
  OV수령자명: string | null;
  비고: string | null;
  사용여부: string;
  규정타입: string | null;
}

const COLUMNS: { key: keyof OvRule; label: string; width?: number; align?: 'center' | 'right' }[] = [
  { key: 'SEQ', label: 'SEQ', width: 50, align: 'center' },
  { key: '규정단위', label: '규정단위', width: 70, align: 'center' },
  { key: '지점코드', label: '지점코드', width: 100 },
  { key: 'FC코드', label: 'FC코드', width: 90 },
  { key: '증권번호', label: '증권번호', width: 100 },
  { key: '조직명', label: '조직명', width: 130 },
  { key: 'FC명', label: 'FC명', width: 80 },
  { key: '보종', label: '보종', width: 60, align: 'center' },
  { key: '보험사코드', label: '보험사코드', width: 80, align: 'center' },
  { key: '적용구분', label: '적용구분', width: 70, align: 'center' },
  { key: '시작일', label: '시작일', width: 80, align: 'center' },
  { key: '종료일', label: '종료일', width: 80, align: 'center' },
  { key: 'OV비율', label: 'OV비율', width: 70, align: 'right' },
  { key: 'OV기준', label: 'OV기준', width: 90, align: 'center' },
  { key: 'OV산출방식', label: 'OV산출방식', width: 80, align: 'center' },
  { key: 'OV수령자코드', label: 'OV수령자코드', width: 100 },
  { key: 'OV수령자직책', label: 'OV수령자직책', width: 90, align: 'center' },
  { key: 'OV수령자명', label: 'OV수령자명', width: 80 },
  { key: '비고', label: '비고', width: 200 },
  { key: '사용여부', label: '사용', width: 40, align: 'center' },
  { key: '규정타입', label: '규정타입', width: 70, align: 'center' },
];

export default function OvFlatRateRule() {
  const [data, setData] = useState<OvRule[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const res = await commissionApi.getOvFlatRateRules();
      const d = res.data;
      const content = d?.content ?? d;
      if (Array.isArray(content)) {
        setData(content);
      } else {
        setError(d?.message || '조회 실패');
      }
    } catch (e: any) {
      setError(e?.message || '조회 실패');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { fetchData(); }, [fetchData]);

  const TH: React.CSSProperties = {
    padding: '6px 8px', fontSize: 12, fontWeight: 600,
    color: 'var(--text-primary)', backgroundColor: 'var(--bg-secondary)',
    borderBottom: '2px solid var(--border-color, #d1d5db)',
    borderRight: '1px solid var(--border-color, #e5e7eb)',
    whiteSpace: 'nowrap', position: 'sticky', top: 0,
  };
  const TD: React.CSSProperties = {
    padding: '5px 8px', fontSize: 12,
    color: 'var(--text-primary)',
    borderBottom: '1px solid var(--border-color, #e5e7eb)',
    borderRight: '1px solid var(--border-color, #f3f4f6)',
    whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis',
  };

  return (
    <div className="page-content">
      <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 12 }}>
        <h3 style={{ margin: 0, fontSize: 15, fontWeight: 600, color: 'var(--text-primary)' }}>TEST_OV_정률규정</h3>
        <button
          type="button"
          className="btn"
          onClick={fetchData}
          disabled={loading}
          style={{ padding: '5px 14px', fontSize: 12 }}
        >
          {loading ? '조회중...' : '새로고침'}
        </button>
        <span style={{ fontSize: 12, color: 'var(--text-primary)' }}>
          {data.length > 0 && `${data.length}건`}
        </span>
      </div>

      {error && (
        <div style={{ padding: '8px 12px', background: '#fef2f2', color: '#ef4444', borderRadius: 4, fontSize: 13, marginBottom: 12 }}>
          {error}
        </div>
      )}

      <div style={{
        border: '1px solid var(--border-color, #d1d5db)', borderRadius: 6,
        overflow: 'auto', maxHeight: 'calc(100vh - 180px)',
        backgroundColor: 'var(--bg-primary)',
      }}>
        <table style={{ borderCollapse: 'collapse', width: 'max-content', minWidth: '100%' }}>
          <thead>
            <tr>
              {COLUMNS.map(col => (
                <th key={col.key} style={{ ...TH, width: col.width, textAlign: col.align || 'left' }}>
                  {col.label}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {data.length === 0 && !loading && (
              <tr><td colSpan={COLUMNS.length} style={{ ...TD, textAlign: 'center', padding: 20 }}>데이터 없음</td></tr>
            )}
            {data.map((row, i) => (
              <tr key={row.SEQ} style={{ backgroundColor: i % 2 === 0 ? 'var(--bg-primary)' : 'var(--bg-secondary)' }}>
                {COLUMNS.map(col => {
                  const val = row[col.key];
                  const display = val == null ? '' : String(val);
                  return (
                    <td key={col.key} style={{ ...TD, textAlign: col.align || 'left' }} title={display}>
                      {col.key === '사용여부'
                        ? <span style={{ color: val === 'Y' ? '#22c55e' : '#ef4444', fontWeight: 600 }}>{display}</span>
                        : display}
                    </td>
                  );
                })}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
