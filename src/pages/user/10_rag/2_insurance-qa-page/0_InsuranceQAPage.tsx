import { useState, useRef, useEffect, useCallback } from 'react';
import { ragApi, type ChatHistoryMessage, type DocPageResult, type QASourcePage, type QAPageDebug, type SearchMeta, type QAStreamMeta } from '../../../../api/rag';

type MessageRole = 'user' | 'assistant' | 'system';

interface ChatMessage {
  role: MessageRole;
  content: string;
  docs?: DocPageResult[];
  sources?: QASourcePage[];
  hitPages?: number[];
  expandedPages?: number[];
  filteredOutPages?: number[];
  pageSimilarities?: Record<string, number>;
  anchorSimilarities?: Record<string, number>;
  anchorPageMap?: Record<string, number>;
  searchMeta?: SearchMeta;
  contextChars?: number;
  model?: string;
  debug?: QAPageDebug;
}

type Stage = 'search' | 'qa';

export default function InsuranceQAPage() {
  const [messages, setMessages] = useState<ChatMessage[]>([
    { role: 'system', content: '약관 검색어를 입력하세요. (예: "삼성생명 변액보험"). 비워두고 전송하면 전체 약관 목록이 표시됩니다.' },
  ]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [stage, setStage] = useState<Stage>('search');
  const [selectedDoc, setSelectedDoc] = useState<DocPageResult | null>(null);
  const [toast, setToast] = useState('');
  const [sourceInfo, setSourceInfo] = useState<{ source: string; index: string } | null>(null);
  const [qaHistory, setQaHistory] = useState<ChatHistoryMessage[]>([]);
  const bottomRef = useRef<HTMLDivElement>(null);
  const chatContainerRef = useRef<HTMLDivElement>(null);
  const isNearBottomRef = useRef(true);

  const handleScroll = useCallback(() => {
    const el = chatContainerRef.current;
    if (!el) return;
    isNearBottomRef.current = el.scrollHeight - el.scrollTop - el.clientHeight < 100;
  }, []);

  useEffect(() => {
    if (isNearBottomRef.current) {
      bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
    }
  }, [messages]);

  const addMessage = (msg: ChatMessage) => setMessages(prev => [...prev, msg]);

  const handleSend = async () => {
    if (loading) return;
    const text = input.trim();
    if (stage === 'qa' && !text) return;
    setInput('');

    if (stage === 'search') {
      await handleSearch(text);
    } else {
      await handleQA(text);
    }
  };

  const handleSearch = async (query: string) => {
    addMessage({ role: 'user', content: query || '(전체 목록 조회)' });
    setLoading(true);
    try {
      const isDev = import.meta.env.DEV;
      const { data } = await ragApi.singleDocs(query, isDev);
      setSourceInfo({ source: data.source, index: data.index });
      if (data.total === 0) {
        addMessage({ role: 'assistant', content: '일치하는 약관이 없습니다. 다른 키워드로 검색해 주세요.' });
      } else {
        addMessage({
          role: 'assistant',
          content: `${data.total}건의 약관을 찾았습니다. 약관을 선택하세요.`,
          docs: data.docs,
        });
      }
    } catch {
      addMessage({ role: 'assistant', content: '검색 중 오류가 발생했습니다.' });
    }
    setLoading(false);
  };

  const handleSelectDoc = (doc: DocPageResult) => {
    setSelectedDoc(doc);
    setStage('qa');
    setQaHistory([]);
    addMessage({ role: 'user', content: `"${doc.doc_title}" 선택` });
    addMessage({ role: 'system', content: `"${doc.doc_title}" 약관이 선택되었습니다. 질문을 입력하세요.` });
  };

  const handleQA = async (question: string) => {
    if (!selectedDoc) return;
    addMessage({ role: 'user', content: question });
    setLoading(true);

    // 스트리밍 메시지의 인덱스를 추적
    let streamMsgIdx: number | null = null;
    let fullAnswer = '';

    try {
      const isDev = import.meta.env.DEV;
      for await (const event of ragApi.singleQaStream(selectedDoc.filename, question, qaHistory, isDev)) {
        if (event.type === 'meta') {
          const meta = event as QAStreamMeta;
          // meta 이벤트 도착 시 빈 답변으로 메시지 추가 (파이프라인 정보 표시)
          setMessages(prev => {
            streamMsgIdx = prev.length;
            return [...prev, {
              role: 'assistant' as MessageRole,
              content: '',
              sources: meta.sources,
              hitPages: meta.hit_pages,
              expandedPages: meta.expanded_pages,
              filteredOutPages: meta.filtered_out_pages,
              pageSimilarities: meta.page_similarities,
              anchorSimilarities: meta.anchor_similarities,
              anchorPageMap: meta.anchor_page_map,
              searchMeta: meta.search_meta,
              contextChars: meta.context_chars,
              model: meta.model,
              debug: meta.debug,
            }];
          });
        } else if (event.type === 'token' && streamMsgIdx !== null) {
          fullAnswer += event.token;
          const currentAnswer = fullAnswer;
          const idx = streamMsgIdx;
          setMessages(prev => prev.map((m, i) =>
            i === idx ? { ...m, content: currentAnswer } : m
          ));
        }
      }

      setQaHistory(prev => [
        ...prev,
        { role: 'user', content: question },
        { role: 'assistant', content: fullAnswer },
      ]);
    } catch {
      if (streamMsgIdx !== null) {
        setMessages(prev => prev.map((m, i) =>
          i === streamMsgIdx ? { ...m, content: fullAnswer + '\n\n[스트리밍 오류 발생]' } : m
        ));
      } else {
        addMessage({ role: 'assistant', content: '답변 생성 중 오류가 발생했습니다.' });
      }
    }
    setLoading(false);
  };

  const handleReset = () => {
    setMessages([{ role: 'system', content: '약관 검색어를 입력하세요. (예: "삼성생명 변액보험"). 비워두고 전송하면 전체 약관 목록이 표시됩니다.' }]);
    setStage('search');
    setSelectedDoc(null);
    setInput('');
    setSourceInfo(null);
    setQaHistory([]);
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', position: 'relative' }}>
      {toast && (
        <div style={{
          position: 'absolute', top: 12, left: '50%', transform: 'translateX(-50%)',
          padding: '6px 16px', background: 'var(--accent)', color: 'var(--text-on-accent)', borderRadius: 6,
          fontSize: 12, zIndex: 100, whiteSpace: 'nowrap',
        }}>
          복사됨: {toast}
        </div>
      )}
      {/* 헤더 */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '8px 12px', borderBottom: '1px solid var(--border-primary)', background: 'var(--bg-secondary)' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
          <span style={{ fontWeight: 600, fontSize: 13 }}>약관 Q&A</span>
          <span style={{
            fontSize: 11,
            padding: '2px 8px',
            borderRadius: 10,
            background: stage === 'search' ? 'var(--accent-light)' : 'var(--accent-light)',
            color: stage === 'search' ? 'var(--accent)' : 'var(--color-success)',
          }}>
            {stage === 'search' ? '1단계: 약관 검색' : `2단계: Q&A - ${selectedDoc?.doc_title}`}
          </span>
          {sourceInfo && (
            <span
              title={`OpenSearch index: ${sourceInfo.index}`}
              style={{
                fontSize: 10,
                padding: '2px 8px',
                borderRadius: 10,
                background: 'var(--accent-light)',
                color: 'var(--accent)',
                border: '1px solid var(--border-primary)',
                fontFamily: 'monospace',
              }}
            >
              source: {sourceInfo.source}
            </span>
          )}
        </div>
        <button onClick={handleReset} style={{ fontSize: 11, padding: '3px 10px', border: '1px solid var(--border-input)', borderRadius: 3, background: 'var(--bg-primary)', cursor: 'pointer' }}>
          새 검색
        </button>
      </div>

      {/* 채팅 영역 */}
      <div ref={chatContainerRef} onScroll={handleScroll} style={{ flex: 1, overflow: 'auto', padding: '12px 16px' }}>
        {messages.map((msg, i) => (
          <div key={i} style={{ marginBottom: 12 }}>
            {/* 메시지 */}
            <div style={{
              display: 'flex',
              justifyContent: msg.role === 'user' ? 'flex-end' : 'flex-start',
            }}>
              <div style={{
                maxWidth: '80%',
                padding: '8px 12px',
                borderRadius: 8,
                fontSize: 12,
                lineHeight: 1.6,
                whiteSpace: 'pre-wrap',
                ...(msg.role === 'user'
                  ? { background: 'var(--accent)', color: 'var(--text-on-accent)' }
                  : msg.role === 'system'
                    ? { background: 'var(--bg-secondary)', color: 'var(--text-secondary)', fontSize: 11 }
                    : { background: 'var(--bg-secondary)', border: '1px solid var(--border-primary)', color: 'var(--text-primary)' }
                ),
              }}>
                {msg.content}
              </div>
            </div>

            {/* 약관 리스트 (1단계 결과) */}
            {msg.docs && (
              <div style={{ marginTop: 8, marginLeft: 4 }}>
                {msg.docs.map((doc, j) => (
                  <div
                    key={j}
                    onClick={() => handleSelectDoc(doc)}
                    style={{
                      padding: '8px 12px',
                      marginBottom: 4,
                      border: '1px solid var(--border-primary)',
                      borderRadius: 6,
                      cursor: 'pointer',
                      fontSize: 12,
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      background: 'var(--bg-primary)',
                      transition: 'background 0.15s',
                    }}
                    onMouseEnter={e => (e.currentTarget.style.background = 'var(--bg-hover)')}
                    onMouseLeave={e => (e.currentTarget.style.background = 'var(--bg-primary)')}
                  >
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6, flexWrap: 'wrap' }}>
                        <span style={{ fontWeight: 500 }}>{doc.doc_title}</span>
                        {typeof doc.vector_score === 'number' && doc.vector_score > 0 && (
                          <span
                            title={`KNN 최고 점수 (상위 ${doc.vector_hits ?? 0}건 중 최대)`}
                            style={{
                              fontSize: 10,
                              padding: '1px 6px',
                              borderRadius: 8,
                              background: 'var(--accent-light)',
                              color: 'var(--accent)',
                              border: '1px solid var(--border-primary)',
                              fontFamily: 'monospace',
                              fontWeight: 600,
                            }}
                          >
                            KNN {doc.vector_score.toFixed(3)}
                            {typeof doc.vector_hits === 'number' && doc.vector_hits > 0 && (
                              <span style={{ color: 'var(--accent)', fontWeight: 400 }}> · {doc.vector_hits}건</span>
                            )}
                          </span>
                        )}
                      </div>
                      <div style={{ color: 'var(--text-muted)', fontSize: 11, marginTop: 2 }}>
                        {doc.company} / {doc.chunk_count}개 청크 / {doc.filename}
                      </div>
                      {doc.matched_keywords && doc.matched_keywords.length > 0 && (
                        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 3, marginTop: 4 }}>
                          {doc.matched_keywords.map((mk, k) => (
                            <span key={k} style={{
                              fontSize: 10,
                              padding: '1px 6px',
                              borderRadius: 8,
                              background: mk.is_phrase ? 'var(--accent-light)' : 'var(--accent-light)',
                              color: mk.is_phrase ? 'var(--color-warning)' : 'var(--accent)',
                              border: mk.is_phrase ? '1px solid var(--border-primary)' : 'none',
                              fontWeight: mk.is_phrase ? 600 : 400,
                            }}>
                              {mk.keyword} <span style={{ color: mk.is_phrase ? 'var(--color-warning)' : 'var(--text-muted)' }}>×{mk.count}</span>
                            </span>
                          ))}
                        </div>
                      )}
                      {doc.vector_matches && doc.vector_matches.length > 0 && (
                        <div style={{ marginTop: 4, display: 'flex', flexDirection: 'column', gap: 2 }}>
                          {doc.vector_matches.map((vm, k) => (
                            <div
                              key={`vm-${k}`}
                              style={{
                                fontSize: 10,
                                padding: '3px 8px',
                                borderRadius: 6,
                                background: 'var(--accent-light)',
                                border: '1px solid var(--border-primary)',
                                color: 'var(--text-secondary)',
                                lineHeight: 1.5,
                                display: 'flex',
                                gap: 6,
                                alignItems: 'flex-start',
                              }}
                            >
                              <span
                                title="PDF 물리 페이지 번호"
                                style={{ color: 'var(--accent)', fontWeight: 600, flexShrink: 0 }}
                              >
                                p.{vm.page}
                              </span>
                              <span
                                style={{
                                  color: 'var(--accent)',
                                  fontFamily: 'monospace',
                                  flexShrink: 0,
                                }}
                              >
                                {vm.score.toFixed(3)}
                              </span>
                              <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                                {vm.text}
                              </span>
                            </div>
                          ))}
                        </div>
                      )}
                    </div>
                    <div style={{ display: 'flex', gap: 6, whiteSpace: 'nowrap', marginLeft: 8 }}>
                      <div
                        onClick={(e) => { e.stopPropagation(); navigator.clipboard.writeText(doc.filename); setToast(doc.filename); setTimeout(() => setToast(''), 2000); }}
                        style={{ color: 'var(--text-muted)', fontSize: 11, cursor: 'pointer' }}
                        onMouseEnter={e => (e.currentTarget.style.color = 'var(--text-primary)')}
                        onMouseLeave={e => (e.currentTarget.style.color = 'var(--text-muted)')}
                      >복사</div>
                      <div style={{ color: 'var(--accent)', fontSize: 11 }}>선택</div>
                    </div>
                  </div>
                ))}
              </div>
            )}

            {/* 파이프라인 흐름 + 근거 페이지 (2단계 QA 결과) */}
            {msg.sources && msg.sources.length > 0 && (
              <div style={{ marginTop: 6, marginLeft: 4, padding: '8px 12px', background: 'var(--bg-secondary)', borderRadius: 6, border: '1px solid var(--border-primary)', fontSize: 11, color: 'var(--text-secondary)', lineHeight: 1.8 }}>
                {/* Step 1: 하이브리드 검색 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step1.</span>{' '}
                  하이브리드 검색
                </div>
                {msg.searchMeta && (
                  <div style={{ paddingLeft: 12, color: 'var(--text-secondary)' }}>
                    <div>
                      <span style={{ color: 'var(--accent)', fontWeight: 500 }}>KNN</span>
                      <span style={{ color: 'var(--text-muted)' }}> k={msg.searchMeta.knn_k}</span>
                      {' → '}
                      {msg.searchMeta.knn_pages && msg.searchMeta.knn_pages.length > 0
                        ? msg.searchMeta.knn_pages.map((kp, ki) => (
                            <span key={ki}>
                              {ki > 0 && ', '}
                              <span style={{ color: 'var(--text-primary)', fontWeight: 500 }}>p{kp.page}</span>
                              <span style={{ color: 'var(--accent)', fontFamily: 'monospace', fontSize: 10 }}> ({kp.score.toFixed(4)})</span>
                            </span>
                          ))
                        : <span style={{ color: 'var(--text-muted)' }}>-</span>
                      }
                    </div>
                    <div>
                      <span style={{ color: 'var(--color-warning)', fontWeight: 500 }}>키워드</span>
                      <span style={{ color: 'var(--text-muted)' }}> top-{msg.searchMeta.keyword_k}</span>
                      {' → '}
                      {msg.searchMeta.keyword_pages && msg.searchMeta.keyword_pages.length > 0
                        ? <span style={{ color: 'var(--text-primary)', fontWeight: 500 }}>{msg.searchMeta.keyword_pages.map(p => `p${p}`).join(', ')}</span>
                        : <span style={{ color: 'var(--text-muted)' }}>-</span>
                      }
                    </div>
                  </div>
                )}
                <div style={{ color: 'var(--text-muted)', paddingLeft: 2 }}>↓</div>

                {/* Step 2: 페이지 확장 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step2.</span>{' '}
                  ±{msg.searchMeta?.page_expand ?? 2} 페이지 확장
                </div>
                {msg.pageSimilarities && Object.keys(msg.pageSimilarities).length > 0 && (
                  <div style={{ paddingLeft: 12, display: 'flex', flexWrap: 'wrap', gap: 3, marginTop: 2, marginBottom: 2 }}>
                    {[...new Set([...(msg.expandedPages || []), ...(msg.filteredOutPages || [])])]
                      .sort((a, b) => a - b)
                      .map(p => {
                        const sim = msg.pageSimilarities?.[String(p)];
                        const anchorSim = msg.anchorSimilarities?.[String(p)];
                        const anchorPage = msg.anchorPageMap?.[String(p)];
                        const isFiltered = msg.filteredOutPages?.includes(p);
                        const isKnnHit = msg.searchMeta?.knn_pages?.some(kp => kp.page === p);
                        const isAnchor = isKnnHit || anchorSim === 1.0;
                        return (
                          <span
                            key={p}
                            title={isAnchor
                              ? `앵커 페이지 (검색 히트)`
                              : anchorPage != null
                                ? `기준: p${anchorPage} / 앵커유사도: ${anchorSim?.toFixed(3) ?? '-'}`
                                : undefined
                            }
                            style={{
                              fontSize: 10,
                              padding: '2px 6px',
                              borderRadius: 8,
                              background: isFiltered ? 'var(--bg-secondary)' : isKnnHit ? 'var(--accent-light)' : 'var(--bg-secondary)',
                              color: isFiltered ? 'var(--color-danger)' : 'var(--text-primary)',
                              border: isFiltered ? '1px solid var(--color-danger)' : isKnnHit ? '1px solid var(--accent)' : '1px solid var(--border-primary)',
                              textDecoration: isFiltered ? 'line-through' : 'none',
                              fontFamily: 'monospace',
                              display: 'inline-flex',
                              flexDirection: 'column',
                              alignItems: 'center',
                              lineHeight: 1.3,
                            }}
                          >
                            <span>
                              p{p}
                              {sim != null && (
                                <span style={{ color: isFiltered ? 'var(--color-danger)' : 'var(--accent)', marginLeft: 2 }}>
                                  {sim.toFixed(2)}
                                </span>
                              )}
                              {isKnnHit && <span style={{ color: 'var(--accent)', marginLeft: 2 }}>★</span>}
                            </span>
                            {!isAnchor && anchorSim != null && (
                              <span style={{
                                fontSize: 9,
                                color: isFiltered ? 'var(--color-danger)' : 'var(--text-muted)',
                                opacity: isFiltered ? 0.6 : 0.8,
                              }}>
                                ←p{anchorPage} {anchorSim.toFixed(2)}
                              </span>
                            )}
                          </span>
                        );
                      })}
                  </div>
                )}
                <div style={{ color: 'var(--text-muted)', paddingLeft: 2 }}>↓</div>

                {/* Step 3: 유사도 필터링 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step3.</span>{' '}
                  유사도 필터링
                  {msg.searchMeta?.similarity_threshold != null && (
                    <span style={{ color: 'var(--text-muted)' }}> (threshold={msg.searchMeta.similarity_threshold})</span>
                  )}
                  {' → '}
                  <span style={{ color: 'var(--text-primary)', fontWeight: 500 }}>
                    {(msg.expandedPages || []).length}페이지 유지
                  </span>
                  {msg.filteredOutPages && msg.filteredOutPages.length > 0 && (
                    <span style={{ color: 'var(--color-danger)', marginLeft: 6 }}>
                      {msg.filteredOutPages.length}페이지 제외 ({msg.filteredOutPages.map(p => `p${p}`).join(', ')})
                    </span>
                  )}
                  {(!msg.filteredOutPages || msg.filteredOutPages.length === 0) && (
                    <span style={{ color: 'var(--text-muted)', marginLeft: 6 }}>제외 없음</span>
                  )}
                </div>
                <details style={{ marginLeft: 2, marginTop: 2, marginBottom: 2 }}>
                  <summary style={{ cursor: 'pointer', color: 'var(--text-muted)', padding: '2px 0' }}>
                    히트 청크 ({msg.sources.length}건)
                  </summary>
                  <div style={{ marginTop: 4 }}>
                    {msg.sources.map((src, j) => {
                      const badge = src.matched_by === 'both'
                        ? { label: 'KNN+키워드', bg: 'var(--accent-light)', fg: 'var(--color-success)' }
                        : src.matched_by === 'keyword'
                          ? { label: '키워드', bg: 'var(--accent-light)', fg: 'var(--color-warning)' }
                          : { label: 'KNN', bg: 'var(--accent-light)', fg: 'var(--accent)' };
                      return (
                        <div key={j} style={{ padding: '6px 10px', marginBottom: 4, background: 'var(--bg-primary)', borderRadius: 4, border: '1px solid var(--border-secondary)' }}>
                          <div style={{ fontWeight: 500, marginBottom: 2, color: 'var(--text-primary)', display: 'flex', alignItems: 'center', gap: 6 }}>
                            <span title="PDF 물리 페이지 번호">p.{src.page}</span>
                            <span style={{ color: 'var(--text-muted)', fontWeight: 400 }}>score: {src.score.toFixed(3)}</span>
                            <span style={{
                              fontSize: 10,
                              padding: '1px 6px',
                              borderRadius: 8,
                              background: badge.bg,
                              color: badge.fg,
                              fontWeight: 500,
                            }}>
                              {badge.label}
                            </span>
                          </div>
                          <div style={{ color: 'var(--text-secondary)', lineHeight: 1.5, whiteSpace: 'pre-wrap' }}>{src.text}</div>
                        </div>
                      );
                    })}
                  </div>
                </details>
                <div style={{ color: 'var(--text-muted)', paddingLeft: 2 }}>↓</div>

                {/* Step 4: LLM 답변 */}
                <div>
                  <span style={{ color: 'var(--accent)', fontWeight: 600 }}>Step4.</span> LLM 답변 생성
                  {(msg.model || msg.debug?.model) && ` (${msg.model || msg.debug?.model})`}
                  {(msg.contextChars ?? msg.debug?.context_chars) != null && (
                    <span style={{
                      marginLeft: 6,
                      fontSize: 11,
                      padding: '1px 8px',
                      borderRadius: 8,
                      background: 'var(--accent-light)',
                      color: 'var(--accent)',
                      fontWeight: 600,
                      fontFamily: 'monospace',
                    }}>
                      {(msg.contextChars ?? msg.debug?.context_chars)!.toLocaleString()}자 전달
                    </span>
                  )}
                </div>
                {msg.debug && (
                  <details style={{ marginLeft: 2, marginTop: 2 }}>
                    <summary style={{ cursor: 'pointer', color: 'var(--text-muted)', padding: '2px 0' }}>
                      LLM 프롬프트 보기
                    </summary>
                    <div style={{ marginTop: 4 }}>
                      <div style={{ padding: '6px 10px', marginBottom: 4, background: 'var(--bg-primary)', borderRadius: 4, border: '1px solid var(--border-primary)' }}>
                        <div style={{ fontWeight: 600, marginBottom: 4, color: 'var(--accent)' }}>System</div>
                        <div style={{ color: 'var(--text-secondary)', lineHeight: 1.5, whiteSpace: 'pre-wrap' }}>{msg.debug.system_prompt}</div>
                      </div>
                      <div style={{ padding: '6px 10px', background: 'var(--bg-primary)', borderRadius: 4, border: '1px solid var(--border-primary)' }}>
                        <div style={{ fontWeight: 600, marginBottom: 4, color: 'var(--accent)' }}>User</div>
                        <div style={{ color: 'var(--text-secondary)', lineHeight: 1.5, whiteSpace: 'pre-wrap' }}>{msg.debug.user_prompt}</div>
                      </div>
                    </div>
                  </details>
                )}
              </div>
            )}
          </div>
        ))}
        {loading && (
          <div style={{ display: 'flex', justifyContent: 'flex-start', marginBottom: 12 }}>
            <div style={{ padding: '8px 12px', background: 'var(--bg-secondary)', border: '1px solid var(--border-primary)', borderRadius: 8, fontSize: 12, color: 'var(--text-muted)' }}>
              응답 생성 중...
            </div>
          </div>
        )}
        <div ref={bottomRef} />
      </div>

      {/* 입력 영역 */}
      <div style={{ display: 'flex', gap: 6, padding: '8px 12px', borderTop: '1px solid var(--border-primary)', background: 'var(--bg-secondary)' }}>
        <input
          value={input}
          onChange={e => setInput(e.target.value)}
          onKeyDown={e => e.key === 'Enter' && handleSend()}
          placeholder={stage === 'search' ? '약관 검색어 입력 (비워두면 전체)...' : '질문 입력...'}
          disabled={loading}
          style={{ flex: 1, padding: '6px 10px', border: '1px solid var(--border-input)', borderRadius: 4, fontSize: 12, outline: 'none' }}
        />
        <button
          onClick={handleSend}
          disabled={loading || (stage === 'qa' && !input.trim())}
          style={{
            padding: '6px 16px',
            border: 'none',
            borderRadius: 4,
            fontSize: 12,
            background: loading || (stage === 'qa' && !input.trim()) ? 'var(--border-input)' : 'var(--accent)',
            color: 'var(--text-on-accent)',
            cursor: loading || (stage === 'qa' && !input.trim()) ? 'default' : 'pointer',
          }}
        >
          전송
        </button>
      </div>
    </div>
  );
}
