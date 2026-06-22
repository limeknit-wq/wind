import { useEffect, useRef, useState } from 'react';
import ReactMarkdown, { type Components } from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { XIcon } from '../shared/icons';
import { rootAskStream, linkifyCitations } from '../../api/rag';

/**
 * ROOT AI 챗봇 FAB — 모든 planner 페이지 우측 하단에 부유.
 *
 * 클릭 시 우측 하단 카드 팝업으로 챗봇 대화창 표시 (알림 팝업과 동일 패턴).
 * 사용자 인사말은 sessionStorage.user.name 활용. 답변은 루트 AI 페이지와 동일하게
 * /api/root/ask/stream 을 스트리밍으로 받아 마크다운(표·출처 PDF 링크)으로 렌더한다.
 */

interface Msg {
  id: string;
  role: 'bot' | 'user';
  text: string;
  time: string;
  md?: boolean;   // true면 마크다운(표·링크)으로 렌더. 인사말은 평문(줄바꿈 유지).
}

/** 챗봇 말풍선용 마크다운 렌더 — 좁은 팝업에 맞춘 컴팩트 버전(루트 AI 페이지와 동일 규칙). */
const mdComponents: Components = {
  table: (props) => (
    <div style={{ overflowX: 'auto', margin: '8px 0' }}>
      <table style={{ borderCollapse: 'collapse', width: '100%', fontSize: 11.5 }} {...props} />
    </div>
  ),
  thead: (props) => <thead style={{ background: '#f1f5f9' }} {...props} />,
  th: (props) => (
    <th style={{ border: '1px solid #e2e8f0', padding: '5px 7px', textAlign: 'left', fontWeight: 700, whiteSpace: 'nowrap' }} {...props} />
  ),
  td: (props) => (
    <td style={{ border: '1px solid #e2e8f0', padding: '5px 7px', verticalAlign: 'top' }} {...props} />
  ),
  h2: (props) => <h2 style={{ fontSize: 14, fontWeight: 700, margin: '10px 0 5px' }} {...props} />,
  h3: (props) => <h3 style={{ fontSize: 13, fontWeight: 700, margin: '9px 0 4px' }} {...props} />,
  p: (props) => <p style={{ margin: '5px 0' }} {...props} />,
  ul: (props) => <ul style={{ margin: '5px 0', paddingLeft: 18 }} {...props} />,
  ol: (props) => <ol style={{ margin: '5px 0', paddingLeft: 18 }} {...props} />,
  li: (props) => <li style={{ margin: '2px 0' }} {...props} />,
  strong: (props) => <strong style={{ fontWeight: 700 }} {...props} />,
  em: (props) => <em style={{ color: 'var(--text-muted, #64748b)' }} {...props} />,
  a: (props) => <a style={{ color: 'var(--primary-color, #2563eb)' }} target="_blank" rel="noreferrer" {...props} />,
};

function formatTime(d: Date): string {
  const h = d.getHours();
  const m = d.getMinutes().toString().padStart(2, '0');
  const ampm = h < 12 ? '오전' : '오후';
  const h12 = h === 0 ? 12 : h > 12 ? h - 12 : h;
  return `${ampm} ${h12}:${m}`;
}

function getUserName(): string {
  try {
    const raw = sessionStorage.getItem('user');
    if (!raw) return '회원';
    const u = JSON.parse(raw);
    return u?.name || u?.noEmp || '회원';
  } catch { return '회원'; }
}

const GREETING = (name: string) =>
  `안녕하세요, ${name}님!\nROOT AI 챗봇 서비스입니다.\n\n궁금한 내용을 아래 채팅창에 입력해 주세요.\n제가 차근차근 안내해 드릴게요!`;

export default function PlannerChatbotFab() {
  const [open, setOpen] = useState(false);
  const [msgs, setMsgs] = useState<Msg[]>([]);
  const [input, setInput] = useState('');
  const [botTyping, setBotTyping] = useState(false);
  const bodyRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const abortRef = useRef<AbortController | null>(null);
  const seqRef = useRef(0);
  const nextId = () => `m${++seqRef.current}`;

  // 닫기/언마운트 시 진행 중 스트림 중단
  useEffect(() => {
    if (!open) abortRef.current?.abort();
  }, [open]);
  useEffect(() => () => abortRef.current?.abort(), []);

  // 첫 오픈 시 인사 메시지 1회 삽입
  useEffect(() => {
    if (open && msgs.length === 0) {
      const name = getUserName();
      setMsgs([{ id: 'greeting', role: 'bot', text: GREETING(name), time: formatTime(new Date()) }]);
      // 입력 포커스
      setTimeout(() => inputRef.current?.focus(), 80);
    }
  }, [open, msgs.length]);

  // 메시지/타이핑 변동 시 하단 자동 스크롤
  useEffect(() => {
    if (!bodyRef.current) return;
    bodyRef.current.scrollTop = bodyRef.current.scrollHeight;
  }, [msgs, botTyping]);

  const handleSend = async () => {
    const text = input.trim();
    if (!text || botTyping) return;
    setMsgs((prev) => [...prev, { id: nextId(), role: 'user', text, time: formatTime(new Date()) }]);
    setInput('');
    setBotTyping(true);

    // 답변을 누적할 봇 말풍선을 미리 만들고, 스트림 토큰을 그 말풍선에 이어붙인다(루트 AI 페이지와 동일).
    const botId = nextId();
    const appendBot = (chunk: string) =>
      setMsgs((prev) => prev.map((m) => (m.id === botId ? { ...m, text: m.text + chunk } : m)));
    let botShown = false;
    const ensureBot = () => {
      if (botShown) return;
      botShown = true;
      setBotTyping(false);
      setMsgs((prev) => [...prev, { id: botId, role: 'bot', text: '', time: formatTime(new Date()), md: true }]);
    };

    abortRef.current?.abort();
    const ctrl = new AbortController();
    abortRef.current = ctrl;
    try {
      await rootAskStream(
        text,
        {
          onDelta: (txt) => { ensureBot(); appendBot(txt); },
          onDone: () => setBotTyping(false),
          onError: (msg) => {
            ensureBot();
            appendBot(`⚠️ 답변을 가져오지 못했어요. (${msg})`);
            setBotTyping(false);
          },
        },
        ctrl.signal,
      );
    } catch {
      ensureBot();
      appendBot('⚠️ 일시적인 오류가 발생했어요. 잠시 후 다시 시도해 주세요.');
    } finally {
      setBotTyping(false);
    }
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      handleSend();
    }
  };

  return (
    <>
      <button
        type="button"
        className="planner-chatbot-fab"
        aria-label={open ? '챗봇 닫기' : 'ROOT AI 챗봇 열기'}
        onClick={() => setOpen((v) => !v)}
      >
        <img src="/images/robot.png" alt="" />
      </button>

      {open && (
        <div className="planner-chatbot-popup" role="dialog" aria-label="ROOT AI 챗봇">
          <div className="pcb-header">
            <button
              type="button"
              className="pcb-back"
              aria-label="닫기"
              onClick={() => setOpen(false)}
            >
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <polyline points="15 18 9 12 15 6" />
              </svg>
            </button>
            <h2 className="pcb-title">ROOT AI</h2>
            <button
              type="button"
              className="pcb-close"
              aria-label="닫기"
              onClick={() => setOpen(false)}
            >
              <XIcon size={20} />
            </button>
          </div>

          <div className="pcb-body" ref={bodyRef}>
            {msgs.map((m) => (
              m.role === 'bot' ? (
                <div key={m.id} className="pcb-row pcb-row--bot">
                  <img className="pcb-avatar" src="/chatbot.png" alt="" />
                  <div className="pcb-col">
                    <div className="pcb-msg pcb-msg--bot">
                      {m.md ? (
                        // .pcb-msg 의 pre-line 이 마크다운 블록 사이에 군더더기 여백을 주므로 normal 로 리셋.
                        <div style={{ whiteSpace: 'normal' }}>
                          <ReactMarkdown remarkPlugins={[remarkGfm]} components={mdComponents}>
                            {linkifyCitations(m.text)}
                          </ReactMarkdown>
                        </div>
                      ) : (
                        m.text
                      )}
                    </div>
                    <div className="pcb-time pcb-time--left">{m.time}</div>
                  </div>
                </div>
              ) : (
                <div key={m.id} className="pcb-row pcb-row--user">
                  <div className="pcb-col pcb-col--right">
                    <div className="pcb-msg pcb-msg--user">{m.text}</div>
                    <div className="pcb-time pcb-time--right">{m.time}</div>
                  </div>
                </div>
              )
            ))}
            {botTyping && (
              <div className="pcb-row pcb-row--bot">
                <img className="pcb-avatar" src="/chatbot.png" alt="" />
                <div className="pcb-msg pcb-msg--bot pcb-typing">
                  <span /><span /><span />
                </div>
              </div>
            )}
          </div>

          <div className="pcb-input-row">
            <input
              ref={inputRef}
              type="text"
              className="pcb-input"
              placeholder="궁금한 것을 물어보세요!"
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={handleKeyDown}
              disabled={botTyping}
            />
            <button
              type="button"
              className="pcb-send"
              aria-label="보내기"
              onClick={handleSend}
              disabled={!input.trim() || botTyping}
            >
              <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
                <path d="M2.5 11.5L21 3l-7 19-2.5-8.5L2.5 11.5z" />
              </svg>
            </button>
          </div>
        </div>
      )}
    </>
  );
}
