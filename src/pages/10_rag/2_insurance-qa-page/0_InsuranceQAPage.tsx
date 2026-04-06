import { useState, useRef, useEffect } from 'react';
import { ragApi, type ChatHistoryMessage, type DocPageResult, type QASourcePage, type QAPageDebug, type SearchMeta } from '../../../api/rag';

type MessageRole = 'user' | 'assistant' | 'system';

interface ChatMessage {
  role: MessageRole;
  content: string;
  docs?: DocPageResult[];
  sources?: QASourcePage[];
  hitPages?: number[];
  expandedPages?: number[];
  searchMeta?: SearchMeta;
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

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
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
      const { data } = await ragApi.searchDocsPage(query, isDev);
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
    try {
      const isDev = import.meta.env.DEV;
      const { data } = await ragApi.qaPage(selectedDoc.filename, question, qaHistory, isDev);
      setSourceInfo({ source: data.source, index: data.index });
      addMessage({
        role: 'assistant',
        content: data.answer,
        sources: data.sources,
        hitPages: data.hit_pages,
        expandedPages: data.expanded_pages,
        searchMeta: data.search_meta,
        debug: data.debug,
      });
      setQaHistory(prev => [
        ...prev,
        { role: 'user', content: question },
        { role: 'assistant', content: data.answer },
      ]);
    } catch {
      addMessage({ role: 'assistant', content: '답변 생성 중 오류가 발생했습니다.' });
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

  const formatPageRanges = (pages: number[]): string => {
    if (!pages || pages.length === 0) return '-';
    const sorted = [...pages].sort((a, b) => a - b);
    const ranges: string[] = [];
    let start = sorted[0];
    let prev = sorted[0];
    for (let i = 1; i < sorted.length; i++) {
      if (sorted[i] === prev + 1) {
        prev = sorted[i];
      } else {
        ranges.push(start === prev ? `p${start}` : `p${start}-${prev}`);
        start = sorted[i];
        prev = sorted[i];
      }
    }
    ranges.push(start === prev ? `p${start}` : `p${start}-${prev}`);
    return ranges.join(', ');
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', position: 'relative' }}>
      {toast && (
        <div style={{
          position: 'absolute', top: 12, left: '50%', transform: 'translateX(-50%)',
          padding: '6px 16px', background: '#333', color: '#fff', borderRadius: 6,
          fontSize: 12, zIndex: 100, whiteSpace: 'nowrap',
        }}>
          복사됨: {toast}
        </div>
      )}
      {/* 헤더 */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '8px 12px', borderBottom: '1px solid #e0e0e0', background: '#fafafa' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
          <span style={{ fontWeight: 600, fontSize: 13 }}>약관 Q&A</span>
          <span style={{
            fontSize: 11,
            padding: '2px 8px',
            borderRadius: 10,
            background: stage === 'search' ? '#e8f0fe' : '#e6f4ea',
            color: stage === 'search' ? '#1a73e8' : '#137333',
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
                background: '#f3e8ff',
                color: '#6b21a8',
                border: '1px solid #e9d5ff',
                fontFamily: 'monospace',
              }}
            >
              source: {sourceInfo.source}
            </span>
          )}
        </div>
        <button onClick={handleReset} style={{ fontSize: 11, padding: '3px 10px', border: '1px solid #ccc', borderRadius: 3, background: '#fff', cursor: 'pointer' }}>
          새 검색
        </button>
      </div>

      {/* 채팅 영역 */}
      <div style={{ flex: 1, overflow: 'auto', padding: '12px 16px' }}>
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
                  ? { background: '#2c3e6b', color: '#fff' }
                  : msg.role === 'system'
                    ? { background: '#f0f0f0', color: '#666', fontSize: 11 }
                    : { background: '#f8f9fa', border: '1px solid #e0e0e0', color: '#333' }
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
                      border: '1px solid #ddd',
                      borderRadius: 6,
                      cursor: 'pointer',
                      fontSize: 12,
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      background: '#fff',
                      transition: 'background 0.15s',
                    }}
                    onMouseEnter={e => (e.currentTarget.style.background = '#f0f4ff')}
                    onMouseLeave={e => (e.currentTarget.style.background = '#fff')}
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
                              background: '#f3e8ff',
                              color: '#6b21a8',
                              border: '1px solid #e9d5ff',
                              fontFamily: 'monospace',
                              fontWeight: 600,
                            }}
                          >
                            KNN {doc.vector_score.toFixed(3)}
                            {typeof doc.vector_hits === 'number' && doc.vector_hits > 0 && (
                              <span style={{ color: '#9333ea', fontWeight: 400 }}> · {doc.vector_hits}건</span>
                            )}
                          </span>
                        )}
                      </div>
                      <div style={{ color: '#888', fontSize: 11, marginTop: 2 }}>
                        {doc.company} / {doc.chunk_count}개 청크 / {doc.filename}
                      </div>
                      {doc.matched_keywords && doc.matched_keywords.length > 0 && (
                        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 3, marginTop: 4 }}>
                          {doc.matched_keywords.map((mk, k) => (
                            <span key={k} style={{
                              fontSize: 10,
                              padding: '1px 6px',
                              borderRadius: 8,
                              background: mk.is_phrase ? '#fff4e5' : '#e8f0fe',
                              color: mk.is_phrase ? '#b45309' : '#1a73e8',
                              border: mk.is_phrase ? '1px solid #fcd9a1' : 'none',
                              fontWeight: mk.is_phrase ? 600 : 400,
                            }}>
                              {mk.keyword} <span style={{ color: mk.is_phrase ? '#d97706' : '#6b8fd6' }}>×{mk.count}</span>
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
                                background: '#f3e8ff',
                                border: '1px solid #e9d5ff',
                                color: '#555',
                                lineHeight: 1.5,
                                display: 'flex',
                                gap: 6,
                                alignItems: 'flex-start',
                              }}
                            >
                              <span
                                title="약관 PDF 하단에 인쇄된 실제 쪽수"
                                style={{ color: '#6b21a8', fontWeight: 600, flexShrink: 0 }}
                              >
                                p.{vm.page}
                              </span>
                              <span
                                style={{
                                  color: '#9333ea',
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
                        style={{ color: '#888', fontSize: 11, cursor: 'pointer' }}
                        onMouseEnter={e => (e.currentTarget.style.color = '#333')}
                        onMouseLeave={e => (e.currentTarget.style.color = '#888')}
                      >복사</div>
                      <div style={{ color: '#1a73e8', fontSize: 11 }}>선택</div>
                    </div>
                  </div>
                ))}
              </div>
            )}

            {/* 파이프라인 흐름 + 근거 페이지 (2단계 QA 결과) */}
            {msg.sources && msg.sources.length > 0 && (
              <div style={{ marginTop: 6, marginLeft: 4, padding: '8px 12px', background: '#f5f7fa', borderRadius: 6, border: '1px solid #e0e4ea', fontSize: 11, color: '#555', lineHeight: 1.8 }}>
                <div>
                  <span style={{ color: '#0d47a1', fontWeight: 600 }}>Step1.</span>{' '}
                  하이브리드 검색
                  {msg.searchMeta && (
                    <span style={{ color: '#888' }}>
                      {' '}(KNN k={msg.searchMeta.knn_k} · {msg.searchMeta.knn_hit_count}건 + 키워드 top-{msg.searchMeta.keyword_k} · {msg.searchMeta.keyword_hit_count}건)
                    </span>
                  )}
                  {' → '}
                  <span
                    title="약관 PDF 하단에 인쇄된 실제 쪽수 기준"
                    style={{ color: '#333', fontWeight: 500 }}
                  >
                    히트 페이지: {msg.hitPages?.map(p => `p${p}`).join(', ') || '-'}
                  </span>
                </div>
                <div style={{ color: '#bbb', paddingLeft: 2 }}>↓</div>
                <div>
                  <span style={{ color: '#0d47a1', fontWeight: 600 }}>Step2.</span>{' '}
                  ±{msg.searchMeta?.page_expand ?? 4} 페이지 확장 →{' '}
                  <span
                    title="약관 PDF 하단에 인쇄된 실제 쪽수 기준"
                    style={{ color: '#333', fontWeight: 500 }}
                  >
                    {formatPageRanges(msg.expandedPages || [])}
                  </span>
                </div>
                <details style={{ marginLeft: 2, marginTop: 2, marginBottom: 2 }}>
                  <summary style={{ cursor: 'pointer', color: '#888', padding: '2px 0' }}>
                    확장된 페이지 청크 ({msg.sources.length}건)
                  </summary>
                  <div style={{ marginTop: 4 }}>
                    {msg.sources.map((src, j) => {
                      const badge = src.matched_by === 'both'
                        ? { label: 'KNN+키워드', bg: '#e6f4ea', fg: '#137333' }
                        : src.matched_by === 'keyword'
                          ? { label: '키워드', bg: '#fef3c7', fg: '#92400e' }
                          : { label: 'KNN', bg: '#e8f0fe', fg: '#1a73e8' };
                      return (
                        <div key={j} style={{ padding: '6px 10px', marginBottom: 4, background: '#fff', borderRadius: 4, border: '1px solid #eee' }}>
                          <div style={{ fontWeight: 500, marginBottom: 2, color: '#444', display: 'flex', alignItems: 'center', gap: 6 }}>
                            <span title="약관 PDF 하단에 인쇄된 실제 쪽수">p.{src.page}</span>
                            <span style={{ color: '#aaa', fontWeight: 400 }}>score: {src.score.toFixed(3)}</span>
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
                          <div style={{ color: '#555', lineHeight: 1.5, whiteSpace: 'pre-wrap' }}>{src.text}</div>
                        </div>
                      );
                    })}
                  </div>
                </details>
                <div style={{ color: '#bbb', paddingLeft: 2 }}>↓</div>
                <div><span style={{ color: '#0d47a1', fontWeight: 600 }}>Step3.</span> LLM 답변 생성{msg.debug?.model ? ` (${msg.debug.model})` : ''}{msg.debug?.context_chars ? ` · ${msg.debug.context_chars.toLocaleString()}자` : ''}</div>
                {msg.debug && (
                  <details style={{ marginLeft: 2, marginTop: 2 }}>
                    <summary style={{ cursor: 'pointer', color: '#888', padding: '2px 0' }}>
                      LLM 프롬프트 보기
                    </summary>
                    <div style={{ marginTop: 4 }}>
                      <div style={{ padding: '6px 10px', marginBottom: 4, background: '#fff', borderRadius: 4, border: '1px solid #e0e4ea' }}>
                        <div style={{ fontWeight: 600, marginBottom: 4, color: '#0d47a1' }}>System</div>
                        <div style={{ color: '#555', lineHeight: 1.5, whiteSpace: 'pre-wrap' }}>{msg.debug.system_prompt}</div>
                      </div>
                      <div style={{ padding: '6px 10px', background: '#fff', borderRadius: 4, border: '1px solid #e0e4ea' }}>
                        <div style={{ fontWeight: 600, marginBottom: 4, color: '#0d47a1' }}>User</div>
                        <div style={{ color: '#555', lineHeight: 1.5, whiteSpace: 'pre-wrap' }}>{msg.debug.user_prompt}</div>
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
            <div style={{ padding: '8px 12px', background: '#f8f9fa', border: '1px solid #e0e0e0', borderRadius: 8, fontSize: 12, color: '#888' }}>
              응답 생성 중...
            </div>
          </div>
        )}
        <div ref={bottomRef} />
      </div>

      {/* 입력 영역 */}
      <div style={{ display: 'flex', gap: 6, padding: '8px 12px', borderTop: '1px solid #e0e0e0', background: '#fafafa' }}>
        <input
          value={input}
          onChange={e => setInput(e.target.value)}
          onKeyDown={e => e.key === 'Enter' && handleSend()}
          placeholder={stage === 'search' ? '약관 검색어 입력 (비워두면 전체)...' : '질문 입력...'}
          disabled={loading}
          style={{ flex: 1, padding: '6px 10px', border: '1px solid #ccc', borderRadius: 4, fontSize: 12, outline: 'none' }}
        />
        <button
          onClick={handleSend}
          disabled={loading || (stage === 'qa' && !input.trim())}
          style={{
            padding: '6px 16px',
            border: 'none',
            borderRadius: 4,
            fontSize: 12,
            background: loading || (stage === 'qa' && !input.trim()) ? '#ccc' : '#2c3e6b',
            color: '#fff',
            cursor: loading || (stage === 'qa' && !input.trim()) ? 'default' : 'pointer',
          }}
        >
          전송
        </button>
      </div>
    </div>
  );
}
