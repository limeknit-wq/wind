import { useEffect, useMemo, useState } from 'react';
import {
  fetchIndices, fetchDocs, fetchSourceDoc, fetchFacets,
  type OsIndex, type OsDocList, type OsFacet,
} from '../../../../api/rag';

/**
 * OpenSearch 점검 페이지 — 인덱스별로 문서를 훑고, 문서를 누르면 전체 필드(embedding 제외)를 본다.
 * 데이터 적재/디버깅용. 모든 조회는 백엔드(/api/root/indices · /docs · /doc)를 거친다.
 */

const SIZE = 20;
const cellStr = (v: unknown) => {
  const s = typeof v === 'object' && v !== null ? JSON.stringify(v) : String(v ?? '');
  return s.length > 90 ? s.slice(0, 90) + '…' : s;
};

export default function OpenSearchPage() {
  const [indices, setIndices] = useState<OsIndex[]>([]);
  const [sel, setSel] = useState('');
  const [q, setQ] = useState('');
  const [docs, setDocs] = useState<OsDocList>({ total: 0, hits: [] });
  const [page, setPage] = useState(0);
  const [loading, setLoading] = useState(false);
  const [detail, setDetail] = useState<{ id: string; data: Record<string, unknown> } | null>(null);
  const [detailLoading, setDetailLoading] = useState(false);
  const [facets, setFacets] = useState<OsFacet[]>([]);
  const [filters, setFilters] = useState<Record<string, string>>({});
  const [scored, setScored] = useState(false);   // 검색(q)으로 조회됐는지 — score 컬럼 표시 여부

  useEffect(() => { fetchIndices().then(setIndices).catch(() => setIndices([])); }, []);

  const load = async (index: string, query: string, pg: number, flt: Record<string, string>) => {
    if (!index) return;
    setLoading(true);
    setScored(Boolean(query.trim()));
    try { setDocs(await fetchDocs(index, query, pg * SIZE, SIZE, flt)); }
    catch { setDocs({ total: 0, hits: [], error: '조회 실패' }); }
    finally { setLoading(false); }
  };

  const selectIndex = (idx: string) => {
    setSel(idx); setQ(''); setPage(0); setFilters({}); setFacets([]);
    fetchFacets(idx).then(setFacets).catch(() => setFacets([]));
    load(idx, '', 0, {});
  };
  const runSearch = () => { setPage(0); load(sel, q, 0, filters); };
  const goPage = (pg: number) => { setPage(pg); load(sel, q, pg, filters); };
  const setFilter = (ff: string, v: string) => {
    const next = { ...filters, [ff]: v };
    setFilters(next); setPage(0); load(sel, q, 0, next);
  };
  const clearFilters = () => { setFilters({}); setPage(0); load(sel, q, 0, {}); };

  const openDetail = async (id: string) => {
    setDetailLoading(true);
    setDetail({ id, data: {} });
    try { setDetail({ id, data: await fetchSourceDoc(sel, id) }); }
    catch (e) { setDetail({ id, data: { error: e instanceof Error ? e.message : String(e) } }); }
    finally { setDetailLoading(false); }
  };

  // 문서 목록 표의 동적 컬럼 = 조회된 문서들의 필드 합집합(최대 8개). company 는 항상 맨 앞.
  const columns = useMemo(() => {
    const keys: string[] = [];
    for (const h of docs.hits) for (const k of Object.keys(h.source)) if (!keys.includes(k)) keys.push(k);
    const ordered = keys.includes('company') ? ['company', ...keys.filter((k) => k !== 'company')] : keys;
    return ordered.slice(0, 8);
  }, [docs]);

  // company 를 항상 앞에 두는 필드 정렬(상세 다이얼로그용).
  const companyFirst = (entries: [string, unknown][]) =>
    [...entries].sort((a, b) => (a[0] === 'company' ? -1 : b[0] === 'company' ? 1 : 0));

  const totalPages = Math.max(1, Math.ceil(docs.total / SIZE));

  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', gap: 12, padding: 16, minHeight: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <span style={{ fontWeight: 700, fontSize: 15 }}>OpenSearch 점검</span>
        <span style={{ fontSize: 12, color: 'var(--text-muted)' }}>인덱스를 고르고 문서를 클릭하면 전체 필드(embedding 제외)를 볼 수 있어요.</span>
      </div>

      {/* 인덱스 칩 */}
      <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
        {indices.map((ix) => (
          <button
            key={ix.index}
            onClick={() => selectIndex(ix.index)}
            style={{
              fontSize: 12, padding: '4px 10px', borderRadius: 8, cursor: 'pointer',
              border: '1px solid var(--border-color, #ddd)',
              background: sel === ix.index ? 'var(--primary-color, #2563eb)' : 'var(--card-bg, #fff)',
              color: sel === ix.index ? '#fff' : 'var(--text-color, #222)',
            }}
          >
            {ix.index} <span style={{ opacity: 0.7 }}>({ix.count.toLocaleString()})</span>
          </button>
        ))}
        {indices.length === 0 && <span style={{ fontSize: 12, color: 'var(--text-muted)' }}>인덱스 목록을 불러오는 중…</span>}
      </div>

      {sel && (
        <>
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            <input
              value={q}
              onChange={(e) => setQ(e.target.value)}
              onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }}
              placeholder={`${sel} 내 검색 (전체 필드, 비우면 전체)`}
              style={{ flex: 1, padding: '8px 10px', fontSize: 13, borderRadius: 8, border: '1px solid var(--border-color, #ddd)' }}
            />
            <button onClick={runSearch} style={{ padding: '8px 16px', fontSize: 13, fontWeight: 600, borderRadius: 8, border: 'none', background: 'var(--primary-color, #2563eb)', color: '#fff', cursor: 'pointer' }}>검색</button>
          </div>

          {/* 필드 필터 — 이 인덱스에 존재하는 필드만 동적 노출 */}
          {facets.length > 0 && (
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', alignItems: 'flex-end' }}>
              {facets.map((f) => (
                <div key={f.filter_field} style={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
                  <label style={{ fontSize: 10.5, color: 'var(--text-muted)', fontWeight: 600 }}>{f.field}</label>
                  {f.type === 'keyword' && f.values ? (
                    <select
                      value={filters[f.filter_field] ?? ''}
                      onChange={(e) => setFilter(f.filter_field, e.target.value)}
                      style={ctrl}
                    >
                      <option value="">전체</option>
                      {f.values.map((v) => <option key={String(v)} value={String(v)}>{String(v)}</option>)}
                    </select>
                  ) : (
                    <input
                      value={filters[f.filter_field] ?? ''}
                      onChange={(e) => setFilters((prev) => ({ ...prev, [f.filter_field]: e.target.value }))}
                      onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }}
                      onBlur={() => load(sel, q, 0, filters)}
                      placeholder={f.type === 'number' ? '숫자' : f.field}
                      style={{ ...ctrl, width: 120 }}
                    />
                  )}
                </div>
              ))}
              {Object.values(filters).some((v) => v !== '') && (
                <button onClick={clearFilters} style={{ ...ctrl, cursor: 'pointer', color: '#dc2626' }}>필터 초기화</button>
              )}
            </div>
          )}

          <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>
            총 {docs.total.toLocaleString()}건 {docs.error && <span style={{ color: '#dc2626' }}>· {docs.error}</span>}
          </div>

          <div style={{ flex: 1, overflow: 'auto', border: '1px solid var(--border-color, #eee)', borderRadius: 8, minHeight: 0 }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 12 }}>
              <thead style={{ position: 'sticky', top: 0, background: '#f1f5f9', zIndex: 1 }}>
                <tr>
                  <th style={th}>_id</th>
                  {scored && <th style={{ ...th, textAlign: 'right' }}>score</th>}
                  {columns.map((c) => <th key={c} style={th}>{c}</th>)}
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr><td style={td} colSpan={columns.length + 1 + (scored ? 1 : 0)}>불러오는 중…</td></tr>
                ) : docs.hits.length === 0 ? (
                  <tr><td style={td} colSpan={columns.length + 1 + (scored ? 1 : 0)}>문서가 없습니다.</td></tr>
                ) : docs.hits.map((h) => (
                  <tr key={h.id} onClick={() => openDetail(h.id)} style={{ cursor: 'pointer', borderTop: '1px solid #eef2f7' }}
                      onMouseEnter={(e) => (e.currentTarget.style.background = '#f8fafc')}
                      onMouseLeave={(e) => (e.currentTarget.style.background = '')}>
                    <td style={{ ...td, color: '#2563eb', whiteSpace: 'nowrap' }}>{h.id}</td>
                    {scored && <td style={{ ...td, textAlign: 'right', color: '#b45309', fontWeight: 600 }}>{typeof h.score === 'number' ? h.score.toFixed(3) : '-'}</td>}
                    {columns.map((c) => <td key={c} style={td}>{cellStr(h.source[c])}</td>)}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* 페이지네이션 */}
          {docs.total > SIZE && (
            <div style={{ display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', fontSize: 12 }}>
              <button onClick={() => goPage(page - 1)} disabled={page <= 0} style={pgBtn(page <= 0)}>이전</button>
              <span>{page + 1} / {totalPages}</span>
              <button onClick={() => goPage(page + 1)} disabled={page + 1 >= totalPages} style={pgBtn(page + 1 >= totalPages)}>다음</button>
            </div>
          )}
        </>
      )}

      {/* 문서 상세 다이얼로그 (embedding 제외 전체 필드) */}
      {detail && (
        <div onClick={() => setDetail(null)}
             style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.5)', zIndex: 1000, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 20 }}>
          <div onClick={(e) => e.stopPropagation()}
               style={{ background: '#fff', borderRadius: 10, width: 'min(880px, 96vw)', maxHeight: '88vh', display: 'flex', flexDirection: 'column', border: '1px solid #e2e8f0' }}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '10px 14px', borderBottom: '1px solid #eee' }}>
              <span style={{ fontSize: 12.5, fontWeight: 700, wordBreak: 'break-all' }}>[{sel}] {detail.id}</span>
              <button onClick={() => setDetail(null)} style={{ background: 'none', border: 'none', fontSize: 20, cursor: 'pointer', color: '#64748b', lineHeight: 1 }}>×</button>
            </div>
            <div style={{ overflow: 'auto', padding: 14 }}>
              {detailLoading ? (
                <div style={{ fontSize: 12, color: '#64748b' }}>불러오는 중…</div>
              ) : (
                <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 12.5, fontFamily: 'ui-monospace, Menlo, monospace' }}>
                  <tbody>
                    {companyFirst(Object.entries(detail.data)).map(([key, val]) => (
                      <tr key={key} style={{ borderTop: '1px solid #eef2f7', verticalAlign: 'top' }}>
                        <td style={{ padding: '6px 8px', color: '#2563eb', fontWeight: 700, whiteSpace: 'nowrap' }}>{key}</td>
                        <td style={{ padding: '6px 8px', whiteSpace: 'pre-wrap', wordBreak: 'break-word' }}>
                          {typeof val === 'object' ? JSON.stringify(val, null, 2) : String(val)}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

const ctrl: React.CSSProperties = { fontSize: 12, padding: '5px 8px', borderRadius: 7, border: '1px solid var(--border-color, #ddd)', background: 'var(--card-bg, #fff)', color: 'var(--text-color, #222)' };
const th: React.CSSProperties = { textAlign: 'left', padding: '7px 9px', fontWeight: 700, borderBottom: '1px solid #e2e8f0', whiteSpace: 'nowrap' };
const td: React.CSSProperties = { padding: '6px 9px', verticalAlign: 'top', maxWidth: 240, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' };
const pgBtn = (disabled: boolean): React.CSSProperties => ({
  padding: '5px 12px', borderRadius: 7, border: '1px solid var(--border-color, #ddd)',
  background: disabled ? '#f1f5f9' : '#fff', color: disabled ? '#94a3b8' : '#222',
  cursor: disabled ? 'not-allowed' : 'pointer',
});
