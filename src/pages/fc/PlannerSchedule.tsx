import { useState } from 'react';

/* ─── Types ─── */
type EventColor = 'blue' | 'green' | 'purple' | 'orange' | 'gray';
type ViewMode = 'monthly' | 'weekly';

interface CalEvent {
  time?: string;
  title: string;
  color: EventColor;
}

interface DayData {
  day: number;
  events: CalEvent[];
  holiday?: string;
}

interface TodaySchedule {
  time: string;
  ampm: string;
  title: string;
  subtitle: string;
  color: EventColor;
  avatar?: string;
  bold?: boolean;
}

/* ─── Calendar helpers ─── */
function getDaysInMonth(year: number, month: number): number {
  return new Date(year, month, 0).getDate();
}

function getStartDow(year: number, month: number): number {
  return new Date(year, month - 1, 1).getDay();
}

function getWeekStart(date: Date): Date {
  const d = new Date(date);
  d.setDate(d.getDate() - d.getDay());
  d.setHours(0, 0, 0, 0);
  return d;
}

/* ─── Figma 월간 이벤트 데이터 ─── */
const DAYS_DATA: DayData[] = [
  {
    day: 31, // 3월 31일 (이전달) - 화요일
    events: [
      { title: '종일 일정', color: 'orange' },
      { time: '14:30', title: '강의 수강', color: 'purple' },
    ],
  },
  {
    day: 8,
    events: [
      { time: '10:00', title: '주간 회의', color: 'green' },
      { time: '11:00', title: '보장분석', color: 'blue' },
    ],
  },
  {
    day: 9,
    events: [
      { time: '09:00', title: '개인 일정', color: 'gray' },
      { time: '11:00', title: '영업 교육 듣기', color: 'purple' },
      { time: '14:00', title: '고객 상담', color: 'blue' },
      { time: '16:30', title: '부서별 회의', color: 'green' },
      { time: '19:00', title: '헬스장', color: 'orange' },
      { time: '20:00', title: '독서 모임', color: 'gray' },
    ],
  },
];

const dayMap = new Map<number, DayData>(DAYS_DATA.map((d) => [d.day, d]));

/* 이전달 31일 데이터도 별도 관리 */
const prevMonthDayMap = new Map<number, DayData>();
prevMonthDayMap.set(31, DAYS_DATA[0]);

const DOW_LABELS = ['일', '월', '화', '수', '목', '금', '토'];

const MAX_VISIBLE_EVENTS = 3;

/* ─── 오늘의 일정 (사이드바) ─── */
const TODAY_SCHEDULES: TodaySchedule[] = [
  {
    time: '09:30',
    ampm: 'AM',
    title: '보장 분석: 종신보험',
    subtitle: '고객: 이민수 • Zoom 화상',
    color: 'green',
    bold: true,
  },
  {
    time: '11:00',
    ampm: 'AM',
    title: '신규 고객 상담',
    subtitle: '소개: 김철수 팀장님',
    color: 'blue',
    avatar: '/icons/avatar_1.png',
  },
  {
    time: '14:00',
    ampm: 'PM',
    title: '지점 전략 회의',
    subtitle: '11월 목표 달성 전략 공유',
    color: 'green',
    avatar: '/icons/avatar_2.png',
  },
];

/* ─── 주간 뷰 시간 슬롯 (피그마: 오전 7시 ~ 오후 9시) ─── */
const WEEKLY_TIME_SLOTS = [
  { hour: 7,  label: '오전 7시' },
  { hour: 8,  label: '오전 8시' },
  { hour: 9,  label: '오전 9시' },
  { hour: 10, label: '오전 10시' },
  { hour: 11, label: '오전 11시' },
  { hour: 12, label: '오전 12시' },
  { hour: 13, label: '오후 1시' },
  { hour: 14, label: '오후 2시' },
  { hour: 15, label: '오후 3시' },
  { hour: 16, label: '오후 4시' },
  { hour: 17, label: '오후 5시' },
  { hour: 18, label: '오후 6시' },
  { hour: 19, label: '오후 7시' },
  { hour: 20, label: '오후 8시' },
  { hour: 21, label: '오후 9시' },
];

/* ─── Build grid cells ─── */
interface GridCell {
  day: number;
  isCurrentMonth: boolean;
  dowIndex: number;
}

function buildGrid(year: number, month: number): GridCell[] {
  const cells: GridCell[] = [];
  const startDow = getStartDow(year, month);
  const daysInMonth = getDaysInMonth(year, month);
  const prevMonthDays = getDaysInMonth(year, month - 1 === 0 ? 12 : month - 1);

  for (let i = startDow - 1; i >= 0; i--) {
    cells.push({ day: prevMonthDays - i, isCurrentMonth: false, dowIndex: startDow - 1 - i });
  }
  for (let d = 1; d <= daysInMonth; d++) {
    cells.push({ day: d, isCurrentMonth: true, dowIndex: (startDow + d - 1) % 7 });
  }
  let nextDay = 1;
  const totalRows = Math.ceil(cells.length / 7);
  while (cells.length < totalRows * 7) {
    cells.push({ day: nextDay++, isCurrentMonth: false, dowIndex: cells.length % 7 });
  }
  return cells;
}

/* ─── Page component ─── */
export default function PlannerSchedule() {
  const now = new Date();
  const [viewMode, setViewMode] = useState<ViewMode>('monthly');
  const [currentMonth, setCurrentMonth] = useState({ year: 2026, month: 4 });
  const [weekStart, setWeekStart] = useState<Date>(() => getWeekStart(now));
  const [showModal, setShowModal] = useState(false);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [calendarFilterOpen, setCalendarFilterOpen] = useState(true);
  const [todayScheduleOpen, setTodayScheduleOpen] = useState(true);

  /* 캘린더 표시 내용 체크박스 */
  const [filters, setFilters] = useState({
    personal: true,
    meeting: true,
    education: true,
    internal: true,
  });

  const todayDay = currentMonth.year === now.getFullYear() && currentMonth.month === now.getMonth() + 1
    ? now.getDate()
    : -1;

  const GRID_CELLS = buildGrid(currentMonth.year, currentMonth.month);

  /* ── Weekly view helpers ── */
  const weekDays: Date[] = Array.from({ length: 7 }, (_, i) => {
    const d = new Date(weekStart);
    d.setDate(d.getDate() + i);
    return d;
  });

  function getEventsForDate(date: Date): CalEvent[] {
    if (date.getFullYear() !== 2026 || date.getMonth() + 1 !== 4) return [];
    const data = dayMap.get(date.getDate());
    return data?.events ?? [];
  }

  /* ── Navigation ── */
  function prevMonth() {
    setCurrentMonth(({ year, month }) =>
      month === 1 ? { year: year - 1, month: 12 } : { year, month: month - 1 }
    );
  }

  function nextMonth() {
    setCurrentMonth(({ year, month }) =>
      month === 12 ? { year: year + 1, month: 1 } : { year, month: month + 1 }
    );
  }

  function prevWeek() {
    setWeekStart((prev) => {
      const d = new Date(prev);
      d.setDate(d.getDate() - 7);
      return d;
    });
  }

  function nextWeek() {
    setWeekStart((prev) => {
      const d = new Date(prev);
      d.setDate(d.getDate() + 7);
      return d;
    });
  }

  function goToday() {
    if (viewMode === 'monthly') {
      setCurrentMonth({ year: now.getFullYear(), month: now.getMonth() + 1 });
    } else {
      setWeekStart(getWeekStart(now));
    }
  }

  function handlePrev() {
    viewMode === 'monthly' ? prevMonth() : prevWeek();
  }

  function handleNext() {
    viewMode === 'monthly' ? nextMonth() : nextWeek();
  }

  /* ── Nav label ── */
  const navLabel = viewMode === 'monthly'
    ? `${currentMonth.year}년 ${currentMonth.month}월`
    : (() => {
        const end = new Date(weekStart);
        end.setDate(end.getDate() + 6);
        return `${weekStart.getMonth() + 1}월 ${weekStart.getDate()}일 ~ ${end.getMonth() + 1}월 ${end.getDate()}일`;
      })();

  /* ── Filter visibility ── */
  function isEventVisible(ev: CalEvent): boolean {
    switch (ev.color) {
      case 'orange': return filters.personal;
      case 'blue': return filters.meeting;
      case 'purple': return filters.education;
      case 'green': return filters.internal;
      case 'gray': return filters.personal;
      default: return true;
    }
  }

  return (
    <div className="fcs">

      {/* ── Top Header ── */}
      <div className="fcs-topheader">
        <div className="fcs-breadcrumb">
          <span className="fcs-breadcrumb-home">홈</span>
          <span className="fcs-breadcrumb-sep">/</span>
          <span className="fcs-breadcrumb-current">일정 관리</span>
        </div>
        <div className="fcs-topheader-right">
          <div className="fcs-search-wrap">
            <svg className="fcs-search-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
            </svg>
            <input type="text" className="fcs-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcs-icon-btn fcs-icon-btn--cart" aria-label="장바구니">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
            </svg>
            <span className="fcs-badge">2</span>
          </button>
          <button className="fcs-icon-btn" aria-label="알림">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" />
            </svg>
          </button>
        </div>
      </div>

      {/* ── Page header ── */}
      <div className="fcs-page-header">
        <h1 className="fcs-page-title">일정 관리</h1>
        <button className="fcs-add-btn" onClick={() => setShowModal(true)}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
            <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>
          </svg>
          일정 추가
        </button>
      </div>

      {/* ── Main content: calendar + sidebar ── */}
      <div className={`fcs-main-layout${sidebarOpen ? '' : ' fcs-main-layout--collapsed'}`}>

        {/* ── Calendar panel ── */}
        <div className="fcs-cal-panel">
          {/* Toolbar */}
          <div className="fcs-cal-toolbar">
            <div className="fcs-month-nav">
              <button className="fcs-month-nav-btn" onClick={handlePrev} aria-label="이전">&lt;</button>
              <span className="fcs-month-label">{navLabel}</span>
              <button className="fcs-month-nav-btn" onClick={handleNext} aria-label="다음">&gt;</button>
            </div>
            <button className="fcs-today-btn" onClick={goToday}>오늘</button>

            <div className="fcs-view-toggle">
              <button
                className={`fcs-view-btn${viewMode === 'weekly' ? ' active' : ''}`}
                onClick={() => setViewMode('weekly')}
              >
                주간
              </button>
              <button
                className={`fcs-view-btn${viewMode === 'monthly' ? ' active' : ''}`}
                onClick={() => setViewMode('monthly')}
              >
                월간
              </button>
            </div>

            <button className="fcs-google-link">
              구글 캘린더 연동하기 ↗
            </button>
          </div>

          {/* ── Monthly View ── */}
          {viewMode === 'monthly' && (
            <>
              <div className="fcs-cal-dow-header">
                {DOW_LABELS.map((d, i) => (
                  <div
                    key={d}
                    className={`fcs-cal-dow-cell${i === 0 ? ' sun' : i === 6 ? ' sat' : ''}`}
                  >
                    {d}
                  </div>
                ))}
              </div>

              <div className="fcs-cal-grid">
                {GRID_CELLS.map((cell, idx) => {
                  const col = idx % 7;
                  const data = cell.isCurrentMonth
                    ? dayMap.get(cell.day)
                    : prevMonthDayMap.get(cell.day);
                  const isToday = cell.isCurrentMonth && cell.day === todayDay;

                  let cellCls = 'fcs-cal-cell';
                  if (!cell.isCurrentMonth) cellCls += ' other-month';
                  if (isToday) cellCls += ' today';

                  let numCls = 'fcs-day-num';
                  if (col === 0) numCls += ' sun';
                  if (col === 6) numCls += ' sat';

                  const allEvents = data?.events ?? [];
                  const visibleEvents = allEvents.filter(isEventVisible);
                  const showMore = visibleEvents.length > MAX_VISIBLE_EVENTS;
                  const displayEvents = showMore ? visibleEvents.slice(0, MAX_VISIBLE_EVENTS) : visibleEvents;
                  const moreCount = visibleEvents.length - MAX_VISIBLE_EVENTS;

                  return (
                    <div key={idx} className={cellCls}>
                      <span className={numCls}>{cell.day}</span>

                      {displayEvents.map((ev, ei) => (
                        <div key={ei} className={`fcs-event fcs-ev-${ev.color}`}>
                          {ev.time ? (
                            <>
                              <span className="fcs-event-time">{ev.time}</span>
                              <span className="fcs-event-title">{ev.title}</span>
                            </>
                          ) : (
                            <span className="fcs-event-title">{ev.title}</span>
                          )}
                        </div>
                      ))}

                      {showMore && (
                        <div className="fcs-event-more">
                          {moreCount}개 일정 더보기...
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            </>
          )}

          {/* ── Weekly View ── */}
          {viewMode === 'weekly' && (
            <div className="fcs-weekly">
              <div className="fcs-weekly-header">
                <div className="fcs-weekly-time-gutter">
                  <span className="fcs-weekly-gmt">GMT+9</span>
                </div>
                {weekDays.map((date, i) => {
                  const isToday2 = date.getFullYear() === now.getFullYear()
                    && date.getMonth() === now.getMonth()
                    && date.getDate() === now.getDate();
                  return (
                    <div key={i} className={`fcs-weekly-dow${isToday2 ? ' today' : ''}${i === 0 ? ' sun' : i === 6 ? ' sat' : ''}`}>
                      <span className="fcs-weekly-dow-num">{date.getDate()}</span>
                      <span className={`fcs-weekly-dow-name${isToday2 ? ' today' : ''}`}>{DOW_LABELS[date.getDay()]}</span>
                    </div>
                  );
                })}
              </div>

              <div className="fcs-weekly-body">
                {WEEKLY_TIME_SLOTS.map((slot) => (
                  <div key={slot.hour} className="fcs-weekly-row">
                    <div className="fcs-weekly-time-label">{slot.label}</div>
                    {weekDays.map((date, di) => {
                      const events = getEventsForDate(date).filter(isEventVisible);
                      const matchedEvents = events.filter((ev) => {
                        if (!ev.time) return slot.hour === 7;
                        const h = parseInt(ev.time.split(':')[0], 10);
                        return h === slot.hour;
                      });
                      return (
                        <div key={di} className="fcs-weekly-cell">
                          {matchedEvents.map((ev, ei) => (
                            <div key={ei} className={`fcs-weekly-event fcs-ev-${ev.color}`}>
                              <span className="fcs-weekly-event-time">{ev.time ?? '종일'}</span>
                              <span className="fcs-weekly-event-title">{ev.title}</span>
                            </div>
                          ))}
                        </div>
                      );
                    })}
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* ── Sidebar toggle button ── */}
        <button
          className={`fcs-sidebar-toggle${sidebarOpen ? '' : ' collapsed'}`}
          onClick={() => setSidebarOpen(!sidebarOpen)}
          aria-label={sidebarOpen ? '사이드바 접기' : '사이드바 펼치기'}
        >
          {sidebarOpen ? '›' : '‹'}
        </button>

        {/* ── Right Sidebar ── */}
        {sidebarOpen && (
          <aside className="fcs-sidebar">
            {/* Mini Calendar */}
            <div className="fcs-sidebar-section">
              <div className="fcs-mini-cal-header">
                <button className="fcs-mini-cal-nav" onClick={handlePrev}>&lt;</button>
                <span className="fcs-mini-cal-label">{currentMonth.year}년 {currentMonth.month}월</span>
                <button className="fcs-mini-cal-nav" onClick={handleNext}>&gt;</button>
              </div>
              <div className="fcs-mini-cal-grid">
                {DOW_LABELS.map((d) => (
                  <span key={d} className="fcs-mini-cal-dow">{d}</span>
                ))}
                {GRID_CELLS.map((cell, idx) => {
                  const isToday3 = cell.isCurrentMonth && cell.day === todayDay;
                  return (
                    <span
                      key={idx}
                      className={`fcs-mini-cal-day${!cell.isCurrentMonth ? ' other' : ''}${isToday3 ? ' today' : ''}`}
                    >
                      {cell.day}
                    </span>
                  );
                })}
              </div>
            </div>

            {/* 캘린더 표시 내용 */}
            <div className="fcs-sidebar-section">
              <div className="fcs-sidebar-section-header" onClick={() => setCalendarFilterOpen(!calendarFilterOpen)}>
                <h3 className="fcs-sidebar-title">캘린더 표시 내용</h3>
                <span className={`fcs-sidebar-arrow${calendarFilterOpen ? ' open' : ''}`}>
                  <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <polyline points="6 9 12 15 18 9"/>
                  </svg>
                </span>
              </div>
              {calendarFilterOpen && (
                <div className="fcs-sidebar-filter-list">
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.personal} onChange={(e) => setFilters({ ...filters, personal: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: '#F97316' }} />
                    <span className="fcs-sidebar-check-label">개인 일정</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.meeting} onChange={(e) => setFilters({ ...filters, meeting: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: '#3B82F6' }} />
                    <span className="fcs-sidebar-check-label">고객 미팅</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.education} onChange={(e) => setFilters({ ...filters, education: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: '#A855F7' }} />
                    <span className="fcs-sidebar-check-label">교육</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.internal} onChange={(e) => setFilters({ ...filters, internal: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: '#10B981' }} />
                    <span className="fcs-sidebar-check-label">내부 일정</span>
                  </label>
                </div>
              )}
            </div>

            {/* 오늘의 일정 */}
            <div className="fcs-sidebar-section">
              <div className="fcs-sidebar-section-header" onClick={() => setTodayScheduleOpen(!todayScheduleOpen)}>
                <h3 className="fcs-sidebar-title">오늘의 일정</h3>
                <span className={`fcs-sidebar-arrow${todayScheduleOpen ? ' open' : ''}`}>
                  <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <polyline points="6 9 12 15 18 9"/>
                  </svg>
                </span>
              </div>
              {todayScheduleOpen && (
                <div className="fcs-today-list">
                  {TODAY_SCHEDULES.map((item, i) => (
                    <div key={i} className={`fcs-today-card${item.bold ? ' fcs-today-card--highlight' : ''} fcs-ev-${item.color}`}>
                      <div className="fcs-today-card-left">
                        <div className="fcs-today-card-time">
                          <span className={`fcs-today-card-hour${item.bold ? ' bold' : ''}`}>{item.time}</span>
                          <span className={`fcs-today-card-ampm${item.bold ? ' bold' : ''}`}>{item.ampm}</span>
                        </div>
                        <div className="fcs-today-card-info">
                          <span className="fcs-today-card-title">{item.title}</span>
                          <span className="fcs-today-card-sub">{item.subtitle}</span>
                        </div>
                      </div>
                      {item.avatar && (
                        <div className="fcs-today-card-avatar">
                          <div className="fcs-today-card-avatar-circle" />
                        </div>
                      )}
                    </div>
                  ))}
                </div>
              )}
            </div>
          </aside>
        )}
      </div>

      {/* ── 일정 추가 모달 ── */}
      {showModal && (
        <div className="fcs-modal-overlay" onClick={() => setShowModal(false)}>
          <div className="fcs-modal" onClick={(e) => e.stopPropagation()}>
            <div className="fcs-modal-header">
              <h2 className="fcs-modal-title">일정 추가</h2>
              <button className="fcs-modal-close" onClick={() => setShowModal(false)}>
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
              </button>
            </div>

            <div className="fcs-modal-body">
              {/* 제목 */}
              <div className="fcs-modal-field">
                <label className="fcs-modal-label">제목</label>
                <input type="text" className="fcs-modal-input" placeholder="일정 제목을 입력해주세요." />
              </div>

              {/* 일정 유형 */}
              <div className="fcs-modal-field">
                <label className="fcs-modal-label">일정 유형</label>
                <div className="fcs-modal-radios">
                  <label className="fcs-modal-radio">
                    <input type="radio" name="eventType" value="personal" />
                    <span className="fcs-modal-radio-custom" />
                    <span>개인 일정</span>
                  </label>
                  <label className="fcs-modal-radio fcs-modal-radio--active">
                    <input type="radio" name="eventType" value="meeting" defaultChecked />
                    <span className="fcs-modal-radio-custom checked" />
                    <span>고객 미팅</span>
                  </label>
                  <label className="fcs-modal-radio">
                    <input type="radio" name="eventType" value="education" />
                    <span className="fcs-modal-radio-custom" />
                    <span>교육</span>
                  </label>
                  <label className="fcs-modal-radio">
                    <input type="radio" name="eventType" value="internal" />
                    <span className="fcs-modal-radio-custom" />
                    <span>내부 일정</span>
                  </label>
                </div>
              </div>

              {/* 참석자 */}
              <div className="fcs-modal-field">
                <label className="fcs-modal-label">참석자</label>
                <input type="text" className="fcs-modal-input" placeholder="이름 또는 이메일을 검색하세요." />
              </div>

              {/* 일정 시간 */}
              <div className="fcs-modal-field">
                <label className="fcs-modal-label">일정 시간</label>
                <div className="fcs-modal-time-row">
                  <div className="fcs-modal-date-input">
                    <input type="text" className="fcs-modal-input fcs-modal-input--date" defaultValue="2026-04-29" readOnly />
                    <svg className="fcs-modal-cal-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                      <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>
                    </svg>
                  </div>
                  <div className="fcs-modal-time-range">
                    <input type="text" className="fcs-modal-input fcs-modal-input--time" defaultValue="09 : 00" readOnly />
                    <span className="fcs-modal-tilde">~</span>
                    <input type="text" className="fcs-modal-input fcs-modal-input--time" defaultValue="11 : 00" readOnly />
                  </div>
                  <label className="fcs-modal-allday">
                    <input type="checkbox" />
                    <span>종일</span>
                  </label>
                </div>
              </div>

              {/* 알림 설정 */}
              <div className="fcs-modal-field">
                <label className="fcs-modal-label">알림 설정</label>
                <div className="fcs-modal-alarm-row">
                  <select className="fcs-modal-select fcs-modal-select--accent">
                    <option>앱 알림</option>
                    <option>이메일</option>
                    <option>SMS</option>
                  </select>
                  <input type="text" className="fcs-modal-input fcs-modal-input--num" defaultValue="30" />
                  <select className="fcs-modal-select">
                    <option>분</option>
                    <option>시간</option>
                    <option>일</option>
                  </select>
                </div>
              </div>

              {/* 장소 */}
              <div className="fcs-modal-field">
                <label className="fcs-modal-label">장소</label>
                <input type="text" className="fcs-modal-input" placeholder="장소를 입력하세요." />
              </div>

              {/* 메모 */}
              <div className="fcs-modal-field fcs-modal-field--memo">
                <label className="fcs-modal-label">메모</label>
                <textarea className="fcs-modal-textarea" placeholder="메모를 입력하세요." rows={4} />
              </div>
            </div>

            {/* 컨시어지 서비스 신청 */}
            <div className="fcs-modal-concierge">
              <div className="fcs-modal-concierge-header">
                <div className="fcs-modal-concierge-left">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none">
                    <path d="M12 2L9.19 8.63L2 9.24L7.46 13.97L5.82 21L12 17.27L18.18 21L16.54 13.97L22 9.24L14.81 8.63L12 2Z" fill="#6c72ff"/>
                    <path d="M8 2L6 6.5L1 7L5 11L3.5 16L8 13.5L12.5 16L11 11L15 7L10 6.5L8 2Z" fill="#a78bfa" opacity="0.6"/>
                  </svg>
                  <span className="fcs-modal-concierge-title">컨시어지 서비스 신청</span>
                  <span className="fcs-modal-concierge-badge">일반 등급</span>
                </div>
                <span className="fcs-modal-concierge-vip">VIP 이상 이용 가능</span>
              </div>
            </div>

            {/* 버튼 */}
            <div className="fcs-modal-footer">
              <button className="fcs-modal-btn fcs-modal-btn--cancel" onClick={() => setShowModal(false)}>취소</button>
              <button className="fcs-modal-btn fcs-modal-btn--submit">등록</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
