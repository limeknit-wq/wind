import { useState, useEffect, useCallback, useRef } from 'react';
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

type EditableKey = Exclude<keyof OvRule, 'SEQ'>;

const COLUMNS: { key: keyof OvRule; label: string; width?: number; align?: 'center' | 'right'; editable?: boolean }[] = [
  { key: 'SEQ', label: 'SEQ', width: 50, align: 'center' },
  { key: '규정단위', label: '규정단위', width: 70, align: 'center', editable: true },
  { key: '지점코드', label: '지점코드', width: 100, editable: true },
  { key: 'FC코드', label: 'FC코드', width: 90, editable: true },
  { key: '증권번호', label: '증권번호', width: 100, editable: true },
  { key: '조직명', label: '조직명', width: 130, editable: true },
  { key: 'FC명', label: 'FC명', width: 80, editable: true },
  { key: '보종', label: '보종', width: 60, align: 'center', editable: true },
  { key: '보험사코드', label: '보험사코드', width: 80, align: 'center', editable: true },
  { key: '적용구분', label: '적용구분', width: 70, align: 'center', editable: true },
  { key: '시작일', label: '시작일', width: 80, align: 'center', editable: true },
  { key: '종료일', label: '종료일', width: 80, align: 'center', editable: true },
  { key: 'OV비율', label: 'OV비율', width: 90, align: 'right', editable: true },
  { key: 'OV기준', label: 'OV기준', width: 90, align: 'center', editable: true },
  { key: 'OV산출방식', label: 'OV산출방식', width: 80, align: 'center', editable: true },
  { key: 'OV수령자코드', label: 'OV수령자코드', width: 100, editable: true },
  { key: 'OV수령자직책', label: 'OV수령자직책', width: 90, align: 'center', editable: true },
  { key: 'OV수령자명', label: 'OV수령자명', width: 80, editable: true },
  { key: '비고', label: '비고', width: 200, editable: true },
  { key: '사용여부', label: '사용', width: 40, align: 'center', editable: true },
  { key: '규정타입', label: '규정타입', width: 70, align: 'center', editable: true },
];

export default function OvFlatRateRule() {
  const [data, setData] = useState<OvRule[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [saving, setSaving] = useState<number | null>(null);
  const [editCell, setEditCell] = useState<{ seq: number; key: EditableKey } | null>(null);
  const [editValue, setEditValue] = useState('');
  const inputRef = useRef<HTMLInputElement>(null);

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

  useEffect(() => {
    if (editCell && inputRef.current) {
      inputRef.current.focus();
      inputRef.current.select();
    }
  }, [editCell]);

  const startEdit = (seq: number, key: EditableKey, currentValue: unknown) => {
    setEditCell({ seq, key });
    setEditValue(currentValue == null ? '' : String(currentValue));
  };

  const cancelEdit = () => {
    setEditCell(null);
    setEditValue('');
  };

  const saveEdit = async () => {
    if (!editCell) return;
    const { seq, key } = editCell;
    const row = data.find(r => r.SEQ === seq);
    if (!row) return;

    const oldVal = row[key];
    const newVal = editValue.trim() === '' ? null : editValue.trim();
    if (String(oldVal ?? '') === String(newVal ?? '')) {
      cancelEdit();
      return;
    }

    setSaving(seq);
    try {
      const res = await commissionApi.updateOvFlatRateRule(seq, { [key]: newVal });
      if (res.data?.result) {
        setData(prev => prev.map(r =>
          r.SEQ === seq ? { ...r, [key]: key === 'OV비율' ? Number(newVal) : newVal } : r
        ));
      } else {
        setError(res.data?.message || '수정 실패');
      }
    } catch (e: any) {
      setError(e?.message || '수정 실패');
    } finally {
      setSaving(null);
      cancelEdit();
    }
  };

  const handleDelete = async (seq: number) => {
    if (!confirm(`SEQ ${seq} 삭제하시겠습니까?`)) return;
    setSaving(seq);
    try {
      const res = await commissionApi.deleteOvFlatRateRule(seq);
      if (res.data?.result) {
        setData(prev => prev.filter(r => r.SEQ !== seq));
      } else {
        setError(res.data?.message || '삭제 실패');
      }
    } catch (e: any) {
      setError(e?.message || '삭제 실패');
    } finally {
      setSaving(null);
    }
  };

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter') { e.preventDefault(); saveEdit(); }
    else if (e.key === 'Escape') cancelEdit();
  };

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
        <span style={{ fontSize: 11, color: 'var(--text-secondary, #888)' }}>
          셀 더블클릭으로 편집
        </span>
      </div>

      {error && (
        <div style={{ padding: '8px 12px', background: '#fef2f2', color: '#ef4444', borderRadius: 4, fontSize: 13, marginBottom: 12, cursor: 'pointer' }}
             onClick={() => setError(null)}>
          {error} (클릭하여 닫기)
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
              <th style={{ ...TH, width: 36 }}></th>
              {COLUMNS.map(col => (
                <th key={col.key} style={{ ...TH, width: col.width, textAlign: col.align || 'left' }}>
                  {col.label}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {data.length === 0 && !loading && (
              <tr><td colSpan={COLUMNS.length + 1} style={{ ...TD, textAlign: 'center', padding: 20 }}>데이터 없음</td></tr>
            )}
            {data.map((row, i) => (
              <tr key={row.SEQ} style={{
                backgroundColor: i % 2 === 0 ? 'var(--bg-primary)' : 'var(--bg-secondary)',
                opacity: saving === row.SEQ ? 0.5 : 1,
              }}>
                <td style={{ ...TD, textAlign: 'center', padding: '2px 4px' }}>
                  <button
                    type="button"
                    onClick={() => handleDelete(row.SEQ)}
                    disabled={saving !== null}
                    style={{
                      background: 'none', border: 'none', color: '#ef4444',
                      cursor: 'pointer', fontSize: 14, padding: '2px 4px', lineHeight: 1,
                    }}
                    title="삭제"
                  >
                    ×
                  </button>
                </td>
                {COLUMNS.map(col => {
                  const val = row[col.key];
                  const display = val == null ? '' : String(val);
                  const isEditing = editCell?.seq === row.SEQ && editCell?.key === col.key;

                  if (isEditing) {
                    return (
                      <td key={col.key} style={{ ...TD, padding: '2px 4px' }}>
                        <input
                          ref={inputRef}
                          value={editValue}
                          onChange={e => setEditValue(e.target.value)}
                          onBlur={saveEdit}
                          onKeyDown={handleKeyDown}
                          style={{
                            width: '100%', padding: '3px 6px', fontSize: 12,
                            border: '2px solid var(--accent)', borderRadius: 3,
                            outline: 'none', boxSizing: 'border-box',
                            backgroundColor: 'var(--bg-primary)',
                            color: 'var(--text-primary)',
                            textAlign: col.align || 'left',
                          }}
                        />
                      </td>
                    );
                  }

                  return (
                    <td
                      key={col.key}
                      style={{
                        ...TD,
                        textAlign: col.align || 'left',
                        cursor: col.editable ? 'pointer' : 'default',
                      }}
                      title={col.editable ? `더블클릭하여 편집 (현재: ${display || '(비어있음)'})` : display}
                      onDoubleClick={() => {
                        if (col.editable && col.key !== 'SEQ') {
                          startEdit(row.SEQ, col.key as EditableKey, val);
                        }
                      }}
                    >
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
