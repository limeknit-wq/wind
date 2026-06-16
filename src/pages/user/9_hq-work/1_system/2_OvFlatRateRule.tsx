import { useState, useEffect, useCallback } from 'react';
import { commissionApi } from '../../../../api/5_commission';
import apiClient from '../../../../api/client';
import { OrgFilter, getStoreCode } from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import { useOrgTreeWithRoot, type OrgTreeNode } from '../../../../store/orgStore';
import { LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';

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

/* 드롭다운 옵션 (실제 TEST_OV_정률규정 데이터 분포 기반) */
const INSURER_OPTS = [{ label: '전체', value: '' }, ...LIFE_INSURANCE_OPTIONS, ...NON_LIFE_INSURANCE_OPTIONS];
const PRODUCT_OPTS = [{ label: '(전체)', value: '' }, { label: '장기', value: '장기' }, { label: '일반', value: '일반' }, { label: '자동차', value: '자동차' }];
const OV_BASIS_OPTS = ['FC지급액', '환산보험료', '수입금액', '수입차감'].map(v => ({ label: v, value: v }));
const OV_CALC_OPTS = [{ label: '정률', value: '정률' }];
const APPLY_OPTS = [{ label: '전체', value: '전체' }];
const RULE_TYPE_OPTS = [{ label: '(없음)', value: '' }, { label: '해촉', value: '해촉' }];
const RECIPIENT_POS_OPTS = [{ label: '(직접지정)', value: '' }, { label: '팀장', value: '팀장' }, { label: '지점장', value: '지점장' }, { label: '본부장', value: '본부장' }];
const USE_YN_OPTS = [{ label: 'Y (사용)', value: 'Y' }, { label: 'N (미사용)', value: 'N' }];

function findNodeByCode(nodes: OrgTreeNode[], code: string): OrgTreeNode | undefined {
  for (const n of nodes) {
    if (n.storeCode === code) return n;
    const f = findNodeByCode(n.children, code);
    if (f) return f;
  }
  return undefined;
}

export default function OvFlatRateRule() {
  const [data, setData] = useState<OvRule[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [saving, setSaving] = useState<number | null>(null);
  const [editSeq, setEditSeq] = useState<number | null>(null);

  // 등록/수정 다이얼로그 (지점코드는 조직 유형에서만 필수 → 조건 검증)
  const REQUIRED_KEYS = ['시작일', '종료일', 'OV비율', 'OV기준', 'OV산출방식'];
  const emptyForm = (): Record<string, string> => ({ 사용여부: 'Y', 종료일: '99991231', OV산출방식: '정률', 적용구분: '전체', OV기준: 'FC지급액' });
  const [addOpen, setAddOpen] = useState(false);
  const [creating, setCreating] = useState(false);
  const [form, setForm] = useState<Record<string, string>>(emptyForm);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [empSearchOpen, setEmpSearchOpen] = useState(false);
  const [fcSearchOpen, setFcSearchOpen] = useState(false);
  const [ruleMode, setRuleMode] = useState<'조직' | '개인' | '증권번호'>('조직');
  const orgTree = useOrgTreeWithRoot();

  const openAdd = () => { setForm(emptyForm()); setOrgValues(['', '', '', '', '']); setRuleMode('조직'); setEditSeq(null); setAddOpen(true); };

  // 행 더블클릭 → 등록 다이얼로그를 해당 행 값으로 채워 '수정 모드'로 열기
  const openEdit = (row: OvRule) => {
    const FORM_KEYS = ['규정단위', '지점코드', 'FC코드', '증권번호', '조직명', 'FC명', '보종', '보험사코드', '적용구분', '시작일', '종료일', 'OV비율', 'OV기준', 'OV산출방식', 'OV수령자코드', 'OV수령자직책', 'OV수령자명', '비고', '사용여부', '규정타입'] as const;
    const f: Record<string, string> = {};
    for (const k of FORM_KEYS) { const v = (row as any)[k]; f[k] = v == null ? '' : String(v); }
    setForm(f);
    setRuleMode(f.규정단위 === '개인' ? '개인' : f.규정단위 === '증권번호' ? '증권번호' : '조직');
    setOrgValues(['', '', '', '', '']);
    setEditSeq(row.SEQ);
    setAddOpen(true);
  };

  // 유형(조직/개인/증권번호) 전환 → 규정단위 + 모드별 필드 초기화
  const changeMode = (m: '조직' | '개인' | '증권번호') => {
    setRuleMode(m);
    setForm(prev => {
      const next = { ...prev };
      if (m === '개인') { next.규정단위 = '개인'; next.증권번호 = ''; }
      else if (m === '증권번호') { next.규정단위 = '증권번호'; next.FC코드 = ''; next.FC명 = ''; }
      else { next.FC코드 = ''; next.FC명 = ''; next.증권번호 = ''; if (next.규정단위 === '개인' || next.규정단위 === '증권번호') next.규정단위 = ''; }
      return next;
    });
  };

  // 조직트리 선택 → 지점코드/조직명/규정단위 자동 설정
  const handleOrg = (vals: string[]) => {
    setOrgValues(vals);
    let deepest = -1;
    for (let i = vals.length - 1; i >= 0; i--) { if (vals[i]) { deepest = i; break; } }
    const UNIT_BY_LEVEL = ['', '사업단', '본부', '지점', '팀'];
    const code = deepest >= 1 ? vals[deepest] : '';
    const node = code ? findNodeByCode(orgTree, code) : undefined;
    setForm(prev => ({
      ...prev,
      지점코드: code,
      조직명: node?.storeName ?? '',
      규정단위: ruleMode === '조직' ? ((deepest >= 1 ? UNIT_BY_LEVEL[deepest] : '') || prev.규정단위 || '') : prev.규정단위,
    }));
  };

  // 폼 입력 렌더 헬퍼
  const inpStyle: React.CSSProperties = { padding: '6px 8px', fontSize: 12, borderRadius: 4, border: '1px solid var(--border-color, #d1d5db)', background: 'var(--bg-primary)', color: 'var(--text-primary)', boxSizing: 'border-box', width: '100%' };
  const Lbl = (label: string, required?: boolean) => (
    <span style={{ color: 'var(--text-secondary, #6b7280)', fontSize: 12 }}>{label}{required && <span style={{ color: '#ef4444' }}> *</span>}</span>
  );
  const txt = (k: string, label: string, o?: { ph?: string; required?: boolean; type?: string }) => (
    <label key={k} style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
      {Lbl(label, o?.required)}
      <input type={o?.type || 'text'} value={form[k] ?? ''} placeholder={o?.ph}
        onChange={(e) => setForm(prev => ({ ...prev, [k]: e.target.value }))} style={inpStyle} />
    </label>
  );
  const sel = (k: string, label: string, options: { label: string; value: string }[], required?: boolean) => (
    <label key={k} style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
      {Lbl(label, required)}
      <select value={form[k] ?? ''} onChange={(e) => setForm(prev => ({ ...prev, [k]: e.target.value }))} style={inpStyle}>
        {options.map(opt => <option key={opt.value} value={opt.value}>{opt.label}</option>)}
      </select>
    </label>
  );
  const submitForm = async () => {
    for (const k of REQUIRED_KEYS) {
      if (!form[k]?.trim()) { alert(`'${k}'는 필수 입력입니다.`); return; }
    }
    if (ruleMode === '조직' && !form.지점코드?.trim()) { alert('조직을 선택해주세요.'); return; }
    if (ruleMode === '개인' && !form.FC코드?.trim()) { alert('개인 규정은 FC(사원) 선택이 필요합니다.'); return; }
    if (ruleMode === '증권번호' && !form.증권번호?.trim()) { alert('증권번호 규정은 증권번호 입력이 필요합니다.'); return; }
    setCreating(true);
    setError(null);
    const isEdit = editSeq != null;
    try {
      const res = isEdit
        ? await commissionApi.updateOvFlatRateRule(editSeq, form)
        : await commissionApi.createOvFlatRateRule(form);
      if (res.data?.result) {
        setAddOpen(false);
        await fetchData();
      } else {
        setError(res.data?.message || (isEdit ? '수정 실패' : '등록 실패'));
      }
    } catch (e: any) {
      setError(e?.message || (isEdit ? '수정 실패' : '등록 실패'));
    } finally {
      setCreating(false);
    }
  };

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
        <button
          type="button"
          className="btn btn-primary"
          onClick={openAdd}
          style={{ padding: '5px 14px', fontSize: 12 }}
        >
          + 등록
        </button>
        <span style={{ fontSize: 12, color: 'var(--text-primary)' }}>
          {data.length > 0 && `${data.length}건`}
        </span>
        <span style={{ fontSize: 11, color: 'var(--text-secondary, #888)' }}>
          행 더블클릭으로 수정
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
                  return (
                    <td
                      key={col.key}
                      style={{ ...TD, textAlign: col.align || 'left', cursor: 'pointer' }}
                      title="더블클릭하여 수정"
                      onDoubleClick={() => openEdit(row)}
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

      {addOpen && (
        <div className="modal-overlay" onClick={() => !creating && setAddOpen(false)}>
          <div onClick={(e) => e.stopPropagation()} style={{
            background: 'var(--bg-primary)', color: 'var(--text-primary)', borderRadius: 8,
            width: 'min(760px, 94vw)', maxHeight: '88vh', display: 'flex', flexDirection: 'column',
            boxShadow: '0 8px 32px rgba(0,0,0,0.25)',
          }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '14px 18px', borderBottom: '1px solid var(--border-color, #e5e7eb)', flexShrink: 0 }}>
              <h3 style={{ margin: 0, fontSize: 15, fontWeight: 700 }}>{editSeq != null ? `OV정률규정 수정 (SEQ ${editSeq})` : 'OV정률규정 등록'}</h3>
              <button onClick={() => setAddOpen(false)} disabled={creating}
                style={{ background: 'none', border: 'none', fontSize: 20, cursor: 'pointer', color: 'var(--text-secondary, #888)', lineHeight: 1 }}>×</button>
            </div>

            <div style={{ overflow: 'auto', padding: 18, display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: '12px 16px' }}>
              {/* 유형: 조직 / 개인 / 증권번호 (셋 중 하나 먼저 선택) */}
              <div style={{ gridColumn: '1 / -1', display: 'flex', alignItems: 'center', gap: 10 }}>
                {Lbl('유형 *')}
                <div style={{ display: 'inline-flex', border: '1px solid var(--border-color, #d1d5db)', borderRadius: 8, overflow: 'hidden' }}>
                  {(['조직', '개인', '증권번호'] as const).map(m => (
                    <button key={m} type="button" onClick={() => changeMode(m)}
                      style={{ padding: '6px 18px', fontSize: 13, fontWeight: 600, border: 'none', cursor: 'pointer',
                        background: ruleMode === m ? 'var(--accent)' : 'transparent',
                        color: ruleMode === m ? '#fff' : 'var(--text-primary)' }}>
                      {m}
                    </button>
                  ))}
                </div>
              </div>

              {/* 조직 유형일 때만 조직 선택 노출 (지점코드·조직명·규정단위 자동) */}
              {ruleMode === '조직' && (
                <div style={{ gridColumn: '1 / -1', display: 'flex', flexDirection: 'column', gap: 6, padding: '10px 12px', background: '#fbf6ee', border: '1px solid #eadfce', borderRadius: 8 }}>
                  {Lbl('조직 선택 (지점코드·조직명·규정단위 자동) *')}
                  <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: 6 }}>
                    <OrgFilter values={orgValues} onChange={handleOrg} />
                  </div>
                  <div style={{ fontSize: 11, color: 'var(--text-secondary, #888)' }}>
                    지점코드: <b>{form.지점코드 || '-'}</b> · 조직명: <b>{form.조직명 || '-'}</b> · 규정단위: <b>{form.규정단위 || '-'}</b>
                  </div>
                </div>
              )}

              {/* 개인 유형: FC 사원검색 */}
              {ruleMode === '개인' && (
                <label style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                  {Lbl('FC (사원검색) *')}
                  <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
                    <input readOnly placeholder="미선택"
                      value={form.FC코드 ? `${form.FC명 || ''} (${form.FC코드})` : ''}
                      style={{ ...inpStyle, flex: 1 }} />
                    <button type="button" className="btn" onClick={() => setFcSearchOpen(true)}
                      style={{ padding: '6px 10px', fontSize: 12, whiteSpace: 'nowrap' }}>사원검색</button>
                    {form.FC코드 && (
                      <button type="button" onClick={() => setForm(p => ({ ...p, FC코드: '', FC명: '' }))}
                        style={{ background: 'none', border: 'none', color: '#999', cursor: 'pointer', fontSize: 16, lineHeight: 1 }}>×</button>
                    )}
                  </div>
                </label>
              )}

              {/* 증권번호 유형 */}
              {ruleMode === '증권번호' && txt('증권번호', '증권번호', { required: true })}

              {sel('보험사코드', '보험사', INSURER_OPTS)}
              {sel('보종', '보종', PRODUCT_OPTS)}
              {sel('적용구분', '적용구분', APPLY_OPTS)}
              {txt('시작일', '시작일', { ph: 'YYYYMMDD', required: true })}
              {txt('종료일', '종료일', { ph: 'YYYYMMDD (무기한=99991231)', required: true })}
              {txt('OV비율', 'OV비율', { ph: '예: 1.07511', required: true, type: 'number' })}
              {sel('OV기준', 'OV기준', OV_BASIS_OPTS, true)}
              {sel('OV산출방식', 'OV산출방식', OV_CALC_OPTS, true)}
              {sel('규정타입', '규정타입', RULE_TYPE_OPTS)}

              {/* OV수령자 — 사원검색 */}
              <label style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                {Lbl('OV수령자 (사원검색)')}
                <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
                  <input readOnly placeholder="미선택"
                    value={form.OV수령자코드 ? `${form.OV수령자명 || ''} (${form.OV수령자코드})` : ''}
                    style={{ ...inpStyle, flex: 1 }} />
                  <button type="button" className="btn" onClick={() => setEmpSearchOpen(true)}
                    style={{ padding: '6px 10px', fontSize: 12, whiteSpace: 'nowrap' }}>사원검색</button>
                  {form.OV수령자코드 && (
                    <button type="button" onClick={() => setForm(p => ({ ...p, OV수령자코드: '', OV수령자명: '' }))}
                      style={{ background: 'none', border: 'none', color: '#999', cursor: 'pointer', fontSize: 16, lineHeight: 1 }}>×</button>
                  )}
                </div>
              </label>
              {sel('OV수령자직책', 'OV수령자직책', RECIPIENT_POS_OPTS)}
              {sel('사용여부', '사용여부', USE_YN_OPTS)}

              <div style={{ gridColumn: '1 / -1' }}>{txt('비고', '비고')}</div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, padding: '12px 18px', borderTop: '1px solid var(--border-color, #e5e7eb)', flexShrink: 0 }}>
              <button onClick={() => setAddOpen(false)} disabled={creating} className="btn" style={{ padding: '6px 16px', fontSize: 13 }}>취소</button>
              <button onClick={submitForm} disabled={creating} className="btn btn-primary" style={{ padding: '6px 16px', fontSize: 13 }}>
                {creating ? '저장 중...' : (editSeq != null ? '수정' : '등록')}
              </button>
            </div>
          </div>
        </div>
      )}

      <EmployeeSearchDialog
        open={empSearchOpen}
        onClose={() => setEmpSearchOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setForm(prev => ({ ...prev, OV수령자코드: emp.employeeCode, OV수령자명: emp.employeeName }));
          // 선택 사원의 직급 → OV수령자직책 자동 매칭 (팀장/지점장/본부장)
          apiClient.get('/v1/hr/employees', { params: { employeeCode: emp.employeeCode } })
            .then((r: any) => {
              const row = (r.data?.content ?? r.data ?? [])[0];
              const rank = String(row?.rankName ?? row?.positionGradeName ?? '');
              const pos = ['본부장', '지점장', '팀장'].find(p => rank.includes(p)) ?? '';
              setForm(prev => ({ ...prev, OV수령자직책: pos }));
            })
            .catch(() => { /* 직책 자동매칭 실패 무시 */ });
        }}
        title="OV수령자 선택"
      />
      <EmployeeSearchDialog
        open={fcSearchOpen}
        onClose={() => setFcSearchOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setForm(prev => ({ ...prev, FC코드: emp.employeeCode, FC명: emp.employeeName }))}
        title="FC 선택"
      />
    </div>
  );
}
