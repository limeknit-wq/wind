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
