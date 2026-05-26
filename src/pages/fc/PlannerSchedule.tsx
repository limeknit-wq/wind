import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  CalendarPlusIcon,
  CalendarIcon,
  ChevronDownIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
} from '../../components/shared/icons';
import { FcModal, FcSelect, PlannerTopBar } from '../../components/fc';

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

const MAX_VISIBLE_EVENTS = 4;

/* ─── 오늘의 일정 (사이드바) ─── */
const TODAY_SCHEDULES: TodaySchedule[] = [
  {
    time: '09:30',
    ampm: 'AM',
    title: '보장 분석: 종신보험',
    subtitle: '고객: 이민수 • Zoom 화상',
    color: 'blue',
    bold: true,
  },
  {
    time: '11:00',
    ampm: 'AM',
    title: '신규 고객 상담',
    subtitle: '소개: 김철수 팀장님',
    color: 'blue',
  },
  {
    time: '13:00',
    ampm: 'PM',
    title: '신상품 교육 수강',
    subtitle: '치아보험 약관 변경 사항',
    color: 'purple',
  },
  {
    time: '14:00',
    ampm: 'PM',
    title: '지점 전략 회의',
    subtitle: '11월 목표 달성 전략 공유',
    color: 'green',
  },
  {
    time: '17:30',
    ampm: 'PM',
    title: '개인 일정: 헬스장',
    subtitle: '주 3회 운동',
    color: 'gray',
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
  { hour: 22, label: '' },
];

/* ─── 주간 뷰 샘플 일정 (day: 0=일, 1=월, ..., 6=토) ─── */
interface WeeklyEventSample {
  day: number;
  startH: number;
  startM: number;
  durationMin: number;
  title: string;
  color: 'blue' | 'green' | 'purple' | 'orange' | 'gray';
}
const WEEKLY_SAMPLE_EVENTS: WeeklyEventSample[] = [
  { day: 1, startH: 9, startM: 30, durationMin: 60, title: '보장 분석: 종신보험', color: 'blue' },
  { day: 1, startH: 14, startM: 0, durationMin: 90, title: '지점 전략 회의', color: 'green' },
  { day: 2, startH: 10, startM: 0, durationMin: 30, title: '신규 고객 상담', color: 'blue' },
  { day: 2, startH: 13, startM: 0, durationMin: 60, title: '치아보험 약관 교육', color: 'purple' },
  { day: 2, startH: 18, startM: 0, durationMin: 60, title: '헬스장', color: 'gray' },
  { day: 3, startH: 11, startM: 30, durationMin: 30, title: '본부 회의', color: 'green' },
  { day: 3, startH: 15, startM: 0, durationMin: 60, title: '고객 미팅: 김철수', color: 'blue' },
  { day: 4, startH: 9, startM: 0, durationMin: 120, title: '제휴 워크숍', color: 'orange' },
  { day: 4, startH: 14, startM: 30, durationMin: 60, title: '신상품 교육', color: 'purple' },
  { day: 5, startH: 10, startM: 0, durationMin: 60, title: '주간 정산', color: 'green' },
  { day: 5, startH: 16, startM: 0, durationMin: 90, title: '실적 리포트 작성', color: 'orange' },
  { day: 5, startH: 19, startM: 0, durationMin: 60, title: '저녁 식사 미팅', color: 'gray' },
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
  const navigate = useNavigate();
  const now = new Date();
  const [viewMode, setViewMode] = useState<ViewMode>('monthly');
  const [currentMonth, setCurrentMonth] = useState({ year: now.getFullYear(), month: now.getMonth() + 1 });
  const [selectedDate, setSelectedDate] = useState<{ year: number; month: number; day: number } | null>(null);
  const [weekStart, setWeekStart] = useState<Date>(() => getWeekStart(now));
  const [showModal, setShowModal] = useState(false);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [calendarFilterOpen, setCalendarFilterOpen] = useState(true);
  const [todayScheduleOpen, setTodayScheduleOpen] = useState(true);
  // 알림 설정 모달 셀렉트 상태 (mock 단계)
  const [alarmChannel, setAlarmChannel] = useState('앱 알림');
  const [alarmUnit, setAlarmUnit] = useState('분');

  /* 캘린더 표시 내용 체크박스 */
  const [filters, setFilters] = useState({
    personal: true,
    meeting: true,
    education: true,
    internal: true,
    other: true,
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

      <PlannerTopBar
        breadcrumb={[{ label: '일정 관리' }]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Main content: left (header + calendar) | right (sidebar) ── */}
      <div className={`fcs-main-layout${sidebarOpen ? '' : ' fcs-main-layout--collapsed'}`}>

        <div className="fcs-left-section">
        {/* ── Page header ── */}
        <div className="fcs-page-header">
          <h1 className="fcs-page-title">일정 관리</h1>
          <button className="fcs-add-btn" onClick={() => setShowModal(true)}>
            <CalendarPlusIcon size={20} />
            일정 추가
          </button>
        </div>

        {/* ── Calendar panel ── */}
        <div className="fcs-cal-panel">
          {/* Toolbar */}
          <div className="fcs-cal-toolbar">
            <div className="fcs-month-nav">
              <button className="fcs-month-nav-btn" onClick={handlePrev} aria-label="이전"><ChevronLeftIcon size={18} /></button>
              <span className="fcs-month-label">{navLabel}</span>
              <button className="fcs-month-nav-btn" onClick={handleNext} aria-label="다음"><ChevronRightIcon size={18} /></button>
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
                  const isSelected = cell.isCurrentMonth
                    && selectedDate?.year === currentMonth.year
                    && selectedDate?.month === currentMonth.month
                    && selectedDate?.day === cell.day;

                  let cellCls = 'fcs-cal-cell';
                  if (!cell.isCurrentMonth) cellCls += ' other-month';
                  if (isToday) cellCls += ' today';
                  if (isSelected) cellCls += ' selected';

                  let numCls = 'fcs-day-num';
                  if (col === 0) numCls += ' sun';
                  if (col === 6) numCls += ' sat';

                  const allEvents = data?.events ?? [];
                  const visibleEvents = allEvents.filter(isEventVisible);
                  const showMore = visibleEvents.length > MAX_VISIBLE_EVENTS;
                  const displayEvents = showMore ? visibleEvents.slice(0, MAX_VISIBLE_EVENTS) : visibleEvents;
                  const moreCount = visibleEvents.length - MAX_VISIBLE_EVENTS;

                  return (
                    <div
                      key={idx}
                      className={cellCls}
                      onClick={() => {
                        if (cell.isCurrentMonth) {
                          setSelectedDate({ year: currentMonth.year, month: currentMonth.month, day: cell.day });
                        }
                      }}
                      style={{ cursor: cell.isCurrentMonth ? 'pointer' : 'default' }}
                    >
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
                  const isSelected2 = selectedDate?.year === date.getFullYear()
                    && selectedDate?.month === date.getMonth() + 1
                    && selectedDate?.day === date.getDate();
                  return (
                    <div
                      key={i}
                      className={`fcs-weekly-dow${isToday2 ? ' today' : ''}${isSelected2 ? ' selected' : ''}${i === 0 ? ' sun' : i === 6 ? ' sat' : ''}`}
                      onClick={() => setSelectedDate({ year: date.getFullYear(), month: date.getMonth() + 1, day: date.getDate() })}
                      style={{ cursor: 'pointer' }}
                    >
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
                      const dow = date.getDay();
                      const cellEvents = WEEKLY_SAMPLE_EVENTS.filter(
                        (ev) => ev.day === dow && ev.startH === slot.hour
                      );
                      return (
                        <div key={di} className="fcs-weekly-cell">
                          {cellEvents.map((ev, ei) => {
                            const endMin = ev.startH * 60 + ev.startM + ev.durationMin;
                            const endH = Math.floor(endMin / 60);
                            const endM = endMin % 60;
                            const startLabel = `${String(ev.startH).padStart(2, '0')}:${String(ev.startM).padStart(2, '0')}`;
                            const endLabel = `${String(endH).padStart(2, '0')}:${String(endM).padStart(2, '0')}`;
                            return (
                              <div
                                key={ei}
                                className={`fcs-weekly-event fcs-ev-${ev.color}`}
                                style={{
                                  position: 'absolute',
                                  top: `calc(${(ev.startM / 60) * 100}% + 2px)`,
                                  left: 4,
                                  right: 4,
                                  height: `calc(${(ev.durationMin / 60) * 100}% - 4px)`,
                                  zIndex: 2,
                                }}
                              >
                                <span className="fcs-weekly-event-time">{startLabel}~{endLabel}</span>
                                <span className="fcs-weekly-event-title">{ev.title}</span>
                              </div>
                            );
                          })}
                        </div>
                      );
                    })}
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
        </div>

        {/* ── Sidebar toggle button ── */}
        <button
          className={`fcs-sidebar-toggle${sidebarOpen ? '' : ' collapsed'}`}
          onClick={() => setSidebarOpen(!sidebarOpen)}
          aria-label={sidebarOpen ? '사이드바 접기' : '사이드바 펼치기'}
        >
          {sidebarOpen ? <ChevronRightIcon size={16} /> : <ChevronLeftIcon size={16} />}
        </button>

        {/* ── Right Sidebar ── */}
        {sidebarOpen && (
          <aside className="fcs-sidebar">
            {/* Mini Calendar */}
            <div className="fcs-sidebar-section">
              <div className="fcs-mini-cal-header">
                <button className="fcs-mini-cal-nav" onClick={handlePrev}><ChevronLeftIcon size={14} /></button>
                <span className="fcs-mini-cal-label">{currentMonth.year}년 {currentMonth.month}월</span>
                <button className="fcs-mini-cal-nav" onClick={handleNext}><ChevronRightIcon size={14} /></button>
              </div>
              <div className="fcs-mini-cal-grid">
                {DOW_LABELS.map((d) => (
                  <span key={d} className="fcs-mini-cal-dow">{d}</span>
                ))}
                {GRID_CELLS.map((cell, idx) => {
                  const isToday3 = cell.isCurrentMonth && cell.day === todayDay;
                  const isSelected3 = cell.isCurrentMonth
                    && selectedDate?.year === currentMonth.year
                    && selectedDate?.month === currentMonth.month
                    && selectedDate?.day === cell.day;
                  return (
                    <span
                      key={idx}
                      className={`fcs-mini-cal-day${!cell.isCurrentMonth ? ' other' : ''}${isToday3 ? ' today' : ''}${isSelected3 ? ' selected' : ''}`}
                      onClick={() => {
                        if (cell.isCurrentMonth) {
                          const target = new Date(currentMonth.year, currentMonth.month - 1, cell.day);
                          setSelectedDate({ year: currentMonth.year, month: currentMonth.month, day: cell.day });
                          setWeekStart(getWeekStart(target));
                          if (viewMode === 'monthly') {
                            setCurrentMonth({ year: currentMonth.year, month: currentMonth.month });
                          }
                        }
                      }}
                    >
                      {cell.day}
                    </span>
                  );
                })}
              </div>
            </div>

            <hr className="fcs-sidebar-divider" />

            {/* 캘린더 표시 내용 */}
            <div className="fcs-sidebar-section">
              <div className="fcs-sidebar-section-header" onClick={() => setCalendarFilterOpen(!calendarFilterOpen)}>
                <h3 className="fcs-sidebar-title">캘린더 표시 내용</h3>
                <span className={`fcs-sidebar-arrow${calendarFilterOpen ? ' open' : ''}`}>
                  <ChevronDownIcon size={12} />
                </span>
              </div>
              {calendarFilterOpen && (
                <div className="fcs-sidebar-filter-list">
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.personal} onChange={(e) => setFilters({ ...filters, personal: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: 'var(--event-gray)' }} />
                    <span className="fcs-sidebar-check-label">개인 일정</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.meeting} onChange={(e) => setFilters({ ...filters, meeting: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: 'var(--event-blue)' }} />
                    <span className="fcs-sidebar-check-label">고객 미팅</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.education} onChange={(e) => setFilters({ ...filters, education: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: 'var(--event-purple)' }} />
                    <span className="fcs-sidebar-check-label">교육</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.internal} onChange={(e) => setFilters({ ...filters, internal: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: 'var(--event-green)' }} />
                    <span className="fcs-sidebar-check-label">내부 일정</span>
                  </label>
                  <label className="fcs-sidebar-check">
                    <input type="checkbox" checked={filters.other} onChange={(e) => setFilters({ ...filters, other: e.target.checked })} />
                    <span className="fcs-sidebar-check-dot" style={{ background: '#FB923C' }} />
                    <span className="fcs-sidebar-check-label">기타</span>
                  </label>
                </div>
              )}
            </div>

            <hr className="fcs-sidebar-divider" />

            {/* 오늘의 일정 */}
            <div className="fcs-sidebar-section">
              <div className="fcs-sidebar-section-header" onClick={() => setTodayScheduleOpen(!todayScheduleOpen)}>
                <h3 className="fcs-sidebar-title">오늘의 일정</h3>
                <span className={`fcs-sidebar-arrow${todayScheduleOpen ? ' open' : ''}`}>
                  <ChevronDownIcon size={12} />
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
                    </div>
                  ))}
                </div>
              )}
            </div>
          </aside>
        )}
      </div>

      {/* ── 일정 추가 모달 ── */}
      <FcModal
        open={showModal}
        onClose={() => setShowModal(false)}
        title="일정 추가"
        footer={
          <>
            <button className="fcs-modal-btn fcs-modal-btn--cancel" onClick={() => setShowModal(false)}>취소</button>
            <button className="fcs-modal-btn fcs-modal-btn--submit">등록</button>
          </>
        }
      >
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
              <label className="fcs-modal-radio">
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
                <span className="fcs-modal-cal-icon"><CalendarIcon size={18} /></span>
              </div>
              <div className="fcs-modal-time-range">
                <input type="text" className="fcs-modal-input fcs-modal-input--time" defaultValue="09 : 00" readOnly />
                <span className="fcs-modal-tilde">~</span>
                <input type="text" className="fcs-modal-input fcs-modal-input--time fcs-modal-input--time-end" defaultValue="11 : 00" readOnly />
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
              <FcSelect
                className="fcs-modal-select fcs-modal-select--accent"
                value={alarmChannel}
                onChange={setAlarmChannel}
                options={['앱 알림', '이메일', 'SMS']}
              />
              <input type="text" className="fcs-modal-input fcs-modal-input--num" defaultValue="30" />
              <FcSelect
                className="fcs-modal-select"
                value={alarmUnit}
                onChange={setAlarmUnit}
                options={['분', '시간', '일']}
              />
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
              <span className="material-symbols-rounded" style={{ fontSize: 24, color: 'var(--color-lavender)' }}>cleaning_services</span>
              <span className="fcs-modal-concierge-title">컨시어지 서비스 신청</span>
              <span className="fcs-modal-concierge-badge">일반 등급</span>
            </div>
            <div className="fcs-modal-concierge-right">
              <span className="fcs-modal-concierge-vip">VIP 이상 이용 가능</span>
              <span className="fcs-modal-concierge-chevron material-symbols-rounded" style={{ fontSize: 24 }}>expand_more</span>
            </div>
          </div>
        </div>
      </FcModal>
    </div>
  );
}
