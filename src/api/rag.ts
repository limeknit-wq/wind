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
// 약관 PDF 하단에 인쇄된 실제 쪽수(printed_page)이다. 즉, 사용자가 PDF
// 뷰어에서 보는 페이지 번호와 정확히 일치한다. (인쇄 쪽수 추출이 불가능한
// 표지/목차 등 예외 페이지에 한해 pdfplumber 물리 인덱스가 fallback 으로
// 내려올 수 있다.) 프론트에서 "페이지" 로 안내하는 모든 표기는 이 값만
// 사용해야 한다 — 다른 페이지 개념을 섞지 말 것.

export interface MatchedKeyword {
  keyword: string;
  count: number;
  is_phrase?: boolean;
}

export interface VectorMatch {
  /** 약관 하단에 인쇄된 실제 쪽수 (PDF 뷰어 기준). */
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
  /** 약관 하단에 인쇄된 실제 쪽수 (PDF 뷰어 기준). */
  page: number;
  text: string;
  matched_by?: 'knn' | 'keyword' | 'both';
}

export interface SearchMeta {
  knn_k: number;
  keyword_k: number;
  page_expand: number;
  knn_hit_count: number;
  keyword_hit_count: number;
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
  /** 약관 하단 인쇄 쪽수 기준 (PDF 뷰어의 페이지와 동일). */
  hit_pages: number[];
  /** 약관 하단 인쇄 쪽수 기준 — 히트 페이지를 ±page_expand 만큼 확장한 범위. */
  expanded_pages: number[];
  answer: string;
  sources: QASourcePage[];
  search_meta?: SearchMeta;
  debug?: QAPageDebug;
}

export interface ChatHistoryMessage {
  role: 'user' | 'assistant';
  content: string;
}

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
};
