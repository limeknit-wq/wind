import { useEffect, useRef, useState } from 'react';
import { XIcon } from '../shared/icons';

/**
 * ROOT AI 챗봇 FAB — 모든 planner 페이지 우측 하단에 부유.
 *
 * 클릭 시 우측 하단 카드 팝업으로 챗봇 대화창 표시 (알림 팝업과 동일 패턴).
 * 사용자 인사말은 sessionStorage.user.name 활용. 실제 AI 호출은 추후 — 일단 typing
 * → placeholder 응답으로 UI 인터랙션만.
 */

interface Msg {
  id: string;
  role: 'bot' | 'user';
  text: string;
  time: string;
}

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

  const handleSend = () => {
    const text = input.trim();
    if (!text || botTyping) return;
    const now = new Date();
    setMsgs((prev) => [...prev, { id: String(Date.now()), role: 'user', text, time: formatTime(now) }]);
    setInput('');
    setBotTyping(true);
    // placeholder — 실제 AI 호출 연동 전까지 일반 안내
    window.setTimeout(() => {
      setBotTyping(false);
      setMsgs((prev) => [...prev, {
        id: String(Date.now() + 1),
        role: 'bot',
        text: '아직 준비 중인 기능이에요. 곧 더 똑똑하게 답변드릴 수 있도록 준비하고 있어요!',
        time: formatTime(new Date()),
      }]);
    }, 1400);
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
                    <div className="pcb-msg pcb-msg--bot">{m.text}</div>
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
