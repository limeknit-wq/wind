import axios from 'axios';

const ragClient = axios.create({
  baseURL: import.meta.env.VITE_RAG_BASE_URL || 'http://localhost:8000',
  // 대용량 컨텍스트(80k+ 자) + gpt-4.1-mini fallback 시 30s 를 넘기는 경우가
  // 있어 여유 있게 2분으로 상향. 서버는 정상 응답하더라도 여기서 끊기면
  // UI 에 "답변 생성 중 오류" 로 표시되므로 실제 에러와 구분이 어려움.
  timeout: 120000,
  headers: { 'Content-Type': 'application/json' },
});

// ===== page_chunking (페이지 단위 청킹) 전용 타입/API =====
//
// 페이지 번호 의미 — 매우 중요
// ---------------------------------------------------------------
// 이 API 가 반환하는 모든 `page` / `hit_pages` / `expanded_pages` 값은
// PDF 물리 페이지 번호(pdfplumber 기준 page_number)이다.
// 프론트에서 "페이지" 로 안내하는 모든 표기는 이 값만
// 사용해야 한다 — 다른 페이지 개념을 섞지 말 것.

export interface MatchedKeyword {
  keyword: string;
  count: number;
  is_phrase?: boolean;
}

export interface VectorMatch {
  /** PDF 물리 페이지 번호. */
  page: number;
  text: string;
  score: number;
}

export interface DocPageResult {
  filename: string;
  company: string;
  doc_title: string;
  chunk_count: number;
  matched_keywords: MatchedKeyword[];
  vector_score?: number;
  vector_hits?: number;
  vector_matches?: VectorMatch[];
}

export interface SearchDocsPageResponse {
  query: string;
  source: string;
  index: string;
  total: number;
  docs: DocPageResult[];
}

export interface QASourcePage {
  score: number;
  /** PDF 물리 페이지 번호. */
  page: number;
  text: string;
  matched_by?: 'knn' | 'keyword' | 'both';
}

export interface KnnPageDetail {
  page: number;
  score: number;
}

export interface SearchMeta {
  knn_k: number;
  keyword_k: number;
  page_expand: number;
  knn_hit_count: number;
  keyword_hit_count: number;
  similarity_threshold?: number;
  knn_pages?: KnnPageDetail[];
  keyword_pages?: number[];
}

export interface QAPageDebug {
  system_prompt: string;
  user_prompt: string;
  model: string;
  context_chars: number;
  pages: number[];
}

export interface QAPageResponse {
  filename: string;
  question: string;
  source: string;
  index: string;
  /** PDF 물리 페이지 번호 기준. */
  hit_pages: number[];
  /** PDF 물리 페이지 번호 기준 — 히트 페이지를 ±page_expand 만큼 확장한 범위. */
  expanded_pages: number[];
  /** 유사도 필터링으로 제거된 페이지 목록. */
  filtered_out_pages?: number[];
  /** 페이지별 max cosine similarity (display_page → score). */
  page_similarities?: Record<string, number>;
  /** 각 페이지와 가장 가까운 앵커 페이지 간 max cosine similarity. */
  anchor_similarities?: Record<string, number>;
  /** 각 페이지의 기준 앵커 페이지 (display_page → anchor display_page). */
  anchor_page_map?: Record<string, number>;
  answer: string;
  sources: QASourcePage[];
  search_meta?: SearchMeta;
  debug?: QAPageDebug;
}

export interface ChatHistoryMessage {
  role: 'user' | 'assistant';
  content: string;
}

// ===== SSE 스트리밍 타입 =====

export interface QAStreamMeta {
  type: 'meta';
  filename: string;
  question: string;
  hit_pages: number[];
  expanded_pages: number[];
  filtered_out_pages: number[];
  page_similarities: Record<string, number>;
  anchor_similarities: Record<string, number>;
  anchor_page_map: Record<string, number>;
  sources: QASourcePage[];
  search_meta: SearchMeta;
  model?: string;
  context_chars?: number;
  debug?: QAPageDebug;
}

export interface QAStreamToken {
  type: 'token';
  token: string;
}

export interface QAStreamDone {
  type: 'done';
}

export type QAStreamEvent = QAStreamMeta | QAStreamToken | QAStreamDone;

const RAG_BASE_URL = import.meta.env.VITE_RAG_BASE_URL || 'http://localhost:8000';

export const ragApi = {
  searchDocsPage: (query: string = '', debug: boolean = false) =>
    ragClient.post<SearchDocsPageResponse>('/api/search/docs', { query, debug }),
  qaPage: (
    filename: string,
    question: string,
    history: ChatHistoryMessage[] = [],
    debug: boolean = false,
  ) =>
    ragClient.post<QAPageResponse>('/api/search/qa', { filename, question, history, debug }),

  /** SSE 스트리밍 QA (BM25) — meta 이벤트 후 token 이벤트 순서로 수신. */
  qaPageStream: async function* (
    filename: string,
    question: string,
    history: ChatHistoryMessage[] = [],
    debug: boolean = false,
  ): AsyncGenerator<QAStreamEvent> {
    const response = await fetch(`${RAG_BASE_URL}/api/search/qa/stream`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ filename, question, history, debug }),
    });

    if (!response.ok || !response.body) {
      throw new Error(`Stream failed: ${response.status}`);
    }

    const reader = response.body.getReader();
    const decoder = new TextDecoder();
    let buffer = '';

    while (true) {
      const { done, value } = await reader.read();
      if (done) break;

      buffer += decoder.decode(value, { stream: true });
      const lines = buffer.split('\n');
      buffer = lines.pop() || '';

      for (const line of lines) {
        const trimmed = line.trim();
        if (!trimmed.startsWith('data: ')) continue;
        const json = trimmed.slice(6);
        if (!json) continue;
        try {
          yield JSON.parse(json) as QAStreamEvent;
        } catch {
          // skip malformed JSON
        }
      }
    }
  },

  /** SSE 스트리밍 QA (Wildcard) — wildcard 키워드 검색 방식. */
  qaPageStreamWildcard: async function* (
    filename: string,
    question: string,
    history: ChatHistoryMessage[] = [],
    debug: boolean = false,
  ): AsyncGenerator<QAStreamEvent> {
    const response = await fetch(`${RAG_BASE_URL}/api/search/qa/stream/wildcard`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ filename, question, history, debug }),
    });

    if (!response.ok || !response.body) {
      throw new Error(`Stream failed: ${response.status}`);
    }

    const reader = response.body.getReader();
    const decoder = new TextDecoder();
    let buffer = '';

    while (true) {
      const { done, value } = await reader.read();
      if (done) break;

      buffer += decoder.decode(value, { stream: true });
      const lines = buffer.split('\n');
      buffer = lines.pop() || '';

      for (const line of lines) {
        const trimmed = line.trim();
        if (!trimmed.startsWith('data: ')) continue;
        const json = trimmed.slice(6);
        if (!json) continue;
        try {
          yield JSON.parse(json) as QAStreamEvent;
        } catch {
          // skip malformed JSON
        }
      }
    }
  },
};
