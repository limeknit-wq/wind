import { useState } from 'react';

/* ─── Types ─── */
type EventColor = 'blue' | 'green' | 'purple' | 'orange' | 'gray';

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

/* ─── Calendar helpers ─── */
function getDaysInMonth(year: number, month: number): number {
  return new Date(year, month, 0).getDate();
}

function getStartDow(year: number, month: number): number {
  return new Date(year, month - 1, 1).getDay(); // 0=Sun
}

/* ─── April 2026 event data (Figma 117:1277) ─── */
const DAYS_DATA: DayData[] = [
  { day: 4,  events: [{ time: '13:00', title: '친구 결혼식', color: 'gray' }] },
  { day: 5,  events: [{ title: '가족 모임', color: 'orange' }] },
  {
    day: 6,
    events: [
      { time: '09:00', title: '주간 기획 회의', color: 'green' },
      { time: '14:00', title: '김철수 고객 미팅', color: 'blue' },
    ],
  },
  {
    day: 8,
    events: [
      { time: '09:00', title: '지점 월간 회의', color: 'green' },
      { time: '14:00', title: '김현수 화재보험 가입', color: 'blue' },
      { time: '16:00', title: '신입 FC 멘토링', color: 'orange' },
    ],
  },
  {
    day: 9,
    events: [
      { time: '11:00', title: '박철수 종신보험 계약', color: 'blue' },
      { time: '15:00', title: '신상품 교육', color: 'purple' },
      { time: '18:00', title: '팀 회식', color: 'gray' },
    ],
  },
  { day: 10, events: [{ time: '17:00', title: '주간 서류 마감', color: 'green' }] },
  { day: 13, holiday: '한글날', events: [] },
  {
    day: 14,
    events: [
      { time: '10:30', title: '치아보험 프로모션', color: 'blue' },
      { time: '17:00', title: '지점 환경 개선', color: 'green' },
    ],
  },
  {
    day: 16,
    events: [
      { time: '10:00', title: '보상 실무 교육', color: 'purple' },
      { time: '15:00', title: '김영수 계약 체결', color: 'blue' },
    ],
  },
  { day: 24, events: [{ time: '10:00', title: '제안서 작성 집중', color: 'green' }] },
  { day: 28, events: [{ time: '09:00', title: '정기 건강검진', color: 'gray' }] },
  {
    day: 30,
    events: [
      { time: '10:00', title: '태아보험 세미나', color: 'purple' },
      { time: '14:00', title: '유진호 고객 미팅', color: 'blue' },
    ],
  },
];

const dayMap = new Map<number, DayData>(DAYS_DATA.map((d) => [d.day, d]));

const DOW_LABELS = ['일', '월', '화', '수', '목', '금', '토'];

const FILTER_TABS: { label: string; color: EventColor | 'all'; dot?: string }[] = [
  { label: '전체', color: 'all' },
  { label: '고객 미팅', color: 'blue', dot: '#3B82F6' },
  { label: '내부 일정', color: 'green', dot: '#10B981' },
  { label: '교육', color: 'purple', dot: '#A855F7' },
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

function evClass(color: EventColor): string {
  return `fcs-event fcs-ev-${color}`;
}

/* ─── Page component ─── */
export default function PlannerSchedule() {
  const now = new Date();
  const [activeFilter, setActiveFilter] = useState<EventColor | 'all'>('all');
  const [currentMonth, setCurrentMonth] = useState({ year: 2026, month: 4 });
  const todayDay = currentMonth.year === now.getFullYear() && currentMonth.month === now.getMonth() + 1
    ? now.getDate()
    : -1;

  const GRID_CELLS = buildGrid(currentMonth.year, currentMonth.month);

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

  function goToday() {
    setCurrentMonth({ year: now.getFullYear(), month: now.getMonth() + 1 });
  }

  function isVisible(ev: CalEvent): boolean {
    if (activeFilter === 'all') return true;
    return ev.color === activeFilter;
  }

  return (
    <div className="fcs">

      {/* ── Top Header ── */}
      <div className="fcs-topheader">
        <div className="fcs-breadcrumb">
          <span className="fcs-breadcrumb-home">홈</span>
          <span className="fcs-breadcrumb-sep">/</span>
          <span className="fcs-breadcrumb-current">AI일정관리</span>
        </div>
        <div className="fcs-topheader-right">
          <div className="fcs-search-wrap">
            <svg className="fcs-search-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
            </svg>
            <input type="text" className="fcs-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcs-icon-btn" aria-label="알림">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" />
            </svg>
          </button>
          <button className="fcs-icon-btn" aria-label="다크모드">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
            </svg>
          </button>
        </div>
      </div>

      {/* ── Page header ── */}
      <div className="fcs-page-header">
        <div className="fcs-page-header-left">
          <h1 className="fcs-page-title">AI일정관리</h1>
          <p className="fcs-page-sub">
            오늘의 주요 일정부터 주간 미팅 스케줄까지 한눈에 파악합니다.
          </p>
        </div>
        <button className="fcs-add-btn">
          <span className="material-symbols-rounded">add</span>
          새 일정 추가
        </button>
      </div>

      {/* ── Calendar panel ── */}
      <div className="fcs-cal-panel">
        {/* Panel header bar: month nav + 오늘 + filter tabs */}
        <div className="fcs-cal-toolbar">
          <div className="fcs-month-nav">
            <button className="fcs-month-nav-btn" onClick={prevMonth} aria-label="이전 달">&lt;</button>
            <span className="fcs-month-label">
              {currentMonth.year}년 {currentMonth.month}월
            </span>
            <button className="fcs-month-nav-btn" onClick={nextMonth} aria-label="다음 달">&gt;</button>
          </div>
          <button className="fcs-today-btn" onClick={goToday}>오늘</button>
          <div className="fcs-filter-tabs">
            {FILTER_TABS.map((tab) => (
              <button
                key={tab.label}
                className={`fcs-filter-tab${activeFilter === tab.color ? ' active' : ''}`}
                onClick={() => setActiveFilter(tab.color)}
              >
                {tab.dot && (
                  <span
                    className="fcs-filter-tab-dot"
                    style={{ background: tab.dot }}
                  />
                )}
                {tab.label}
              </button>
            ))}
          </div>
        </div>

        {/* DOW header */}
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

        {/* Calendar grid */}
        <div className="fcs-cal-grid">
          {GRID_CELLS.map((cell, idx) => {
            const col      = idx % 7;
            const data     = cell.isCurrentMonth ? dayMap.get(cell.day) : undefined;
            const isToday  = cell.isCurrentMonth && cell.day === todayDay;
            const isHoliday = !!data?.holiday;

            let cellCls = 'fcs-cal-cell';
            if (!cell.isCurrentMonth) cellCls += ' other-month';
            if (isToday)              cellCls += ' today';
            if (isHoliday)            cellCls += ' holiday';

            let numCls = 'fcs-day-num';
            if (col === 0) numCls += ' sun';
            if (col === 6) numCls += ' sat';

            const visibleEvents = (data?.events ?? []).filter(isVisible);

            return (
              <div key={idx} className={cellCls}>
                <span className={numCls}>{cell.day}</span>

                {isHoliday && data?.holiday && (
                  <span className="fcs-holiday-label">{data.holiday}</span>
                )}

                {visibleEvents.map((ev, ei) => (
                  ev.time ? (
                    <div key={ei} className={evClass(ev.color)}>
                      <span className="fcs-event-time">{ev.time}</span>
                      <span className="fcs-event-title">{ev.title}</span>
                    </div>
                  ) : (
                    <div key={ei} className={`${evClass(ev.color)} fcs-event--allday`}>
                      <span className="fcs-event-time">종일</span>
                      <span className="fcs-event-title">{ev.title}</span>
                    </div>
                  )
                ))}
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
