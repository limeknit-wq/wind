import axios from 'axios';

const ragClient = axios.create({
  baseURL: import.meta.env.VITE_RAG_BASE_URL || 'http://localhost:8000',
  // 대용량 컨텍스트 + LLM 답변 생성으로 30s 를 넘기는 경우가 있어 2분으로 상향.
  timeout: 120000,
  headers: { 'Content-Type': 'application/json' },
});

// ===== 루트 AI — 모홈식 답변 파이프라인(/api/root/ask) =====

export interface RootAskSource {
  index: string;
  location: string;
  score: number;
  doc_type?: string;
  company?: string;
  url?: string | null;          // 소식지: 완성된 원문 PDF URL(#page=N)
  page_number?: number | null;
  coverage?: string;            // cover-info: 보장종류 — 상품설명서 KNN 질의어
  id?: string | null;           // OpenSearch 문서 _id — 행 클릭 시 원본 데이터 조회용
}

/** 출처 행 클릭 시 그 OpenSearch 문서의 전체 필드(embedding 제외)를 가져온다. */
export async function fetchSourceDoc(index: string, id: string): Promise<Record<string, unknown>> {
  const p = new URLSearchParams({ index, id });
  const r = await fetch(`${RAG_BASE}/api/root/doc?${p.toString()}`);
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  const data = await r.json();
  return (data?.source ?? {}) as Record<string, unknown>;
}

/**
 * 답변 본문의 출처 표기 `[회사 — …]` 를 클릭 가능한 링크로 변환한다.
 * URL은 LLM이 만들지 않고(불안정), 프론트가 `/api/root/pdf?company=&q=` 로 만든다 →
 * 클릭 시 백엔드가 그때 KNN 으로 상품설명서(공시) PDF를 찾아 302 리다이렉트한다.
 * 이미 링크인 `[..](..)` 는 건드리지 않는다.
 */
export function linkifyCitations(md: string): string {
  if (!md) return md;
  return md.replace(/\[([^\]\n]{2,90})\](?!\()/g, (_full, inner: string) => {
    const parts = inner.split(/—|–/);
    let company = '';
    let q = inner;
    if (parts.length >= 2) { company = parts[0].trim(); q = parts.slice(1).join(' ').trim(); }
    const p = new URLSearchParams();
    if (company) p.set('company', company);
    p.set('q', q || inner);
    return `[${inner}](${RAG_BASE}/api/root/pdf?${p.toString()})`;
  });
}

// ===== OpenSearch 점검 페이지 =====

export interface OsIndex { index: string; count: number; size?: string }
export interface OsDoc { id: string; score?: number | null; source: Record<string, unknown> }
export interface OsDocList { total: number; hits: OsDoc[]; error?: string }

/** 데이터 인덱스 목록(+문서수). */
export async function fetchIndices(): Promise<OsIndex[]> {
  const r = await fetch(`${RAG_BASE}/api/root/indices`);
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return (await r.json()) as OsIndex[];
}

/** 인덱스 내 문서 목록(검색·필터·페이지네이션, embedding·본문 제외 경량). */
export async function fetchDocs(
  index: string, q = '', frm = 0, size = 20, filters: Record<string, string> = {},
): Promise<OsDocList> {
  const p = new URLSearchParams({ index, q, frm: String(frm), size: String(size) });
  const active = Object.fromEntries(Object.entries(filters).filter(([, v]) => v !== ''));
  if (Object.keys(active).length) p.set('filters', JSON.stringify(active));
  const r = await fetch(`${RAG_BASE}/api/root/docs?${p.toString()}`);
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return (await r.json()) as OsDocList;
}

export interface OsFacet { field: string; filter_field: string; type: 'id' | 'keyword' | 'number' | 'text'; values?: (string | number)[] }

/** 해당 인덱스의 필터 가능한 필드 + (키워드면) 값 목록. */
export async function fetchFacets(index: string): Promise<OsFacet[]> {
  const r = await fetch(`${RAG_BASE}/api/root/facets?index=${encodeURIComponent(index)}`);
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  const data = await r.json();
  return (data?.fields ?? []) as OsFacet[];
}

const RAG_BASE = import.meta.env.VITE_RAG_BASE_URL || 'http://localhost:8000';

/**
 * 출처 → 원문 PDF '다운로드 버튼'의 링크.
 * - 소식지: 이미 완성된 url 을 그대로 연다.
 * - 상품요약서(공시): 클릭 시 /api/root/pdf 가 company+보장종류를 KNN 매칭해 PDF로 302 리다이렉트.
 * 링크를 만들 수 없으면 null(버튼 숨김).
 */
export function sourcePdfHref(s: RootAskSource): string | null {
  if (s.url) return s.url;
  const q = s.coverage || s.location || '';
  if (s.company || q) {
    const p = new URLSearchParams();
    if (s.company) p.set('company', s.company);
    if (q) p.set('q', q);
    return `${RAG_BASE}/api/root/pdf?${p.toString()}`;
  }
  return null;
}

/** rewriteQuery 구조화 분석(개발 디버그용). */
export interface RootAskAnalysis {
  intent?: string;
  needs_clause?: boolean;
  needs_web?: boolean;
  refund_intent?: boolean;
  coverage?: string | null;
  company?: string | null;
  exclude?: string[];
  kb_query?: string;
  kb_query2?: string | null;
  clause_query?: string | null;
  web_query?: string | null;
}

export interface RootAskResponse {
  answer: string;
  query: string;
  tools: string[];
  sources: RootAskSource[];
  web_used: boolean;
  clause_used: boolean;
}

export const ragApi = {
  /** 루트 AI — 질문 1건을 모홈식 파이프라인에 보내 답변을 받는다(비스트리밍). */
  rootAsk: (question: string) =>
    ragClient.post<RootAskResponse>('/api/root/ask', { question }),
};

// ===== 스트리밍(SSE) — 첫 글자까지 대기시간 단축(모홈식 체감) =====

export interface RootAskMeta {
  tools: string[];
  sources: RootAskSource[];
  query: string;
  clause_query?: string | null;
  web_used: boolean;
  clause_used: boolean;
  // ↓ 개발용 디버그 정보
  analysis?: RootAskAnalysis;
  hit_count?: number;
  source_dist?: Record<string, number>;
  doc_type_dist?: Record<string, number>;
  clause_count?: number;
}

/** 검색 '계획'(rewriteQuery 직후, 검색 전) — 모홈식으로 먼저 보여주는 단계. */
export interface RootAskPlan {
  intent?: string;
  coverage?: string | null;
  tools: string[];
  kb_query?: string;
  kb_query2?: string | null;
  exclude?: string[];
}

export interface StreamHandlers {
  onPlan?: (p: RootAskPlan) => void;   // ① 검색 전: 의도·검색어·도구
  onMeta?: (m: RootAskMeta) => void;   // ② 검색 후: 도구·출처
  onDelta?: (text: string) => void;    // ③ 답변 토큰 조각
  onDone?: () => void;
  onError?: (msg: string) => void;
}

/**
 * 루트 AI 스트리밍 — POST /api/root/ask/stream 의 SSE(`data: {json}\n\n`)를 파싱해 콜백.
 * EventSource는 GET만 되므로 fetch+ReadableStream으로 POST 스트림을 읽는다.
 */
export async function rootAskStream(
  question: string,
  handlers: StreamHandlers,
  signal?: AbortSignal,
): Promise<void> {
  const base = import.meta.env.VITE_RAG_BASE_URL || 'http://localhost:8000';
  let resp: Response;
  try {
    resp = await fetch(`${base}/api/root/ask/stream`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ question }),
      signal,
    });
  } catch (e) {
    handlers.onError?.(e instanceof Error ? e.message : '요청 실패');
    return;
  }
  if (!resp.ok || !resp.body) {
    handlers.onError?.(`HTTP ${resp.status}`);
    return;
  }
  const reader = resp.body.getReader();
  const decoder = new TextDecoder();
  let buf = '';
  for (;;) {
    const { value, done } = await reader.read();
    if (done) break;
    buf += decoder.decode(value, { stream: true });
    const parts = buf.split('\n\n');     // SSE 이벤트 경계
    buf = parts.pop() ?? '';             // 마지막 미완성 조각은 보류
    for (const part of parts) {
      const line = part.trim();
      if (!line.startsWith('data:')) continue;
      try {
        const ev = JSON.parse(line.slice(5).trim());
        if (ev.type === 'plan') handlers.onPlan?.(ev as RootAskPlan);
        else if (ev.type === 'meta') handlers.onMeta?.(ev as RootAskMeta);
        else if (ev.type === 'delta') handlers.onDelta?.(ev.text as string);
        else if (ev.type === 'done') handlers.onDone?.();
        else if (ev.type === 'error') handlers.onError?.(ev.message as string);
      } catch {
        /* 파싱 불가 라인 무시 */
      }
    }
  }
  handlers.onDone?.();
}
