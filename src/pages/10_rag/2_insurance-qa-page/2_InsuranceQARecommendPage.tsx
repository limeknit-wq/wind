import { useState } from 'react';
import {
  ragApi,
  type RecommendCompany,
  type RecommendAnalysisMeta,
  type RecommendSearchMeta,
} from '../../../api/rag';
import { useFontScale } from '../../../hooks/useFontScale';
import FontSizeControl from '../../../components/shared/FontSizeControl';

interface AnalyzeResult {
  query: string;
  unigrams: string[];
  phrases: string[];
  total_companies: number;
  total_docs: number;
  companies: RecommendCompany[];
  searchMeta: RecommendSearchMeta | null;
  analysisMeta: RecommendAnalysisMeta | null;
}

export default function InsuranceQARecommendPage() {
  const [query, setQuery] = useState('');
  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState<AnalyzeResult | null>(null);
  const [answer, setAnswer] = useState('');
  const [streaming, setStreaming] = useState(false);
  const [error, setError] = useState('');
  const [expanded, setExpanded] = useState<Set<string>>(new Set());

  // 본문 글자 크기 (localStorage 영속화)
  const {
    scale: fontScale,
    increase: increaseFont,
    decrease: decreaseFont,
    reset: resetFont,
  } = useFontScale('fontScale:insuranceQARecommend', 1);

  const handleSearch = async () => {
    const q = query.trim();
    if (!q || loading) return;
    setLoading(true);
    setStreaming(false);
    setError('');
    setResult(null);
    setAnswer('');
    setExpanded(new Set());
    try {
      for await (const ev of ragApi.recommendAnalyzeStream(q, 3, true)) {
        if (ev.type === 'meta') {
          setResult({
            query: ev.query,
            unigrams: ev.unigrams,
            phrases: ev.phrases,
            total_companies: ev.total_companies,
            total_docs: ev.total_docs,
            companies: ev.companies,
            searchMeta: ev.search_meta ?? null,
            analysisMeta: ev.analysis_meta,
          });
          setLoading(false);
          setStreaming(true);
        } else if (ev.type === 'token') {
          setAnswer(prev => prev + ev.token);
        } else if (ev.type === 'done') {
          setStreaming(false);
        }
      }
    } catch {
      setError('검색 중 오류가 발생했습니다.');
    }
    setLoading(false);
    setStreaming(false);
  };

  const toggleDoc = (filename: string) => {
    setExpanded(prev => {
      const next = new Set(prev);
      if (next.has(filename)) next.delete(filename);
      else next.add(filename);
      return next;
    });
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
      {/* 검색 입력 */}
      <div
        style={{
          display: 'flex',
          gap: 6,
          padding: '10px 12px',
          borderBottom: '1px solid var(--border-primary)',
          background: 'var(--bg-secondary)',
          alignItems: 'center',
        }}
      >
        <input
          value={query}
          onChange={e => setQuery(e.target.value)}
          onKeyDown={e => e.key === 'Enter' && handleSearch()}
          placeholder='검색 키워드 입력 (예: "대장암", "뇌출혈 진단비")'
          disabled={loading || streaming}
          style={{
            flex: 1,
            padding: '6px 10px',
            border: '1px solid var(--border-input)',
            borderRadius: 4,
            fontSize: 12,
            outline: 'none',
          }}
        />
        <button
          onClick={handleSearch}
          disabled={loading || streaming || !query.trim()}
          style={{
            padding: '6px 16px',
            border: 'none',
            borderRadius: 4,
            fontSize: 12,
            background:
              loading || streaming || !query.trim()
                ? 'var(--border-input)'
                : 'var(--accent)',
            color: 'var(--text-on-accent)',
            cursor:
              loading || streaming || !query.trim() ? 'default' : 'pointer',
          }}
        >
          검색
        </button>
        <FontSizeControl
          scale={fontScale}
          onIncrease={increaseFont}
          onDecrease={decreaseFont}
          onReset={resetFont}
          title="본문 글자 크기"
        />
      </div>

      {/* 결과 영역 (본문 글자 크기 적용) */}
      <div
        style={{
          flex: 1,
          overflow: 'auto',
          padding: '12px 16px',
          zoom: fontScale,
        } as React.CSSProperties}
      >
        {loading && (
          <div style={{ color: 'var(--text-muted)', fontSize: 12 }}>검색 중...</div>
        )}
        {error && (
          <div style={{ color: 'var(--color-danger)', fontSize: 12 }}>{error}</div>
        )}
        {!loading && !error && !result && (
          <div style={{ color: 'var(--text-muted)', fontSize: 12 }}>
            키워드를 입력하면 해당 키워드를 보장하는 약관을 보험사별로 묶어 보여주고,
            LLM 이 보장 내용을 비교 분석해 답변합니다.
          </div>
        )}
        {result && (
          <div>
            {/* 요약 */}
            <div
              style={{
                marginBottom: 12,
                padding: '8px 12px',
                background: 'var(--bg-secondary)',
                border: '1px solid var(--border-primary)',
                borderRadius: 6,
                fontSize: 12,
                color: 'var(--text-secondary)',
                display: 'flex',
                gap: 8,
                flexWrap: 'wrap',
                alignItems: 'center',
              }}
            >
              <span>
                <span style={{ color: 'var(--text-primary)', fontWeight: 600 }}>{result.query}</span>
                {' → '}
                <span style={{ color: 'var(--accent)', fontWeight: 600 }}>
                  {result.total_companies}개 보험사
                </span>
                {' / '}
                <span style={{ color: 'var(--accent)', fontWeight: 600 }}>
                  {result.total_docs}개 약관
                </span>
              </span>
              {result.unigrams.length > 0 && (
                <span style={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
                  {result.unigrams.map(u => (
                    <span
                      key={`u-${u}`}
                      style={{
                        fontSize: 10,
                        padding: '1px 6px',
                        borderRadius: 8,
                        background: 'var(--accent-light)',
                        color: 'var(--accent)',
                      }}
                    >
                      {u}
                    </span>
                  ))}
                  {result.phrases.map(p => (
                    <span
                      key={`p-${p}`}
                      style={{
                        fontSize: 10,
                        padding: '1px 6px',
                        borderRadius: 8,
                        background: 'var(--accent-light)',
                        color: 'var(--color-warning)',
                        fontWeight: 600,
                      }}
                    >
                      {p}
                    </span>
                  ))}
                </span>
              )}
            </div>

            {/* 파이프라인 흐름 (Step1 ~ Step3) */}
            {result.searchMeta && (
              <div
                style={{
                  marginBottom: 12,
                  padding: '8px 12px',
                  background: 'var(--bg-secondary)',
                  border: '1px solid var(--border-primary)',
                  borderRadius: 6,
                  fontSize: 11,
                  color: 'var(--text-secondary)',
                  lineHeight: 1.8,
                }}
              >
                {/* Step 1: 하이브리드 검색 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step1.</span>{' '}
                  하이브리드 검색
                </div>
                <div style={{ paddingLeft: 12, color: 'var(--text-secondary)' }}>
                  <div>
                    <span style={{ color: 'var(--accent)', fontWeight: 500 }}>KNN</span>
                    <span style={{ color: 'var(--text-muted)' }}> k={result.searchMeta.knn_k}</span>
                    {' → '}
                    {result.searchMeta.knn_hits.length > 0 ? (
                      <span>
                        {result.searchMeta.knn_hits.slice(0, 5).map((kh, ki) => (
                          <span key={ki}>
                            {ki > 0 && ', '}
                            <span
                              title={`${kh.doc_title || kh.filename} · p${kh.page}`}
                              style={{ color: 'var(--text-primary)', fontWeight: 500 }}
                            >
                              p{kh.page}
                            </span>
                            <span
                              style={{
                                color: 'var(--accent)',
                                fontFamily: 'monospace',
                                fontSize: 10,
                              }}
                            >
                              {' '}
                              ({kh.score.toFixed(4)})
                            </span>
                          </span>
                        ))}
                        {result.searchMeta.knn_hits.length > 5 && (
                          <span style={{ color: 'var(--text-muted)' }}>
                            {' '}+ {result.searchMeta.knn_hits.length - 5}건
                          </span>
                        )}
                      </span>
                    ) : (
                      <span style={{ color: 'var(--text-muted)' }}>
                        {result.searchMeta.knn_k === 0 ? '미사용 (임베딩 실패)' : '-'}
                      </span>
                    )}
                  </div>
                  <div>
                    <span style={{ color: 'var(--color-warning)', fontWeight: 500 }}>키워드</span>
                    <span style={{ color: 'var(--text-muted)' }}>
                      {' '}
                      {result.searchMeta.keyword_doc_count}개 약관 /{' '}
                      {result.searchMeta.keyword_total_chunks}개 청크
                    </span>
                    {result.searchMeta.keyword_top_docs.length > 0 && (
                      <>
                        {' → '}
                        {result.searchMeta.keyword_top_docs.map((kd, i) => (
                          <span key={i}>
                            {i > 0 && ', '}
                            <span
                              title={kd.filename}
                              style={{ color: 'var(--text-primary)', fontWeight: 500 }}
                            >
                              {kd.doc_title || kd.filename}
                            </span>
                            <span
                              style={{
                                color: 'var(--color-warning)',
                                fontFamily: 'monospace',
                                fontSize: 10,
                              }}
                            >
                              {' '}
                              ({kd.chunk_count})
                            </span>
                          </span>
                        ))}
                      </>
                    )}
                  </div>
                </div>
                <div style={{ color: 'var(--text-muted)', paddingLeft: 2 }}>↓</div>

                {/* Step 2: 회사/약관별 그룹화 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step2.</span>{' '}
                  회사/약관별 그룹화
                  {' → '}
                  <span style={{ color: 'var(--text-primary)', fontWeight: 500 }}>
                    {result.total_companies}개 보험사 / {result.total_docs}개 약관
                  </span>
                </div>
                <div style={{ color: 'var(--text-muted)', paddingLeft: 2 }}>↓</div>

                {/* Step 3: LLM 답변 생성 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step3.</span>{' '}
                  LLM 답변 생성
                  {result.analysisMeta && ` (${result.analysisMeta.model})`}
                  {result.analysisMeta && (
                    <span
                      style={{
                        marginLeft: 6,
                        fontSize: 11,
                        padding: '1px 8px',
                        borderRadius: 8,
                        background: 'var(--accent-light)',
                        color: 'var(--accent)',
                        fontWeight: 600,
                        fontFamily: 'monospace',
                      }}
                    >
                      {result.analysisMeta.context_chars.toLocaleString()}자 전달
                    </span>
                  )}
                  {result.analysisMeta && (
                    <span style={{ marginLeft: 6, color: 'var(--text-muted)' }}>
                      · 검색 {result.analysisMeta.total_retrieved_docs}개 →
                      {' '}LLM {result.analysisMeta.included_docs}개 전달
                      {result.analysisMeta.filtered_out_docs > 0 && (
                        <>
                          {' '}(상한 {result.analysisMeta.max_docs}개 /{' '}
                          <span style={{ color: 'var(--color-warning)' }}>
                            {result.analysisMeta.filtered_out_docs}개 필터링
                          </span>
                          )
                        </>
                      )}
                    </span>
                  )}
                </div>
                {result.analysisMeta?.included_docs_detail &&
                  result.analysisMeta.included_docs_detail.length > 0 && (
                    <div style={{ paddingLeft: 12, marginTop: 2 }}>
                      {result.analysisMeta.included_docs_detail.map((id, i) => (
                        <div
                          key={i}
                          style={{
                            display: 'flex',
                            alignItems: 'baseline',
                            gap: 6,
                            fontSize: 11,
                            color: 'var(--text-secondary)',
                            lineHeight: 1.6,
                            flexWrap: 'wrap',
                          }}
                        >
                          <span
                            style={{
                              color: 'var(--text-muted)',
                              fontFamily: 'monospace',
                              minWidth: 18,
                              textAlign: 'right',
                            }}
                          >
                            {i + 1}.
                          </span>
                          <span
                            style={{
                              color: 'var(--accent)',
                              fontWeight: 500,
                              fontSize: 10,
                            }}
                          >
                            [{id.company}]
                          </span>
                          <span
                            style={{
                              color: 'var(--text-primary)',
                              fontWeight: 500,
                              overflow: 'hidden',
                              textOverflow: 'ellipsis',
                              whiteSpace: 'nowrap',
                              maxWidth: 280,
                            }}
                          >
                            {id.doc_title || id.filename}
                          </span>
                          <span
                            style={{
                              color: 'var(--text-muted)',
                              fontFamily: 'monospace',
                              fontSize: 10,
                            }}
                          >
                            {id.filename}
                          </span>
                          <span style={{ color: 'var(--text-muted)' }}>
                            pages{' '}
                            {id.pages.map((p, pi) => (
                              <span key={pi}>
                                {pi > 0 && ', '}
                                <span
                                  style={{
                                    color: 'var(--accent)',
                                    fontFamily: 'monospace',
                                    fontWeight: 500,
                                  }}
                                >
                                  p{p}
                                </span>
                              </span>
                            ))}
                          </span>
                        </div>
                      ))}
                    </div>
                  )}
                {result.analysisMeta?.system_prompt && result.analysisMeta?.user_prompt && (
                  <details style={{ marginLeft: 2, marginTop: 2 }}>
                    <summary
                      style={{
                        cursor: 'pointer',
                        color: 'var(--text-muted)',
                        padding: '2px 0',
                      }}
                    >
                      LLM 프롬프트 보기
                    </summary>
                    <div style={{ marginTop: 4 }}>
                      <div
                        style={{
                          padding: '6px 10px',
                          marginBottom: 4,
                          background: 'var(--bg-primary)',
                          borderRadius: 4,
                          border: '1px solid var(--border-primary)',
                        }}
                      >
                        <div
                          style={{
                            fontWeight: 600,
                            marginBottom: 4,
                            color: 'var(--accent)',
                          }}
                        >
                          System
                        </div>
                        <div
                          style={{
                            color: 'var(--text-secondary)',
                            lineHeight: 1.5,
                            whiteSpace: 'pre-wrap',
                          }}
                        >
                          {result.analysisMeta.system_prompt}
                        </div>
                      </div>
                      <div
                        style={{
                          padding: '6px 10px',
                          background: 'var(--bg-primary)',
                          borderRadius: 4,
                          border: '1px solid var(--border-primary)',
                        }}
                      >
                        <div
                          style={{
                            fontWeight: 600,
                            marginBottom: 4,
                            color: 'var(--accent)',
                          }}
                        >
                          User
                        </div>
                        <div
                          style={{
                            color: 'var(--text-secondary)',
                            lineHeight: 1.5,
                            whiteSpace: 'pre-wrap',
                          }}
                        >
                          {result.analysisMeta.user_prompt}
                        </div>
                      </div>
                    </div>
                  </details>
                )}
              </div>
            )}

            {/* LLM 비교 분석 답변 */}
            {(answer || streaming) && (
              <div
                style={{
                  marginBottom: 12,
                  padding: '10px 14px',
                  background: 'var(--bg-primary)',
                  border: '1px solid var(--accent)',
                  borderRadius: 6,
                }}
              >
                <div
                  style={{
                    display: 'flex',
                    alignItems: 'center',
                    gap: 8,
                    marginBottom: 6,
                    fontSize: 11,
                    color: 'var(--accent)',
                    fontWeight: 600,
                  }}
                >
                  <span>🤖 보장 비교 분석</span>
                  {streaming && (
                    <span style={{ color: 'var(--text-muted)', fontWeight: 400 }}>
                      생성 중...
                    </span>
                  )}
                  {!streaming && result.analysisMeta && (
                    <span style={{ color: 'var(--text-muted)', fontWeight: 400 }}>
                      {result.analysisMeta.model} · {result.analysisMeta.included_docs}개 약관 참조
                    </span>
                  )}
                </div>
                <div
                  style={{
                    whiteSpace: 'pre-wrap',
                    fontSize: 12,
                    lineHeight: 1.7,
                    color: 'var(--text-primary)',
                  }}
                >
                  {answer}
                  {streaming && (
                    <span
                      style={{
                        display: 'inline-block',
                        width: 6,
                        height: 12,
                        background: 'var(--accent)',
                        marginLeft: 2,
                        verticalAlign: 'text-bottom',
                        animation: 'blink 1s infinite',
                      }}
                    />
                  )}
                </div>
              </div>
            )}

            {/* 결과 없음 */}
            {result.companies.length === 0 && (
              <div style={{ color: 'var(--text-muted)', fontSize: 12 }}>
                매칭되는 약관이 없습니다.
              </div>
            )}

            {/* 보험사 카드 리스트 */}
            {result.companies.map(company => (
              <div
                key={company.company}
                style={{
                  marginBottom: 12,
                  border: '1px solid var(--border-primary)',
                  borderRadius: 6,
                  overflow: 'hidden',
                  background: 'var(--bg-primary)',
                }}
              >
                {/* 회사 헤더 */}
                <div
                  style={{
                    padding: '8px 12px',
                    background: 'var(--bg-secondary)',
                    borderBottom: '1px solid var(--border-primary)',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    fontSize: 12,
                  }}
                >
                  <span style={{ fontWeight: 600, color: 'var(--text-primary)' }}>
                    {company.company}
                  </span>
                  <span
                    style={{
                      fontSize: 11,
                      padding: '1px 8px',
                      borderRadius: 10,
                      background: 'var(--accent-light)',
                      color: 'var(--accent)',
                      fontWeight: 600,
                    }}
                  >
                    {company.doc_count}개 약관
                  </span>
                </div>

                {/* 약관 리스트 */}
                <div>
                  {company.docs.map(doc => {
                    const isOpen = expanded.has(doc.filename);
                    return (
                      <div
                        key={doc.filename}
                        style={{ borderBottom: '1px solid var(--border-secondary)' }}
                      >
                        <div
                          onClick={() => toggleDoc(doc.filename)}
                          style={{
                            padding: '8px 12px',
                            cursor: 'pointer',
                            fontSize: 12,
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'space-between',
                            gap: 8,
                          }}
                          onMouseEnter={e => (e.currentTarget.style.background = 'var(--bg-hover)')}
                          onMouseLeave={e => (e.currentTarget.style.background = 'transparent')}
                        >
                          <div style={{ flex: 1, minWidth: 0 }}>
                            <div
                              style={{
                                fontWeight: 500,
                                color: 'var(--text-primary)',
                                overflow: 'hidden',
                                textOverflow: 'ellipsis',
                                whiteSpace: 'nowrap',
                              }}
                            >
                              {doc.doc_title || doc.filename}
                            </div>
                            <div style={{ color: 'var(--text-muted)', fontSize: 11, marginTop: 2 }}>
                              {doc.chunk_count}개 청크 매칭 · {doc.filename}
                            </div>
                            {doc.matched_keywords && doc.matched_keywords.length > 0 && (
                              <div
                                style={{
                                  display: 'flex',
                                  flexWrap: 'wrap',
                                  gap: 3,
                                  marginTop: 4,
                                }}
                              >
                                {doc.matched_keywords.map((mk, k) => (
                                  <span
                                    key={k}
                                    style={{
                                      fontSize: 10,
                                      padding: '1px 6px',
                                      borderRadius: 8,
                                      background: 'var(--accent-light)',
                                      color: mk.is_phrase
                                        ? 'var(--color-warning)'
                                        : 'var(--accent)',
                                      border: mk.is_phrase
                                        ? '1px solid var(--border-primary)'
                                        : 'none',
                                      fontWeight: mk.is_phrase ? 600 : 400,
                                    }}
                                  >
                                    {mk.keyword} ×{mk.count}
                                  </span>
                                ))}
                              </div>
                            )}
                          </div>
                          <span
                            style={{
                              color: 'var(--accent)',
                              fontSize: 11,
                              whiteSpace: 'nowrap',
                            }}
                          >
                            보장 내역 {isOpen ? '▲' : '▼'}
                          </span>
                        </div>

                        {/* 보장 스니펫 */}
                        {isOpen && (
                          <div style={{ padding: '4px 12px 10px 12px', background: 'var(--bg-secondary)' }}>
                            {doc.coverage_snippets.length === 0 && (
                              <div style={{ fontSize: 11, color: 'var(--text-muted)' }}>
                                스니펫 없음
                              </div>
                            )}
                            {doc.coverage_snippets.map((s, i) => {
                              const badge =
                                s.matched_by === 'both'
                                  ? {
                                      label: 'KNN+키워드',
                                      bg: 'var(--accent-light)',
                                      fg: 'var(--color-success)',
                                    }
                                  : s.matched_by === 'knn'
                                    ? {
                                        label: 'KNN',
                                        bg: 'var(--accent-light)',
                                        fg: 'var(--accent)',
                                      }
                                    : {
                                        label: '키워드',
                                        bg: 'var(--accent-light)',
                                        fg: 'var(--color-warning)',
                                      };
                              return (
                                <div
                                  key={i}
                                  style={{
                                    marginTop: 6,
                                    padding: '6px 10px',
                                    background: 'var(--bg-primary)',
                                    border: '1px solid var(--border-secondary)',
                                    borderRadius: 4,
                                    fontSize: 11,
                                    color: 'var(--text-secondary)',
                                    lineHeight: 1.6,
                                  }}
                                >
                                  <div
                                    style={{
                                      display: 'flex',
                                      gap: 8,
                                      marginBottom: 4,
                                      fontSize: 10,
                                      color: 'var(--text-muted)',
                                      alignItems: 'center',
                                    }}
                                  >
                                    <span style={{ color: 'var(--accent)', fontWeight: 600 }}>
                                      p.{s.page}
                                    </span>
                                    <span style={{ fontFamily: 'monospace' }}>
                                      score {s.score.toFixed(3)}
                                    </span>
                                    <span
                                      style={{
                                        fontSize: 10,
                                        padding: '1px 6px',
                                        borderRadius: 8,
                                        background: badge.bg,
                                        color: badge.fg,
                                        fontWeight: 600,
                                      }}
                                    >
                                      {badge.label}
                                    </span>
                                  </div>
                                  <div style={{ whiteSpace: 'pre-wrap' }}>{s.text}</div>
                                </div>
                              );
                            })}
                          </div>
                        )}
                      </div>
                    );
                  })}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
