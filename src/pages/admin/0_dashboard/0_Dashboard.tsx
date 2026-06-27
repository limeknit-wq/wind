import { useState, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../../contexts/AuthContext';

/** 업무 바로가기 — 상위 메뉴(인사조직/계약관리/통계관리/경리회계)별 자주 쓰는 5개 */
const QUICK_ACCESS: {
  label: string; color: string; bg: string;
  items: { label: string; path: string; icon: string }[];
}[] = [
  {
    label: '인사조직', color: 'var(--green)', bg: 'portal-bg-green',
    items: [
      { label: '조직현황', path: '/hr/org-basic/org-status', icon: '<path d="M3 21h18"/><path d="M5 21V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16"/><line x1="9" y1="8" x2="15" y2="8"/><line x1="9" y1="12" x2="15" y2="12"/>' },
      { label: '사원정보', path: '/hr/employee-mgmt/info', icon: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/>' },
      { label: '사원현황조회', path: '/hr/employee-mgmt/status', icon: '<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>' },
      { label: '후보자등록', path: '/hr/candidate/register', icon: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/>' },
      { label: '증명서발급', path: '/hr/certificate-mgmt/issue', icon: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><path d="M9 15l2 2 4-4"/>' },
    ],
  },
  {
    label: '통계관리', color: 'var(--blue)', bg: 'portal-bg-blue',
    items: [
      { label: '영업일보', path: '/stats/closing-hq/daily-report', icon: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><line x1="8" y1="13" x2="16" y2="13"/><line x1="8" y1="17" x2="13" y2="17"/>' },
      { label: '업적총괄', path: '/stats/closing-hq/performance-summary', icon: '<path d="M21.21 15.89A10 10 0 1 1 8 2.83"/><path d="M22 12A10 10 0 0 0 12 2v10z"/>' },
      { label: '월별업적현황', path: '/stats/closing-hq/monthly-performance', icon: '<line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/>' },
      { label: '보험사별 실적순위', path: '/stats/closing-hq/insurance-rank', icon: '<path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6"/><path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18"/><path d="M4 22h16"/><path d="M18 2H6v7a6 6 0 0 0 12 0V2Z"/>' },
      { label: '부문별업적순위', path: '/stats/closing-hq/dept-rank', icon: '<polyline points="23 6 13.5 15.5 8.5 10.5 1 18"/><polyline points="17 6 23 6 23 12"/>' },
    ],
  },
  {
    label: '수수료', color: 'var(--accent)', bg: 'portal-bg-accent',
    items: [
      { label: '지급상세내역', path: '/commission/payment/detail', icon: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><line x1="8" y1="13" x2="16" y2="13"/><line x1="8" y1="17" x2="13" y2="17"/>' },
      { label: '설계사별현황', path: '/commission/payment/agent-status', icon: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/>' },
      { label: '지급수수료(설계사)', path: '/commission/payment/by-agent', icon: '<line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/>' },
      { label: '수당명세서(조직)', path: '/commission/allowance/org', icon: '<rect x="2" y="4" width="20" height="16" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/><line x1="6" y1="15" x2="10" y2="15"/>' },
      { label: '적립금관리', path: '/commission/reserve/mgmt', icon: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><line x1="12" y1="8" x2="12" y2="14"/><line x1="9" y1="11" x2="15" y2="11"/>' },
    ],
  },
  {
    label: '경리회계', color: 'var(--purple)', bg: 'portal-bg-purple',
    items: [
      { label: '수수료지급현황', path: '/accounting/commission-payment/commission-payment-status', icon: '<line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/>' },
      { label: 'FC계좌이체', path: '/accounting/deposit-withdrawal/fc-account-transfer', icon: '<polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/>' },
      { label: 'FC소득내역', path: '/accounting/income-mgmt/fc-income-detail', icon: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><line x1="8" y1="13" x2="16" y2="13"/>' },
      { label: '소득정산', path: '/accounting/income-settlement/income-settlement', icon: '<rect x="4" y="2" width="16" height="20" rx="2"/><line x1="8" y1="6" x2="16" y2="6"/><line x1="8" y1="11" x2="8.01" y2="11"/><line x1="12" y1="11" x2="12.01" y2="11"/><line x1="16" y1="11" x2="16.01" y2="11"/>' },
      { label: '4대보험관리', path: '/accounting/insurance/insurance-management', icon: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>' },
    ],
  },
];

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
  const navigate = useNavigate();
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
        {/* 날씨 카드 (우상단 플로팅) — 표시값은 임시, 추후 날씨 API 연동 */}
        <div className="portal-hero-weather">
          <svg className="phw-ico" viewBox="0 0 24 24">
            <circle cx="12" cy="12" r="5" />
            <line x1="12" y1="1" x2="12" y2="3" /><line x1="12" y1="21" x2="12" y2="23" />
            <line x1="4.22" y1="4.22" x2="5.64" y2="5.64" /><line x1="18.36" y1="18.36" x2="19.78" y2="19.78" />
            <line x1="1" y1="12" x2="3" y2="12" /><line x1="21" y1="12" x2="23" y2="12" />
            <line x1="4.22" y1="19.78" x2="5.64" y2="18.36" /><line x1="18.36" y1="5.64" x2="19.78" y2="4.22" />
          </svg>
          <div className="phw-body">
            <div className="phw-temp">28°<small>맑음</small></div>
            <div className="phw-meta">최고 31° · 최저 24°</div>
            <div className="phw-meta">서울 · 강남 · {today.formatted} ({today.weekday.replace('요일', '')})</div>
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
            {QUICK_ACCESS.map((group) => (
              <div className="portal-qgroup" key={group.label}>
                <div className="portal-qgl"><span className="dot" style={{ background: group.color }} />{group.label}</div>
                <div className="portal-qgrid">
                  {group.items.map((item) => (
                    <div
                      className="portal-q"
                      key={item.path}
                      role="button"
                      tabIndex={0}
                      onClick={() => navigate(item.path)}
                      onKeyDown={(e) => { if (e.key === 'Enter') navigate(item.path); }}
                    >
                      <div className={`portal-qi ${group.bg}`}>
                        <svg viewBox="0 0 24 24" style={{ stroke: group.color }} dangerouslySetInnerHTML={{ __html: item.icon }} />
                      </div>
                      <div className="portal-ql">{item.label}</div>
                    </div>
                  ))}
                </div>
              </div>
            ))}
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
