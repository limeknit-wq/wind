import { useState, useRef, useEffect } from 'react';

/* ── Icons ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  );
}
function BellIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}
function MoonIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </svg>
  );
}
function SendIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="22" y1="2" x2="11" y2="13" /><polygon points="22 2 15 22 11 13 2 9 22 2" />
    </svg>
  );
}
function CloseIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  );
}

/* ── Types ── */
type StrategyPlan = 'customer' | 'planner' | null;
interface ChatMsg { role: 'bot' | 'user'; text: string; time?: string; loading?: boolean; }

const INIT_MSGS: ChatMsg[] = [
  { role: 'bot', text: '안녕하세요, 김사라님! ROOT AI 챗봇 서비스입니다. 궁금한 내용을 아래 채팅창에 입력해 주세요. 제가 친절하게 안내해 드릴게요!' },
  { role: 'user', text: 'AI 설계요청', time: '오후 12:16' },
  { role: 'bot', text: '', loading: true },
];

/* ── Main Component ── */
export default function PlannerDesignRequest() {
  const [chatOpen, setChatOpen] = useState(false);
  const [selectedPlan, setSelectedPlan] = useState<StrategyPlan>(null);
  const [input, setInput] = useState('');
  const [msgs, setMsgs] = useState<ChatMsg[]>(INIT_MSGS);
  const msgsEndRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    msgsEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [msgs]);

  function openChat() {
    setMsgs(INIT_MSGS);
    setChatOpen(true);
  }

  function sendMsg() {
    const text = input.trim();
    if (!text) return;
    const now = new Date();
    const h = now.getHours();
    const m = now.getMinutes().toString().padStart(2, '0');
    const ampm = h >= 12 ? '오후' : '오전';
    const time = `${ampm} ${h > 12 ? h - 12 : h}:${m}`;
    setMsgs((prev) => [
      ...prev.filter((msg) => !msg.loading),
      { role: 'user', text, time },
      { role: 'bot', text: '', loading: true },
    ]);
    setInput('');
  }

  return (
    <div className="fcba-page">

      {/* ── Top Header ── */}
      <div className="fcba-topheader">
        <div className="fcba-breadcrumb">
          <span className="fcba-bc-home">홈</span>
          <span className="fcba-bc-sep">/</span>
          <span className="fcba-bc-current">AI 설계요청</span>
        </div>
        <div className="fcba-topheader-right">
          <div className="fcba-search-wrap">
            <span className="fcba-search-icon"><SearchIcon /></span>
            <input type="text" className="fcba-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcba-icon-btn" aria-label="알림"><BellIcon /></button>
          <button className="fcba-icon-btn" aria-label="다크모드"><MoonIcon /></button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcba-content">

        {/* Page Header */}
        <div className="fcba-page-header">
          <div>
            <h1 className="fcba-title">AI 설계요청</h1>
            <p className="fcba-subtitle">AI 기반 보험 설계를 시작하세요. 최적의 전략을 제안합니다.</p>
          </div>
        </div>

        {/* Banner */}
        <div className="fcba-banner">
          ✨ 지능형 설계 요청으로 AI 기반 보험 설계를 시작하세요.
        </div>

        {/* ── 3-Column Grid ── */}
        <div className="fcba-grid">

          {/* Col 1 Top: AI 고객 맞춤 분석 */}
          <div className="fcba-card fcba-card--ai">
            <div className="fcba-card-accent" />
            <h3 className="fcba-card-title">AI 고객 맞춤 분석</h3>
            <p className="fcba-card-desc">
              보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
            </p>
            <div className="fcba-card-img-wrap">
              <img
                src="/analysis/ai_analysis.png"
                alt="AI 분석"
                className="fcba-card-img fcba-card-img--tinted"
                onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
              />
            </div>
            <button className="fcba-cta-btn">분석하기 →</button>
          </div>

          {/* Col 1 Bottom: ISSUE */}
          <div className="fcba-card fcba-card--issue">
            <div className="fcba-card-accent fcba-card-accent--red" />
            <h3 className="fcba-card-title">ISSUE</h3>
            <p className="fcba-card-desc">보험사 시책 이슈를 정리했습니다.</p>
            <div className="fcba-card-img-wrap">
              <img
                src="/analysis/issue_card.png"
                alt="이슈"
                className="fcba-card-img"
                onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
              />
            </div>
          </div>

          {!chatOpen ? (
            <>
              {/* Col 2: 최종 설계 제안 */}
              <div className="fcba-card fcba-card--proposal">
                <div className="fcba-card-accent" />
                <h3 className="fcba-card-title">최종 설계 제안</h3>
                <p className="fcba-card-desc">
                  보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
                </p>
                <div className="fcba-card-img-wrap fcba-card-img-wrap--grow">
                  <img
                    src="/analysis/proposal_plans.png"
                    alt="설계 제안"
                    className="fcba-card-img"
                    onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
                  />
                </div>
              </div>

              {/* Col 3: 설계 전략 선택 */}
              <div className="fcba-card fcba-card--strategy">
                <div className="fcba-card-accent" />
                <h3 className="fcba-card-title">설계 전략 선택</h3>
                <p className="fcba-card-desc">
                  보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
                </p>
                <div className="fcba-strategy-options">
                  <button
                    className={`fcba-strategy-img-btn fcba-strategy-img-btn--teal${selectedPlan === 'customer' ? ' selected' : ''}`}
                    onClick={() => setSelectedPlan('customer')}
                  >
                    <div className="fcba-strategy-btn-text">
                      <span className="fcba-strategy-name">고객 중심 설계</span>
                      <span className="fcba-strategy-subdesc">보장 범위 극대화 및 보험료 효율 중심<br />(최적 담보, 최저 보험료 제안)</span>
                    </div>
                    <img src="/analysis/icon_customer.png" alt="" className="fcba-strategy-btn-icon" />
                  </button>
                  <button
                    className={`fcba-strategy-img-btn fcba-strategy-img-btn--orange${selectedPlan === 'planner' ? ' selected' : ''}`}
                    onClick={() => setSelectedPlan('planner')}
                  >
                    <div className="fcba-strategy-btn-text">
                      <span className="fcba-strategy-name">설계사 중심 설계</span>
                      <span className="fcba-strategy-subdesc">수수료 효율 및 전략 상품 추천 중심<br />(최대 시책, 성과 지표 최적화)</span>
                    </div>
                    <img src="/analysis/icon_planner.png" alt="" className="fcba-strategy-btn-icon" />
                  </button>
                </div>
              </div>
            </>
          ) : (
            /* ── ROOT AI 채팅창 (cols 2-3 span) ── */
            <div className="fcba-chat-panel">

              {/* 채팅 헤더 */}
              <div className="fcba-chat-header">
                <div className="fcba-chat-header-left">
                  <div className="fcba-chat-robot-wrap">
                    <img
                      src="/dbstore/robot_1_96_1733.png"
                      alt="ROOT AI"
                      className="fcba-chat-robot-img"
                      onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
                    />
                  </div>
                  <span className="fcba-chat-panel-title">ROOT AI</span>
                </div>
                <button className="fcba-chat-close-btn" onClick={() => setChatOpen(false)}>
                  <CloseIcon />
                </button>
              </div>

              {/* 채팅 메시지 영역 */}
              <div className="fcba-chat-messages">
                {msgs.map((msg, i) => (
                  msg.role === 'bot' ? (
                    <div key={i} className="fcba-msg fcba-msg--bot">
                      <div className="fcba-msg-avatar">
                        <img
                          src="/dbstore/robot_1_96_1733.png"
                          alt="bot"
                          className="fcba-msg-avatar-img"
                          onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
                        />
                      </div>
                      {msg.loading ? (
                        <div className="fcba-typing"><span /><span /><span /></div>
                      ) : (
                        <div className="fcba-bubble fcba-bubble--bot">{msg.text}</div>
                      )}
                    </div>
                  ) : (
                    <div key={i} className="fcba-msg fcba-msg--user">
                      <div className="fcba-msg-user-wrap">
                        <div className="fcba-bubble fcba-bubble--user">{msg.text}</div>
                        {msg.time && <span className="fcba-msg-time">{msg.time}</span>}
                      </div>
                    </div>
                  )
                ))}
                <div ref={msgsEndRef} />
              </div>

              {/* 입력창 */}
              <div className="fcba-chat-input-row">
                <input
                  className="fcba-chat-input"
                  placeholder="궁금한 것을 물어보세요!"
                  value={input}
                  onChange={(e) => setInput(e.target.value)}
                  onKeyDown={(e) => e.key === 'Enter' && sendMsg()}
                />
                <button className="fcba-chat-send-btn" onClick={sendMsg}>
                  <SendIcon />
                </button>
              </div>
            </div>
          )}

        </div>
      </div>

      {/* ── 플로팅 ROOT AI 버튼 ── */}
      <button className="fcba-float-btn" onClick={openChat} aria-label="ROOT AI 채팅 열기">
        <img
          src="/dbstore/robot_1_96_1733.png"
          alt="ROOT AI"
          className="fcba-float-btn-img"
          onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
        />
      </button>

    </div>
  );
}
