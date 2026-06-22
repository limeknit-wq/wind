import { useRef, useState } from 'react';
import ReactMarkdown, { type Components } from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { rootAskStream, linkifyCitations, fetchSourceDoc, type RootAskMeta, type RootAskPlan, type RootAskSource } from '../../../../api/rag';

interface Timing { meta?: number; first?: number; done?: number }

const ms = (v?: number) => (v == null ? '–' : `${(v / 1000).toFixed(2)}s`);

/** 개발용 디버그 패널 — 분석값·검색어·검색분포·타이밍·출처점수를 상세 표시(개발모드 전용). */
function DevPanel({ meta, timing }: { meta: RootAskMeta | null; timing: Timing | null }) {
  const a = meta?.analysis;
  // 출처 행 클릭 → OpenSearch 원본 문서(embedding 제외) 다이얼로그
  const [doc, setDoc] = useState<{ title: string; data: Record<string, unknown> } | null>(null);
  const [docLoading, setDocLoading] = useState(false);
  const openDoc = async (s: RootAskSource) => {
    if (!s.id) return;
    setDocLoading(true);
    setDoc({ title: `[${s.index}] ${s.location}`, data: {} });
    try {
      const d = await fetchSourceDoc(s.index, s.id);
      setDoc({ title: `[${s.index}] ${s.location}`, data: d });
    } catch (e) {
      setDoc({ title: '조회 실패', data: { error: e instanceof Error ? e.message : String(e) } });
    } finally {
      setDocLoading(false);
    }
  };
  const box: React.CSSProperties = { background: '#0f172a', color: '#cbd5e1', borderRadius: 8, padding: 12, fontSize: 11.5, lineHeight: 1.6, fontFamily: 'ui-monospace, Menlo, monospace' };
  const k: React.CSSProperties = { color: '#7dd3fc' };
  const tag = (t: string, on: boolean) => (
    <span style={{ padding: '1px 6px', borderRadius: 6, marginRight: 4, background: on ? '#166534' : '#3f3f46', color: on ? '#bbf7d0' : '#a1a1aa' }}>{t}={String(on)}</span>
  );
  return (
    <details open style={{ marginTop: 4 }}>
      <summary style={{ cursor: 'pointer', fontSize: 11, color: '#64748b', fontWeight: 600 }}>🛠 개발 정보 (DEV)</summary>
      <div style={{ ...box, marginTop: 6, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {/* 타이밍 */}
        <div>
          <span style={k}>⏱ 타이밍</span>{'  '}
          meta {ms(timing?.meta)} → 첫토큰 {ms(timing?.first)} → 완료 {ms(timing?.done)}
        </div>
        {/* rewriteQuery 분석 */}
        {a && (
          <div>
            <div><span style={k}>🧭 intent</span> {a.intent ?? '-'} {'  '}<span style={k}>coverage</span> {a.coverage ?? '-'} {'  '}<span style={k}>company</span> {a.company ?? '-'}</div>
            <div style={{ marginTop: 2 }}>
              {tag('needs_clause', !!a.needs_clause)}{tag('needs_web', !!a.needs_web)}{tag('refund_intent', !!a.refund_intent)}
            </div>
            {a.exclude && a.exclude.length > 0 && <div style={{ marginTop: 2 }}><span style={k}>🚫 exclude</span> {a.exclude.join(', ')}</div>}
            <div style={{ marginTop: 4 }}><span style={k}>kb_query</span> {a.kb_query ?? '-'}</div>
            {a.kb_query2 && <div><span style={k}>kb_query2</span> {a.kb_query2}</div>}
            {a.clause_query && <div><span style={k}>clause_query</span> {a.clause_query}</div>}
            {a.web_query && <div><span style={k}>web_query</span> {a.web_query}</div>}
          </div>
        )}
        {/* 호출 함수 + 검색 분포 */}
        <div>
          <div><span style={k}>🔧 tools</span> {meta?.tools.join(' → ') || '-'} {meta?.clause_count ? `(약관 ${meta.clause_count}건)` : ''}</div>
          <div><span style={k}>📊 hits</span> {meta?.hit_count ?? 0}건 {'  '}
            인덱스 {JSON.stringify(meta?.source_dist ?? {})} {'  '}
            종류 {JSON.stringify(meta?.doc_type_dist ?? {})}
          </div>
        </div>
        {/* 출처 점수 테이블 */}
        {meta && meta.sources.length > 0 && (
          <div>
            <span style={k}>🎯 출처 점수 (top {meta.sources.length})</span>
            <table style={{ width: '100%', borderCollapse: 'collapse', marginTop: 4 }}>
              <thead><tr style={{ color: '#94a3b8' }}>
                <th style={{ textAlign: 'left', padding: '2px 4px' }}>#</th>
                <th style={{ textAlign: 'right', padding: '2px 4px' }}>score</th>
                <th style={{ textAlign: 'left', padding: '2px 4px' }}>index</th>
                <th style={{ textAlign: 'left', padding: '2px 4px' }}>doc_type</th>
                <th style={{ textAlign: 'left', padding: '2px 4px' }}>location</th>
              </tr></thead>
              <tbody>
                {meta.sources.map((s, i) => (
                  <tr
                    key={i}
                    onClick={() => openDoc(s)}
                    title={s.id ? '클릭: OpenSearch 원본 데이터 보기' : ''}
                    style={{ borderTop: '1px solid #1e293b', cursor: s.id ? 'pointer' : 'default' }}
                  >
                    <td style={{ padding: '2px 4px' }}>{i + 1}</td>
                    <td style={{ padding: '2px 4px', textAlign: 'right', color: '#fde68a' }}>{s.score}</td>
                    <td style={{ padding: '2px 4px' }}>{s.index}</td>
                    <td style={{ padding: '2px 4px', color: '#a5b4fc' }}>{s.doc_type || '-'}</td>
                    <td style={{ padding: '2px 4px', textDecoration: s.id ? 'underline dotted' : 'none' }}>{s.location}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* 출처 원본 데이터 다이얼로그 (embedding 제외) */}
      {doc && (
        <div
          onClick={() => setDoc(null)}
          style={{
            position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.55)', zIndex: 1000,
            display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 20,
          }}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            style={{
              background: '#0f172a', color: '#e2e8f0', borderRadius: 10, width: 'min(820px, 96vw)',
              maxHeight: '86vh', display: 'flex', flexDirection: 'column', border: '1px solid #334155',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '10px 14px', borderBottom: '1px solid #1e293b' }}>
              <span style={{ fontSize: 12.5, fontWeight: 700, color: '#7dd3fc', wordBreak: 'break-all' }}>{doc.title}</span>
              <button onClick={() => setDoc(null)} style={{ background: 'none', border: 'none', color: '#94a3b8', fontSize: 18, cursor: 'pointer', lineHeight: 1 }}>×</button>
            </div>
            <div style={{ overflow: 'auto', padding: 14 }}>
              {docLoading ? (
                <div style={{ fontSize: 12, color: '#94a3b8' }}>불러오는 중…</div>
              ) : (
                <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 12, fontFamily: 'ui-monospace, Menlo, monospace' }}>
                  <tbody>
                    {Object.entries(doc.data).map(([key, val]) => (
                      <tr key={key} style={{ borderTop: '1px solid #1e293b', verticalAlign: 'top' }}>
                        <td style={{ padding: '5px 8px', color: '#7dd3fc', fontWeight: 700, whiteSpace: 'nowrap' }}>{key}</td>
                        <td style={{ padding: '5px 8px', whiteSpace: 'pre-wrap', wordBreak: 'break-word' }}>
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
    </details>
  );
}

/** 모홈식 답변 렌더링 — 마크다운 표/헤더/강조를 실제 UI 요소로. */
const mdComponents: Components = {
  table: (props) => (
    <div style={{ overflowX: 'auto', margin: '10px 0' }}>
      <table style={{ borderCollapse: 'collapse', width: '100%', fontSize: 12.5 }} {...props} />
    </div>
  ),
  thead: (props) => <thead style={{ background: '#f1f5f9' }} {...props} />,
  th: (props) => (
    <th style={{ border: '1px solid #e2e8f0', padding: '7px 10px', textAlign: 'left', fontWeight: 700, whiteSpace: 'nowrap' }} {...props} />
  ),
  td: (props) => (
    <td style={{ border: '1px solid #e2e8f0', padding: '7px 10px', verticalAlign: 'top' }} {...props} />
  ),
  h2: (props) => <h2 style={{ fontSize: 15, fontWeight: 700, margin: '14px 0 6px' }} {...props} />,
  h3: (props) => <h3 style={{ fontSize: 13.5, fontWeight: 700, margin: '12px 0 4px' }} {...props} />,
  p: (props) => <p style={{ margin: '6px 0' }} {...props} />,
  ul: (props) => <ul style={{ margin: '6px 0', paddingLeft: 20 }} {...props} />,
  ol: (props) => <ol style={{ margin: '6px 0', paddingLeft: 20 }} {...props} />,
  li: (props) => <li style={{ margin: '2px 0' }} {...props} />,
  strong: (props) => <strong style={{ fontWeight: 700 }} {...props} />,
  em: (props) => <em style={{ color: 'var(--text-muted, #64748b)' }} {...props} />,
  a: (props) => <a style={{ color: 'var(--primary-color, #2563eb)' }} target="_blank" rel="noreferrer" {...props} />,
};

/**
 * 루트 AI — 모홈식 답변 파이프라인(/api/root/ask) 직결 페이지.
 * 질문 1건 → searchKnowledgeBase(+약관/웹) → answer_kb 답변을 그대로 표시.
 */
export default function RootAIPage() {
  const [question, setQuestion] = useState('');
  const [loading, setLoading] = useState(false);
  const [plan, setPlan] = useState<RootAskPlan | null>(null);   // 검색 계획 — 검색 전 먼저 도착(모홈식)
  const [meta, setMeta] = useState<RootAskMeta | null>(null);   // 검색 결과(도구·출처) — 그다음
  const [answer, setAnswer] = useState('');                     // 스트리밍으로 누적되는 답변
  const [error, setError] = useState<string | null>(null);
  const [timing, setTiming] = useState<Timing | null>(null);    // 개발용 단계별 소요시간(ms)
  const abortRef = useRef<AbortController | null>(null);

  const ask = async () => {
    const q = question.trim();
    if (!q || loading) return;
    abortRef.current?.abort();
    const ctrl = new AbortController();
    abortRef.current = ctrl;
    setLoading(true);
    setError(null);
    setPlan(null);
    setMeta(null);
    setAnswer('');
    const t0 = performance.now();
    setTiming({});
    let firstSeen = false;
    let done = false;
    const finish = () => {
      if (!done) {
        done = true;
        setTiming((t) => ({ ...t, done: performance.now() - t0 }));
        setLoading(false);
      }
    };
    await rootAskStream(
      q,
      {
        onPlan: (p) => setPlan(p),   // 검색 전 계획 즉시 표시(모홈식)
        onMeta: (m) => { setMeta(m); setTiming((t) => ({ ...t, meta: performance.now() - t0 })); },
        onDelta: (txt) => {
          if (!firstSeen) { firstSeen = true; setTiming((t) => ({ ...t, first: performance.now() - t0 })); }
          setAnswer((prev) => prev + txt);   // 토큰 도착마다 이어붙여 실시간 렌더
        },
        onDone: finish,
        onError: (msg) => { setError(msg); finish(); },
      },
      ctrl.signal,
    );
    finish();
  };

  const onKeyDown = (e: React.KeyboardEvent<HTMLTextAreaElement>) => {
    if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) {
      e.preventDefault();
      ask();
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', gap: 12, padding: 16 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <span style={{ fontWeight: 700, fontSize: 15 }}>루트 AI</span>
        <span style={{ fontSize: 12, color: 'var(--text-muted)' }}>
          보험 영업비서 — 담보·상품·약관 무엇이든 물어보세요.
        </span>
      </div>

      <div style={{ display: 'flex', gap: 8, alignItems: 'flex-end' }}>
        <textarea
          value={question}
          onChange={(e) => setQuestion(e.target.value)}
          onKeyDown={onKeyDown}
          placeholder='예) 운전자보험 자동차부상치료비 어디가 좋아? (Ctrl/⌘+Enter 전송)'
          rows={2}
          style={{
            flex: 1, resize: 'vertical', padding: '10px 12px', fontSize: 13,
            borderRadius: 8, border: '1px solid var(--border-color, #ddd)', lineHeight: 1.5,
          }}
        />
        <button
          onClick={ask}
          disabled={loading || !question.trim()}
          style={{
            padding: '10px 18px', fontSize: 13, fontWeight: 600, borderRadius: 8, border: 'none',
            cursor: loading || !question.trim() ? 'not-allowed' : 'pointer',
            background: loading || !question.trim() ? '#bbb' : 'var(--primary-color, #2563eb)',
            color: '#fff', whiteSpace: 'nowrap',
          }}
        >
          {loading ? '검색 중…' : '질문'}
        </button>
      </div>

      {error && (
        <div style={{ color: '#dc2626', fontSize: 13 }}>오류: {error}</div>
      )}

      {loading && !answer && (
        <div style={{ color: 'var(--text-muted)', fontSize: 13 }}>
          {!plan ? '🧭 질문을 분석하고 있습니다…' : !meta ? '🔍 영업자료를 검색하고 있습니다…' : '✍️ 답변을 생성하고 있습니다…'}
        </div>
      )}

      {(plan || meta || answer) && (
        <div style={{ flex: 1, overflow: 'auto', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {/* 모홈식 검색 계획 — 검색 전에 먼저 표시 */}
          {plan && (
            <div style={{ fontSize: 12, background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: 8, padding: '8px 12px', lineHeight: 1.7 }}>
              <span style={{ fontWeight: 700, color: '#475569' }}>🔍 검색 계획</span>{'  '}
              {plan.coverage && <span style={{ background: '#fef3c7', color: '#92400e', padding: '1px 7px', borderRadius: 8, marginRight: 6 }}>{plan.coverage}</span>}
              {plan.intent && <span style={{ color: '#64748b' }}>· {plan.intent}</span>}
              {plan.exclude && plan.exclude.length > 0 && <span style={{ color: '#dc2626', marginLeft: 6 }}>🚫 {plan.exclude.join(', ')}</span>}
              <div style={{ marginTop: 4, color: '#334155' }}>
                <span style={{ color: '#94a3b8' }}>검색어</span> {plan.kb_query}
                {plan.kb_query2 && <span style={{ color: '#94a3b8' }}> ＋ {plan.kb_query2}</span>}
              </div>
              <div style={{ marginTop: 2, display: 'flex', gap: 5, flexWrap: 'wrap' }}>
                {plan.tools.map((t) => (
                  <span key={t} style={{ background: '#eef2ff', color: '#3730a3', padding: '1px 7px', borderRadius: 8, fontSize: 11 }}>{t}</span>
                ))}
              </div>
            </div>
          )}

          {meta && (
            <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', fontSize: 11 }}>
              {meta.tools.map((t) => (
                <span key={t} style={{ background: '#eef2ff', color: '#3730a3', padding: '2px 8px', borderRadius: 10 }}>{t}</span>
              ))}
              {meta.web_used && <span style={{ background: '#ecfeff', color: '#0e7490', padding: '2px 8px', borderRadius: 10 }}>🌐 웹</span>}
              {meta.clause_used && <span style={{ background: '#f0fdf4', color: '#166534', padding: '2px 8px', borderRadius: 10 }}>📑 약관</span>}
            </div>
          )}

          {answer && (
            <div
              style={{
                wordBreak: 'break-word', fontSize: 13, lineHeight: 1.7,
                background: 'var(--card-bg, #fafafa)', border: '1px solid var(--border-color, #eee)',
                borderRadius: 10, padding: 16,
              }}
            >
              <ReactMarkdown remarkPlugins={[remarkGfm]} components={mdComponents}>
                {linkifyCitations(answer)}
              </ReactMarkdown>
              {loading && <span style={{ opacity: 0.5 }}>▍</span>}
            </div>
          )}

          {meta && meta.sources.length > 0 && (
            <div style={{ fontSize: 11, color: 'var(--text-muted)' }}>
              <div style={{ fontWeight: 600, marginBottom: 4 }}>참고 자료 {meta.sources.length}건</div>
              {meta.sources.map((s, i) => (
                <div key={i}>· [{s.index}] {s.location} <span style={{ opacity: 0.6 }}>({s.score})</span></div>
              ))}
            </div>
          )}

          {/* 개발모드 전용 디버그 패널 — 빌드(prod)에선 자동 제외 */}
          {import.meta.env.DEV && (meta || timing) && <DevPanel meta={meta} timing={timing} />}
        </div>
      )}
    </div>
  );
}
