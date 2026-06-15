import { useState, useRef } from 'react';
import { useAuth } from '../../../contexts/AuthContext';

const WEEKDAYS = ['일', '월', '화', '수', '목', '금', '토'];

function getToday() {
  const d = new Date();
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return { formatted: `${y}. ${m}. ${day}`, weekday: `${WEEKDAYS[d.getDay()]}요일`, date: d.getDate(), month: d.getMonth(), year: y };
}

/** Calendar marker colors: day → color class name */
const MARKERS: Record<number, string> = {
  12: 'var(--red)',
  20: 'var(--blue)',
  25: 'var(--amber)',
};

export default function Dashboard() {
  const { user } = useAuth();
  const today = getToday();
  const userName = user?.name || '관리자';
  const initial = userName.charAt(0);
  const [noticeTab, setNoticeTab] = useState<'all' | 'work'>('all');
  const [chatInput, setChatInput] = useState('');
  const chatInputRef = useRef<HTMLInputElement>(null);

  // Calendar generation for current month
  const firstDay = new Date(today.year, today.month, 1).getDay();
  const daysInMonth = new Date(today.year, today.month + 1, 0).getDate();
  const calCells: { day: number; sun: boolean; sat: boolean }[] = [];
  for (let i = 0; i < firstDay; i++) calCells.push({ day: 0, sun: false, sat: false });
  for (let d = 1; d <= daysInMonth; d++) {
    const dow = (firstDay + d - 1) % 7;
    calCells.push({ day: d, sun: dow === 0, sat: dow === 6 });
  }

  return (
    <>
      {/* ── Hero Banner ── */}
      <div className="portal-hero">
        <div className="portal-hero-who">
          <div className="portal-hero-avatar">{initial}</div>
          <div>
            <h1>안녕하세요, <b>{userName}</b> 님</h1>
            <div className="portal-hero-role">
              강남사업단 · 내근 관리직
              <span className="portal-hero-pill">인사 / 계약 / 정산</span>
            </div>
          </div>
        </div>
        <div className="portal-hero-date">
          <div className="portal-hero-dt">
            <div className="portal-hero-d">{today.formatted}</div>
            <div className="portal-hero-w">{today.weekday}</div>
          </div>
        </div>
      </div>

      {/* ── Stat strip ── */}
      <div className="portal-stats">
        <div className="portal-st">
          <div className="portal-st-ic" style={{ background: 'var(--ink2)' }}>
            <svg viewBox="0 0 24 24"><path d="M22 12h-6l-2 3h-4l-2-3H2"/><path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z"/></svg>
          </div>
          <div><div className="portal-st-label">처리 대기·전체</div><div className="portal-st-value">41<small> 건</small></div></div>
        </div>
        <div className="portal-st">
          <div className="portal-st-ic" style={{ background: 'var(--blue)' }}>
            <svg viewBox="0 0 24 24"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/></svg>
          </div>
          <div><div className="portal-st-label">위촉신청 검토</div><div className="portal-st-value">5<small> 건</small></div></div>
        </div>
        <div className="portal-st">
          <div className="portal-st-ic" style={{ background: 'var(--accent)' }}>
            <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><path d="M9 13l2 2 4-4"/></svg>
          </div>
          <div><div className="portal-st-label">신계약 검수</div><div className="portal-st-value">12<small> 건</small></div></div>
        </div>
        <div className="portal-st">
          <div className="portal-st-ic" style={{ background: 'var(--purple)' }}>
            <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><circle cx="12" cy="15" r="2"/></svg>
          </div>
          <div><div className="portal-st-label">증명서 발급</div><div className="portal-st-value">6<small> 건</small></div></div>
        </div>
        <div className="portal-st alert">
          <div className="portal-st-ic" style={{ background: 'var(--accent)' }}>
            <svg viewBox="0 0 24 24"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>
          </div>
          <div><div className="portal-st-label">미처리·민원</div><div className="portal-st-value">1<small> 건</small></div></div>
        </div>
        <div className="portal-st alert">
          <div className="portal-st-ic" style={{ background: 'var(--amber)' }}>
            <svg viewBox="0 0 24 24"><path d="M22 10 12 5 2 10l10 5 10-5z"/><path d="M6 12v5c0 1.2 2.7 3 6 3s6-1.8 6-3v-5"/></svg>
          </div>
          <div><div className="portal-st-label">보수교육 미이수</div><div className="portal-st-value">9<small> 명</small></div></div>
        </div>
      </div>

      {/* ── 3-column Dashboard ── */}
      <div className="portal-dash">
        {/* ── Col 1: 바로가기 ── */}
        <div className="portal-dcol">
          <div className="portal-sec-h"><span className="bar" /><h2>업무 바로가기</h2><span className="more">설정</span></div>
          <div className="portal-qcard">
            {/* 영업 · 설계 */}
            <div className="portal-qgroup">
              <div className="portal-qgl"><span className="dot" style={{ background: 'var(--accent)' }} />영업 · 설계</div>
              <div className="portal-qgrid">
                <div className="portal-q"><div className="portal-qi portal-bg-accent"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--accent)' }}><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><path d="M9 13l2 2 4-4"/></svg></div><div className="portal-ql">가입설계</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-accent"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--accent)' }}><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg></div><div className="portal-ql">마이매니저<small>보장분석</small></div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-accent"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--accent)' }}><rect x="1" y="3" width="15" height="13"/><path d="M16 8h4l3 3v5h-7V8z"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg></div><div className="portal-ql">자동차 견적</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-accent"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--accent)' }}><path d="M9 17H7A5 5 0 0 1 7 7h2"/><path d="M15 7h2a5 5 0 0 1 0 10h-2"/><line x1="8" y1="12" x2="16" y2="12"/></svg></div><div className="portal-ql">비교확인서<small>모바일</small></div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-accent"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--accent)' }}><path d="M6 2h12v20l-6-3-6 3z"/><line x1="9" y1="8" x2="15" y2="8"/></svg></div><div className="portal-ql">비교확인서<small>서면출력</small></div></div>
              </div>
            </div>

            {/* 조회 · 발급 */}
            <div className="portal-qgroup">
              <div className="portal-qgl"><span className="dot" style={{ background: 'var(--blue)' }} />조회 · 발급</div>
              <div className="portal-qgrid">
                <div className="portal-q"><div className="portal-qi portal-bg-blue"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--blue)' }}><path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/></svg></div><div className="portal-ql">계약조회</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-blue"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--blue)' }}><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><circle cx="12" cy="15" r="2"/></svg></div><div className="portal-ql">증명서 발급</div><span className="portal-tagn">6</span></div>
                <div className="portal-q"><div className="portal-qi portal-bg-blue"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--blue)' }}><rect x="2" y="4" width="20" height="16" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/><line x1="6" y1="15" x2="10" y2="15"/></svg></div><div className="portal-ql">급여명세서</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-blue"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--blue)' }}><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg></div><div className="portal-ql">상품 자료실</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-blue"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--blue)' }}><line x1="12" y1="20" x2="12" y2="10"/><line x1="18" y1="20" x2="18" y2="4"/><line x1="6" y1="20" x2="6" y2="16"/></svg></div><div className="portal-ql">실적 조회</div></div>
              </div>
            </div>

            {/* 인사 · 지원 */}
            <div className="portal-qgroup">
              <div className="portal-qgl"><span className="dot" style={{ background: 'var(--green)' }} />인사 · 지원</div>
              <div className="portal-qgrid">
                <div className="portal-q"><div className="portal-qi portal-bg-green"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--green)' }}><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/></svg></div><div className="portal-ql">후보자 등록</div><span className="portal-tagn">3</span></div>
                <div className="portal-q"><div className="portal-qi portal-bg-green"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--green)' }}><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78L12 21.23l8.84-8.84a5.5 5.5 0 0 0 0-7.78z"/></svg></div><div className="portal-ql">복지 혜택</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-green"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--green)' }}><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg></div><div className="portal-ql">전문가 그룹</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-green"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--green)' }}><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></svg></div><div className="portal-ql">보험사 홈</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-green"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--green)' }}><path d="M3 21h18M5 21V7l8-4v18M19 21V11l-6-3"/></svg></div><div className="portal-ql">ROOT 홈</div></div>
              </div>
            </div>

            {/* 영업 보조 도구 */}
            <div className="portal-qgroup">
              <div className="portal-qgl"><span className="dot" style={{ background: 'var(--purple)' }} />영업 보조 도구</div>
              <div className="portal-qgrid">
                <div className="portal-q"><div className="portal-qi portal-bg-purple"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--purple)' }}><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></div><div className="portal-ql">보험나이 계산</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-purple"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--purple)' }}><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg></div><div className="portal-ql">실비 비교공시</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-purple"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--purple)' }}><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 3h6v3H9z"/><circle cx="11" cy="13" r="2.5"/><line x1="13" y1="15" x2="15" y2="17"/></svg></div><div className="portal-ql">질병코드 조회</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-purple"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--purple)' }}><path d="M5 17H3v-5l2-5h11l3 5v5h-2"/><circle cx="7.5" cy="17.5" r="1.5"/><circle cx="16.5" cy="17.5" r="1.5"/></svg></div><div className="portal-ql">과실비율 조회</div></div>
                <div className="portal-q"><div className="portal-qi portal-bg-purple"><svg viewBox="0 0 24 24" style={{ stroke: 'var(--purple)' }}><rect x="4" y="2" width="16" height="20" rx="2"/><rect x="8" y="6" width="8" height="3"/><line x1="8" y1="14" x2="8.01" y2="14"/><line x1="12" y1="14" x2="12.01" y2="14"/><line x1="16" y1="14" x2="16.01" y2="14"/><line x1="8" y1="18" x2="8.01" y2="18"/><line x1="12" y1="18" x2="12.01" y2="18"/></svg></div><div className="portal-ql">금융 계산기</div></div>
              </div>
            </div>
          </div>
        </div>

        {/* ── Col 2: Calendar + Todo ── */}
        <div className="portal-dcol">
          {/* Calendar */}
          <div className="portal-calw">
            <div className="portal-cal-head">
              <h4>
                <svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                {today.year}년 {today.month + 1}월
              </h4>
              <div className="portal-cal-nav">
                <button><svg viewBox="0 0 24 24"><polyline points="15 18 9 12 15 6"/></svg></button>
                <button><svg viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg></button>
              </div>
            </div>
            <div className="portal-cgrid">
              <div className="wd sun">일</div><div className="wd">월</div><div className="wd">화</div><div className="wd">수</div><div className="wd">목</div><div className="wd">금</div><div className="wd sat">토</div>
              {calCells.map((c, i) => (
                <div
                  key={i}
                  className={`portal-dc${c.sun ? ' sun' : ''}${c.sat ? ' sat' : ''}${c.day === today.date ? ' today' : ''}`}
                >
                  {c.day > 0 ? c.day : ''}
                  {c.day > 0 && MARKERS[c.day] && (
                    <span className="mk" style={{ background: MARKERS[c.day] }} />
                  )}
                </div>
              ))}
            </div>
            <div className="portal-upc">
              <div className="portal-upi">
                <span className="vb" style={{ background: 'var(--red)' }} />
                <div><b>월 계약 마감</b><small>6월 12일 (금)</small></div>
                <span className="dd portal-bg-red" style={{ color: 'var(--red)' }}>D-3</span>
              </div>
              <div className="portal-upi">
                <span className="vb" style={{ background: 'var(--blue)' }} />
                <div><b>보수교육 이수 마감</b><small>6월 20일 (토)</small></div>
                <span className="dd portal-bg-blue" style={{ color: 'var(--blue)' }}>D-11</span>
              </div>
              <div className="portal-upi">
                <span className="vb" style={{ background: 'var(--amber)' }} />
                <div><b>자동차 만기 집중</b><small>6월 25일 (목) · 23건</small></div>
                <span className="dd portal-bg-amber" style={{ color: 'var(--amber)' }}>D-16</span>
              </div>
            </div>
          </div>

          {/* Todo minicard */}
          <div className="portal-minicard">
            <h4>
              <svg viewBox="0 0 24 24"><polyline points="9 11 12 14 22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
              오늘 처리할 일
            </h4>
            <div className="portal-todo">
              <div className="tn portal-bg-blue" style={{ color: 'var(--blue)' }}>5</div>
              <div><b>위촉신청 승인</b><small>인사조직 · 승인 대기</small></div>
              <span className="go"><svg viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg></span>
            </div>
            <div className="portal-todo">
              <div className="tn portal-bg-accent" style={{ color: 'var(--accent)' }}>12</div>
              <div><b>신계약 검수</b><small>계약관리 · 검수 대기</small></div>
              <span className="go"><svg viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg></span>
            </div>
            <div className="portal-todo">
              <div className="tn portal-bg-green" style={{ color: 'var(--green)' }}>8</div>
              <div><b>정산 확인</b><small>수수료 · 확인 대기</small></div>
              <span className="go"><svg viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg></span>
            </div>
            <div className="portal-todo">
              <div className="tn portal-bg-red" style={{ color: 'var(--red)' }}>1</div>
              <div><b>민원 답변</b><small>준법감시 · 답변 지연</small></div>
              <span className="go"><svg viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg></span>
            </div>
          </div>
        </div>

        {/* ── Col 3: Notices + Chatbot ── */}
        <div className="portal-dcol">
          {/* Notices */}
          <div className="portal-ncard">
            <div className="portal-ncard-head">
              <div className="portal-ncard-ico" style={{ background: 'var(--ink)' }}>
                <svg viewBox="0 0 24 24"><path d="M3 11l18-5v12L3 14v-3z"/><path d="M11.6 16.8a3 3 0 1 1-5.8-1.6"/></svg>
              </div>
              <h3>공지 · 알림</h3>
              <span className="more">MORE +</span>
            </div>
            <div className="portal-tabs">
              <span className={noticeTab === 'all' ? 'on' : ''} onClick={() => setNoticeTab('all')}>전사공지</span>
              <span className={noticeTab === 'work' ? 'on' : ''} onClick={() => setNoticeTab('work')}>업무 알림방</span>
            </div>
            {noticeTab === 'all' && (
              <div className="portal-nlist">
                <div className="portal-nl"><span className="portal-nt portal-nt-co">공지</span><span className="new">N</span><span className="nx">ROOT복지몰 뉴라인업 리뉴얼 오픈 안내</span><span className="nd">06-02</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-co">위플렛</span><span className="nx">전자서명 서비스 소개서 및 사용 안내</span><span className="nd">05-28</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-pr">상품</span><span className="nx">고객용 필수서류(모바일) 사용가이드 메뉴얼</span><span className="nd">05-21</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-co">공지</span><span className="nx">ROOT(주) 고객 보상 및 법률상담 서비스 안내</span><span className="nd">05-12</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-law">금소법</span><span className="nx">금융소비자보호법(금소법) 관련 자료(중요)</span><span className="nd">04-29</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-rg">본사DATA</span><span className="nx">계약데이터업로드현황 메뉴 신설 안내</span><span className="nd">04-18</span></div>
              </div>
            )}
            {noticeTab === 'work' && (
              <div className="portal-nlist">
                <div className="portal-nl"><span className="portal-nt portal-nt-hr">인사일정</span><span className="new">N</span><span className="nx">ROOT 2026년 6월 인사일정표 안내</span><span className="nd">05-22</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-hr">인사일정</span><span className="nx">ROOT 2026년 5월 인사일정표</span><span className="nd">04-24</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-edu">변액보수</span><span className="nx">신한라이프생명 2026년 변액 보수교육 온라인 안내</span><span className="nd">02-17</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-edu">변액보수</span><span className="nx">ABL생명 2026년 변액보수교육 시행 안내</span><span className="nd">02-04</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-hr">협회인사</span><span className="nx">2026년 대리점등록일정 _개설·폐점·변경 안내</span><span className="nd">01-28</span></div>
                <div className="portal-nl"><span className="portal-nt portal-nt-hr">인사일정</span><span className="nx">ROOT 2026년 1월 인사일정표</span><span className="nd">2025-12-22</span></div>
              </div>
            )}
          </div>

          {/* AI Chatbot */}
          <div className="portal-botcard">
            <div className="portal-bot-h">
              <div className="portal-bot-av">
                <svg viewBox="0 0 24 24"><rect x="4" y="8" width="16" height="12" rx="2"/><path d="M12 8V4M9 4h6"/><circle cx="9" cy="14" r="1"/><circle cx="15" cy="14" r="1"/><line x1="2" y1="13" x2="2" y2="16"/><line x1="22" y1="13" x2="22" y2="16"/></svg>
              </div>
              <div>
                <b>ROOT AI 도우미</b>
                <small>약관·보장분석 지원 · 온라인</small>
              </div>
            </div>
            <div className="portal-bot-body">
              <div className="portal-msg bot">안녕하세요, {userName}님. 약관 조회·보장분석·업무 규정 등 무엇이든 물어보세요.</div>
              <div className="portal-bot-sugg">
                <span onClick={() => { setChatInput('보장분석 결과를 해석해 줘'); chatInputRef.current?.focus(); }}>보장분석 결과를 해석해 줘</span>
                <span onClick={() => { setChatInput('위촉신청 처리 절차 알려줘'); chatInputRef.current?.focus(); }}>위촉신청 처리 절차 알려줘</span>
                <span onClick={() => { setChatInput('이번 달 수수료 지급일은?'); chatInputRef.current?.focus(); }}>이번 달 수수료 지급일은?</span>
              </div>
            </div>
            <div className="portal-bot-input">
              <input ref={chatInputRef} placeholder="무엇이든 물어보세요" value={chatInput} onChange={(e) => setChatInput(e.target.value)} />
              <button><svg viewBox="0 0 24 24"><line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/></svg></button>
            </div>
          </div>
        </div>
      </div>
    </>
  );
}
