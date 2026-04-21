import { useState } from 'react';

/* ─── Types ─── */
type EventColor = 'blue' | 'green' | 'orange' | 'gray';

interface CalEvent {
  time?: string;  // undefined = all-day
  title: string;
  color: EventColor;
}

interface DayData {
  day: number;
  events: CalEvent[];
  holiday?: string;
}

/* ─── Calendar constants for Oct 2023 ─── */
// Oct 1, 2023 = Sunday (DOW index 0)
const OCT_2023_START_DOW = 0; // Sunday
const OCT_2023_DAYS      = 31;

const DAYS_DATA: DayData[] = [
  {
    day: 1,
    events: [{ title: '가족 모임', color: 'gray' }],
  },
  {
    day: 2,
    events: [
      { time: '09:00', title: '주간 기획 회의', color: 'green' },
      { time: '14:00', title: '김철수 고객 미팅', color: 'blue' },
    ],
  },
  {
    day: 3,
    events: [
      { time: '14:00', title: '이영희 고객 상담', color: 'blue' },
      { time: '16:30', title: '지점장 면담', color: 'green' },
    ],
  },
  {
    day: 4,
    events: [{ time: '13:00', title: '자동차 보험 교육', color: 'orange' }],
  },
  {
    day: 5,
    events: [
      { time: '11:00', title: '박철수 종신보험 계약', color: 'blue' },
      { time: '15:00', title: '신상품 교육', color: 'orange' },
      { time: '18:00', title: '팀 회식', color: 'gray' },
    ],
  },
  {
    day: 6,
    events: [{ time: '17:00', title: '주간 서류 마감', color: 'green' }],
  },
  {
    day: 9,
    holiday: '한글날',
    events: [],
  },
  {
    day: 10,
    events: [
      { time: '13:30', title: '최민지 자동차보험', color: 'blue' },
      { time: '16:00', title: '화재보험 세미나', color: 'orange' },
    ],
  },
  {
    day: 16,
    events: [
      { time: '09:00', title: '지점 월간 회의', color: 'green' },
      { time: '14:00', title: '김현수 화재보험 가입', color: 'blue' },
      { time: '16:00', title: '신입 FC 멘토링', color: 'orange' },
    ],
  },
  {
    day: 24,
    events: [{ time: '09:00', title: '정기 건강검진', color: 'gray' }],
  },
  {
    day: 27,
    events: [
      { time: '09:00', title: '월말 마감 준비', color: 'green' },
      { time: '16:00', title: '우수사원 시상식', color: 'gray' },
    ],
  },
];

// Build lookup map: day → DayData
const dayMap = new Map<number, DayData>(DAYS_DATA.map((d) => [d.day, d]));

const DOW_LABELS = ['일', '월', '화', '수', '목', '금', '토'];

const FILTER_TABS: { label: string; color: EventColor | 'all'; dot: string }[] = [
  { label: '전체', color: 'all', dot: 'var(--accent)' },
  { label: '고객 미팅', color: 'blue', dot: 'var(--color-info)' },
  { label: '내부 일정', color: 'green', dot: 'var(--color-success)' },
  { label: '교육', color: 'orange', dot: 'var(--color-warning)' },
];

const TODAY_DAY = 24; // highlight day 24 as "today" per design

/* ─── Build grid cells ─── */
// Total slots: 6 rows × 7 cols = 42
// Prev month fills the blanks at the start (Sep 2023 had 30 days)
interface GridCell {
  day: number;
  isCurrentMonth: boolean;
  dowIndex: number; // 0=Sun … 6=Sat
}

function buildGrid(): GridCell[] {
  const cells: GridCell[] = [];

  // Leading cells from previous month (Sep 2023)
  const SEP_DAYS = 30;
  for (let i = OCT_2023_START_DOW - 1; i >= 0; i--) {
    cells.push({ day: SEP_DAYS - i, isCurrentMonth: false, dowIndex: OCT_2023_START_DOW - 1 - i });
  }

  // October days
  for (let d = 1; d <= OCT_2023_DAYS; d++) {
    const col = (OCT_2023_START_DOW + d - 1) % 7;
    cells.push({ day: d, isCurrentMonth: true, dowIndex: col });
  }

  // Trailing cells (November)
  let novDay = 1;
  while (cells.length < 42) {
    const col = cells.length % 7;
    cells.push({ day: novDay++, isCurrentMonth: false, dowIndex: col });
  }

  return cells;
}

const GRID_CELLS = buildGrid();

/* ─── Mini calendar grid for aside ─── */
function buildMiniGrid(): { day: number; isCurrentMonth: boolean }[] {
  const cells: { day: number; isCurrentMonth: boolean }[] = [];
  const SEP_DAYS = 30;
  for (let i = OCT_2023_START_DOW - 1; i >= 0; i--) {
    cells.push({ day: SEP_DAYS - i, isCurrentMonth: false });
  }
  for (let d = 1; d <= OCT_2023_DAYS; d++) {
    cells.push({ day: d, isCurrentMonth: true });
  }
  while (cells.length < 42) {
    cells.push({ day: cells.length - OCT_2023_DAYS - OCT_2023_START_DOW + 1, isCurrentMonth: false });
  }
  return cells;
}

const MINI_GRID = buildMiniGrid();

/* ─── Event color class helper ─── */
function evClass(color: EventColor): string {
  return `fcs-event fcs-ev-${color}`;
}

/* ─── Page component ─── */
export default function PlannerSchedule() {
  const [activeFilter, setActiveFilter] = useState<EventColor | 'all'>('all');
  const [currentMonth] = useState({ year: 2023, month: 10 });

  function isVisible(ev: CalEvent): boolean {
    if (activeFilter === 'all') return true;
    return ev.color === activeFilter;
  }

  return (
    <div className="fcs">

      {/* ── Page header ── */}
      <div className="fcs-page-header">
        <div className="fcs-page-header-left">
          <h1 className="fcs-page-title">일정 관리</h1>
          <p className="fcs-page-sub">
            이번 달의 주요 업무 일정과 고객 미팅을 효율적으로 관리하세요.
          </p>
        </div>
        <button className="fcs-add-btn">
          <span className="material-symbols-rounded">add</span>
          새 일정 추가
        </button>
      </div>

      {/* ── Main layout ── */}
      <div className="fcs-main">

        {/* Left aside */}
        <aside className="fcs-aside">

          {/* Aside banner with background image */}
          <div className="fcs-aside-banner">
            <img
              src="/schedule/Background_99_8.png"
              alt="aside background"
              className="fcs-aside-banner-img"
            />
          </div>

          {/* Month navigator */}
          <div className="fcs-month-nav">
            <button className="fcs-month-nav-btn">&lt;</button>
            <span className="fcs-month-label">
              {currentMonth.year}년 {currentMonth.month}월
            </span>
            <button className="fcs-month-nav-btn">&gt;</button>
          </div>

          {/* Mini calendar */}
          <div className="fcs-mini-cal">
            <div className="fcs-mini-cal-dow">
              {DOW_LABELS.map((d, i) => (
                <div
                  key={d}
                  className={`fcs-mini-dow${i === 0 ? ' sun' : i === 6 ? ' sat' : ''}`}
                >
                  {d}
                </div>
              ))}
            </div>
            <div className="fcs-mini-cal-grid">
              {MINI_GRID.map((cell, idx) => {
                const col = idx % 7;
                const hasEvent = cell.isCurrentMonth && dayMap.has(cell.day) && (dayMap.get(cell.day)!.events.length > 0 || dayMap.get(cell.day)!.holiday !== undefined);
                const isToday  = cell.isCurrentMonth && cell.day === TODAY_DAY;
                let cls = 'fcs-mini-day';
                if (!cell.isCurrentMonth) cls += ' other-month';
                if (isToday) cls += ' today';
                if (hasEvent && !isToday) cls += ' has-event';
                if (col === 0) cls += ' sun-col';
                if (col === 6) cls += ' sat-col';
                return (
                  <div key={idx} className={cls}>
                    {cell.day}
                  </div>
                );
              })}
            </div>
          </div>

          {/* Filter tabs */}
          <div className="fcs-filter-tabs">
            {FILTER_TABS.map((tab) => (
              <button
                key={tab.label}
                className={`fcs-filter-tab${activeFilter === tab.color ? ' active' : ''}`}
                onClick={() => setActiveFilter(tab.color)}
              >
                <span
                  className="fcs-filter-tab-dot"
                  style={{ background: tab.dot }}
                />
                {tab.label}
              </button>
            ))}
          </div>

        </aside>

        {/* Right calendar panel */}
        <div className="fcs-cal-panel">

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
              const isToday  = cell.isCurrentMonth && cell.day === TODAY_DAY;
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
                      <div key={ei} className={`fcs-event-allday fcs-ev-${ev.color}`}>
                        {ev.title}
                      </div>
                    )
                  ))}
                </div>
              );
            })}
          </div>

        </div>
      </div>
    </div>
  );
}
