import { useEffect, useMemo, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';
import type { PlannerScheduleItem, PlannerScheduleType } from '../../types';
import {
  CalendarPlusIcon,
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
  id?: number;            // 서버 일정 id (클릭 → 수정 모달)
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
  return new Date(year, month - 1, 1).getDay();
}

function getWeekStart(date: Date): Date {
  const d = new Date(date);
  d.setDate(d.getDate() - d.getDay());
  d.setHours(0, 0, 0, 0);
  return d;
}

/* dayMap / prevMonthDayMap은 컴포넌트 내부에서 fetched 데이터로 useMemo 생성. */

const DOW_LABELS = ['일', '월', '화', '수', '목', '금', '토'];

const MAX_VISIBLE_EVENTS = 4;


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
  const location = useLocation();
  const now = new Date();
  const [viewMode, setViewMode] = useState<ViewMode>('monthly');
  const [currentMonth, setCurrentMonth] = useState({ year: now.getFullYear(), month: now.getMonth() + 1 });
  const [selectedDate, setSelectedDate] = useState<{ year: number; month: number; day: number } | null>(null);
  const [weekStart, setWeekStart] = useState<Date>(() => getWeekStart(now));
  const [showModal, setShowModal] = useState(false);
  const [modalMode, setModalMode] = useState<'create' | 'edit'>('create');
  const [editingScheduleId, setEditingScheduleId] = useState<number | null>(null);

  // 다른 화면에서 navigate('/planner/schedule', { state: { openCreate: true } }) 로 진입 시 일정 추가 모달 자동 오픈
  useEffect(() => {
    const st = location.state as { openCreate?: boolean } | null;
    if (st?.openCreate) {
      setModalMode('create');
      setEditingScheduleId(null);
      setShowModal(true);
      // 뒤로가기/새로고침 시 재오픈 방지 — state 클리어
      navigate(location.pathname, { replace: true, state: null });
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  type EventType = 'personal' | 'meeting' | 'education' | 'internal' | 'other';
  const [eventType, setEventType] = useState<EventType>('personal');
  const [scheduleTitle, setScheduleTitle] = useState('');
  const [scheduleMemo, setScheduleMemo] = useState('');
  const [submitting, setSubmitting] = useState(false);

  // EventType('personal' 등 내부 코드) → DB 저장값 한글
  const EVENT_TYPE_LABEL: Record<EventType, PlannerScheduleType> = {
    personal: '개인 일정',
    meeting: '고객 미팅',
    education: '교육',
    internal: '내부 일정',
    other: '기타',
  };

  const handleSubmitSchedule = async () => {
    if (submitting) return;
    const title = scheduleTitle.trim();
    if (!title) {
      alert('제목을 입력해주세요');
      return;
    }
    if (!scheduleDate) {
      alert('일정 날짜를 선택해주세요');
      return;
    }
    if (eventType === 'meeting' && selectedCustomerId == null) {
      alert('고객 미팅은 고객을 선택해주세요');
      return;
    }
    if (!allDay) {
      if (!/^\d{2}:\d{2}$/.test(startTime) || !/^\d{2}:\d{2}$/.test(endTime)) {
        alert('시작/종료 시간을 확인해주세요');
        return;
      }
      if (endTime < startTime) {
        alert('종료 시간이 시작 시간보다 빠를 수 없습니다');
        return;
      }
    }
    const body = {
      title,
      scheduleType: EVENT_TYPE_LABEL[eventType],
      customerId: eventType === 'meeting' ? selectedCustomerId : null,
      scheduleDate,
      startTime: allDay ? null : startTime,
      endTime: allDay ? null : endTime,
      allDay,
      memo: scheduleMemo.trim() || null,
    };
    try {
      setSubmitting(true);
      if (modalMode === 'edit' && editingScheduleId != null) {
        await plannerApi.schedule.update(editingScheduleId, body);
      } else {
        await plannerApi.schedule.create(body);
      }
      setShowModal(false);
      // showModal=false로 바뀌면 위 fetch useEffect가 자동으로 캘린더/사이드바 refetch
    } catch (err) {
      alert('일정 저장 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setSubmitting(false);
    }
  };

  const handleDeleteSchedule = async () => {
    if (modalMode !== 'edit' || editingScheduleId == null || submitting) return;
    if (!confirm('이 일정을 삭제하시겠습니까?')) return;
    try {
      setSubmitting(true);
      await plannerApi.schedule.remove(editingScheduleId);
      setShowModal(false);
    } catch (err) {
      alert('일정 삭제 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setSubmitting(false);
    }
  };

  const openEditModal = (id: number) => {
    setEditingScheduleId(id);
    setModalMode('edit');
    setShowModal(true);
  };

  // 서버에서 받은 일정. 월간/주간 메인뷰 + mini 캘린더 공용 (currentMonth/weekStart 기준 범위 fetch).
  const [scheduleItems, setScheduleItems] = useState<PlannerScheduleItem[]>([]);
  // 사이드바 "오늘의 일정" 전용 (오늘 날짜만)
  const [todayItems, setTodayItems] = useState<PlannerScheduleItem[]>([]);

  const toYmdStr = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

  // 일정유형 → 캘린더 색 (사이드바 필터 색 dot과 일치)
  const typeToColor = (t: PlannerScheduleType): EventColor => {
    switch (t) {
      case '개인 일정': return 'gray';
      case '고객 미팅': return 'blue';
      case '교육': return 'purple';
      case '내부 일정': return 'green';
      case '기타': return 'orange';
    }
  };

  // 메인 캘린더 fetch: 월간 = 표시 월의 그리드 전체 범위 (이전·다음월 일부 포함), 주간 = 7일
  useEffect(() => {
    let aborted = false;
    (async () => {
      try {
        let from: string;
        let to: string;
        if (viewMode === 'monthly') {
          // 캘린더 그리드에 보이는 전체 범위: 그 달 1일 ~ 마지막일 + 앞뒤 여유 7일
          const start = new Date(currentMonth.year, currentMonth.month - 1, 1);
          start.setDate(start.getDate() - 7);
          const end = new Date(currentMonth.year, currentMonth.month, 0);
          end.setDate(end.getDate() + 7);
          from = toYmdStr(start);
          to = toYmdStr(end);
        } else {
          const end = new Date(weekStart);
          end.setDate(end.getDate() + 6);
          from = toYmdStr(weekStart);
          to = toYmdStr(end);
        }
        const res = await plannerApi.schedule.getRange({ from, to });
        if (!aborted) setScheduleItems(res.data as unknown as PlannerScheduleItem[]);
      } catch (err) {
        if (!aborted) {
          console.error(err);
          setScheduleItems([]);
        }
      }
    })();
    return () => { aborted = true; };
  }, [viewMode, currentMonth.year, currentMonth.month, weekStart, showModal]);

  // 사이드바 "선택일 일정" — selectedDate 있으면 그 날짜, 없으면 오늘.
  // 모달 닫힐 때마다 새로고침 (등록·수정 직후 반영).
  useEffect(() => {
    let aborted = false;
    const targetYmd = selectedDate
      ? `${selectedDate.year}-${String(selectedDate.month).padStart(2, '0')}-${String(selectedDate.day).padStart(2, '0')}`
      : toYmdStr(now);
    (async () => {
      try {
        const res = await plannerApi.schedule.getByDate(targetYmd);
        if (!aborted) setTodayItems(res.data as unknown as PlannerScheduleItem[]);
      } catch {
        if (!aborted) setTodayItems([]);
      }
    })();
    return () => { aborted = true; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [showModal, selectedDate?.year, selectedDate?.month, selectedDate?.day]);

  // 고객 자동완성 (고객 미팅 유형일 때만 노출)
  const [customerKeyword, setCustomerKeyword] = useState('');
  const [customerResults, setCustomerResults] = useState<Array<{ id: number; name: string; phone: string; birthDate: string | null }>>([]);
  const [selectedCustomerId, setSelectedCustomerId] = useState<number | null>(null);
  const [customerDropdownOpen, setCustomerDropdownOpen] = useState(false);

  // 일정 시간 입력
  const toYmd = (d: Date) =>
    `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  const [scheduleDate, setScheduleDate] = useState(() => toYmd(new Date()));
  const [startTime, setStartTime] = useState('09:00');
  const [endTime, setEndTime] = useState('10:00');
  const [allDay, setAllDay] = useState(false);


  // 모달 열 때 입력 초기화 — create면 빈 값, edit면 서버에서 상세 fetch 후 prefill
  useEffect(() => {
    if (!showModal) return;
    if (modalMode === 'create') {
      setScheduleTitle('');
      setEventType('personal');
      setCustomerKeyword('');
      setSelectedCustomerId(null);
      setCustomerDropdownOpen(false);
      // 캘린더에서 선택한 날짜가 있으면 그 날짜를 디폴트, 없으면 오늘
      const defaultDate = selectedDate
        ? `${selectedDate.year}-${String(selectedDate.month).padStart(2, '0')}-${String(selectedDate.day).padStart(2, '0')}`
        : toYmd(new Date());
      setScheduleDate(defaultDate);
      setStartTime('09:00');
      setEndTime('10:00');
      setAllDay(false);
      setScheduleMemo('');
    } else if (modalMode === 'edit' && editingScheduleId != null) {
      (async () => {
        try {
          const res = await plannerApi.schedule.getDetail(editingScheduleId);
          const it = res.data as unknown as PlannerScheduleItem;
          setScheduleTitle(it.title);
          // 한글 → EventType 코드 역매핑
          const reverse: Record<PlannerScheduleType, EventType> = {
            '개인 일정': 'personal',
            '고객 미팅': 'meeting',
            '교육': 'education',
            '내부 일정': 'internal',
            '기타': 'other',
          };
          setEventType(reverse[it.scheduleType] ?? 'meeting');
          setSelectedCustomerId(it.customerId);
          setCustomerKeyword(it.customerName ?? '');
          setCustomerDropdownOpen(false);
          setScheduleDate(it.scheduleDate);
          setStartTime(it.startTime ?? '09:00');
          setEndTime(it.endTime ?? '10:00');
          setAllDay(it.allDay);
          setScheduleMemo(it.memo ?? '');
        } catch (err) {
          alert('일정 정보를 불러올 수 없습니다: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
          setShowModal(false);
        }
      })();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [showModal, modalMode, editingScheduleId]);

  // 키워드 디바운스 검색 (250ms). 고객 미팅이 아니거나 입력 비어있으면 검색 X.
  // 백엔드: 이름·휴대전화 contains 매칭 → "김" → 김X 다 표시, "김종완" → 한 명만.
  useEffect(() => {
    if (eventType !== 'meeting') {
      setCustomerResults([]);
      return;
    }
    // 고객 선택 직후엔 input 에 "이름(전화)" 가 들어 있으므로 검색 트리거 skip
    if (selectedCustomerId != null) return;
    const kw = customerKeyword.trim();
    if (kw.length === 0) {
      setCustomerResults([]);
      return;
    }
    const handle = setTimeout(async () => {
      try {
        const res = await plannerApi.customer.getList({
          keyword: kw,
          size: 20,
          sort: '이름순',
        });
        const data = res.data as unknown as { content: Array<{ id: number; name: string; phone: string; birthDate: string | null }> };
        setCustomerResults(data.content ?? []);
      } catch {
        setCustomerResults([]);
      }
    }, 250);
    return () => clearTimeout(handle);
  }, [customerKeyword, eventType, selectedCustomerId]);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [calendarFilterOpen, setCalendarFilterOpen] = useState(true);
  const [todayScheduleOpen, setTodayScheduleOpen] = useState(true);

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

  // fetched scheduleItems → 월간 캘린더용 dayMap (현재 월) + prevMonthDayMap (이전 월)
  const buildDayMap = (ymPrefix: string): Map<number, DayData> => {
    const m = new Map<number, DayData>();
    for (const it of scheduleItems) {
      if (!it.scheduleDate.startsWith(ymPrefix)) continue;
      const day = parseInt(it.scheduleDate.slice(8, 10), 10);
      const ev: CalEvent = {
        id: it.id,
        time: it.allDay ? undefined : (it.startTime ?? undefined),
        title: it.allDay ? `종일 ${it.title}` : it.title,
        color: typeToColor(it.scheduleType),
      };
      const cur = m.get(day);
      if (cur) cur.events.push(ev);
      else m.set(day, { day, events: [ev] });
    }
    for (const v of m.values()) {
      v.events.sort((a, b) => (a.time ?? '').localeCompare(b.time ?? ''));
    }
    return m;
  };

  const dayMap = useMemo(
    () => buildDayMap(`${currentMonth.year}-${String(currentMonth.month).padStart(2, '0')}-`),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [scheduleItems, currentMonth.year, currentMonth.month]
  );

  const prevMonthDayMap = useMemo(() => {
    const pm = currentMonth.month === 1
      ? { year: currentMonth.year - 1, month: 12 }
      : { year: currentMonth.year, month: currentMonth.month - 1 };
    return buildDayMap(`${pm.year}-${String(pm.month).padStart(2, '0')}-`);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [scheduleItems, currentMonth.year, currentMonth.month]);

  // 주간뷰용: scheduleDate 기준 인덱스
  const itemsByDate = useMemo(() => {
    const m = new Map<string, PlannerScheduleItem[]>();
    for (const it of scheduleItems) {
      const arr = m.get(it.scheduleDate) ?? [];
      arr.push(it);
      m.set(it.scheduleDate, arr);
    }
    return m;
  }, [scheduleItems]);

  /* ── Weekly view helpers ── */
  const weekDays: Date[] = Array.from({ length: 7 }, (_, i) => {
    const d = new Date(weekStart);
    d.setDate(d.getDate() + i);
    return d;
  });

  function getEventsForDate(date: Date): CalEvent[] {
    const ymd = toYmdStr(date);
    const items = itemsByDate.get(ymd) ?? [];
    return items.map((it) => ({
      id: it.id,
      time: it.allDay ? undefined : (it.startTime ?? undefined),
      title: it.allDay ? `종일 ${it.title}` : it.title,
      color: typeToColor(it.scheduleType),
    }));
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
          <button className="fcs-add-btn" onClick={() => { setModalMode('create'); setEditingScheduleId(null); setShowModal(true); }}>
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
                        <div
                          key={ei}
                          className={`fcs-event fcs-ev-${ev.color}`}
                          onClick={(e) => {
                            if (ev.id != null) {
                              e.stopPropagation();
                              openEditModal(ev.id);
                            }
                          }}
                          style={{ cursor: ev.id != null ? 'pointer' : 'default' }}
                        >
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
                      const ymd = toYmdStr(date);
                      // 종일 일정은 시간 슬롯에 표시 안 함 (별도 처리 가능, P2)
                      const cellItems = (itemsByDate.get(ymd) ?? []).filter((it) => {
                        if (it.allDay || !it.startTime) return false;
                        const h = parseInt(it.startTime.slice(0, 2), 10);
                        return h === slot.hour;
                      });
                      return (
                        <div key={di} className="fcs-weekly-cell">
                          {cellItems.map((it) => {
                            const [sh, sm] = (it.startTime ?? '00:00').split(':').map((x) => parseInt(x, 10));
                            const [eh, em] = (it.endTime ?? it.startTime ?? '00:00').split(':').map((x) => parseInt(x, 10));
                            const startMin = sh * 60 + sm;
                            const endMin = eh * 60 + em;
                            const durationMin = Math.max(15, endMin - startMin);
                            const color = typeToColor(it.scheduleType);
                            return (
                              <div
                                key={it.id}
                                className={`fcs-weekly-event fcs-ev-${color}`}
                                onClick={(e) => { e.stopPropagation(); openEditModal(it.id); }}
                                style={{
                                  position: 'absolute',
                                  top: `calc(${(sm / 60) * 100}% + 2px)`,
                                  left: 4,
                                  right: 4,
                                  height: `calc(${(durationMin / 60) * 100}% - 4px)`,
                                  zIndex: 2,
                                  cursor: 'pointer',
                                }}
                              >
                                <span className="fcs-weekly-event-time">
                                  {it.startTime}~{it.endTime ?? ''}
                                </span>
                                <span className="fcs-weekly-event-title">{it.title}</span>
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

            {/* 선택일 일정 — selectedDate가 있으면 그 날짜, 없으면 오늘 */}
            <div className="fcs-sidebar-section">
              <div className="fcs-sidebar-section-header" onClick={() => setTodayScheduleOpen(!todayScheduleOpen)}>
                <h3 className="fcs-sidebar-title">
                  {(() => {
                    const target = selectedDate
                      ? new Date(selectedDate.year, selectedDate.month - 1, selectedDate.day)
                      : now;
                    const isToday = target.getFullYear() === now.getFullYear()
                      && target.getMonth() === now.getMonth()
                      && target.getDate() === now.getDate();
                    return isToday
                      ? '오늘의 일정'
                      : `${target.getMonth() + 1}월 ${target.getDate()}일 일정`;
                  })()}
                </h3>
                <span className={`fcs-sidebar-arrow${todayScheduleOpen ? ' open' : ''}`}>
                  <ChevronDownIcon size={12} />
                </span>
              </div>
              {todayScheduleOpen && (
                <div className="fcs-today-list">
                  {todayItems.length === 0 && (
                    <div style={{ padding: '12px 16px', fontSize: 13, color: '#989898' }}>
                      이 날짜에 등록된 일정이 없습니다.
                    </div>
                  )}
                  {todayItems.map((it) => {
                    const color = typeToColor(it.scheduleType);
                    const timeLabel = it.allDay ? '종일' : (it.startTime ?? '--');
                    const sub = [it.customerName, it.scheduleType].filter(Boolean).join(' • ');
                    return (
                      <div
                        key={it.id}
                        className={`fcs-today-card fcs-ev-${color}`}
                        onClick={() => openEditModal(it.id)}
                        style={{ cursor: 'pointer' }}
                      >
                        <div className="fcs-today-card-left">
                          <div className="fcs-today-card-time">
                            <span className="fcs-today-card-hour">{timeLabel}</span>
                          </div>
                          <div className="fcs-today-card-info">
                            <span className="fcs-today-card-title">{it.title}</span>
                            <span className="fcs-today-card-sub">{sub}</span>
                          </div>
                        </div>
                      </div>
                    );
                  })}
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
        closeOnBackdrop={false}
        title={modalMode === 'edit' ? '일정 수정' : '일정 추가'}
        className="fcs-add-modal"
        footer={
          <>
            {modalMode === 'edit' && (
              <button
                className="fcs-modal-btn fcs-modal-btn--cancel"
                onClick={() => void handleDeleteSchedule()}
                disabled={submitting}
                style={{ color: '#E55F25' }}
              >
                삭제
              </button>
            )}
            <button className="fcs-modal-btn fcs-modal-btn--cancel" onClick={() => setShowModal(false)} disabled={submitting}>취소</button>
            <button className="fcs-modal-btn fcs-modal-btn--submit" onClick={() => void handleSubmitSchedule()} disabled={submitting}>
              {submitting ? '저장 중...' : (modalMode === 'edit' ? '저장' : '등록')}
            </button>
          </>
        }
      >
        <div className="fcs-modal-body">
          {/* 제목 */}
          <div className="fcs-modal-field">
            <label className="fcs-modal-label fcs-modal-label-required">제목</label>
            <input
              type="text"
              className="fcs-modal-input"
              placeholder="일정 제목을 입력해주세요."
              value={scheduleTitle}
              onChange={(e) => setScheduleTitle(e.target.value)}
              maxLength={200}
            />
          </div>

          {/* 일정 유형 */}
          <div className="fcs-modal-field">
            <label className="fcs-modal-label fcs-modal-label-required">일정 유형</label>
            <div className="fcs-modal-radios">
              {([
                { value: 'personal', label: '개인 일정' },
                { value: 'meeting', label: '고객 미팅' },
                { value: 'education', label: '교육' },
                { value: 'internal', label: '내부 일정' },
                { value: 'other', label: '기타' },
              ] as { value: EventType; label: string }[]).map((opt) => (
                <label key={opt.value} className="fcs-modal-radio">
                  <input
                    type="radio"
                    name="eventType"
                    value={opt.value}
                    checked={eventType === opt.value}
                    onChange={() => setEventType(opt.value)}
                  />
                  <span className={`fcs-modal-radio-custom${eventType === opt.value ? ' checked' : ''}`} />
                  <span>{opt.label}</span>
                </label>
              ))}
            </div>
          </div>

          {/* 고객 — 고객 미팅 유형일 때만 노출 */}
          {eventType === 'meeting' && (
            <div className="fcs-modal-field">
              <label className="fcs-modal-label fcs-modal-label-required">고객</label>
              <div className="fcs-modal-customer-wrap">
                <input
                  type="text"
                  className="fcs-modal-input"
                  placeholder="고객을 검색하세요."
                  value={customerKeyword}
                  onChange={(e) => {
                    setCustomerKeyword(e.target.value);
                    setSelectedCustomerId(null);
                    setCustomerDropdownOpen(true);
                  }}
                  onFocus={() => setCustomerDropdownOpen(true)}
                  onBlur={() => setTimeout(() => setCustomerDropdownOpen(false), 150)}
                />
                {selectedCustomerId != null && (
                  <button
                    type="button"
                    className="fcs-modal-customer-detail-btn"
                    onClick={() => {
                      const id = selectedCustomerId;
                      setShowModal(false);
                      navigate(`/planner/customers/${id}`);
                    }}
                  >
                    고객정보 보기
                  </button>
                )}
                {customerDropdownOpen && customerResults.length > 0 && (
                  <ul className="fcs-modal-customer-list">
                    {customerResults.map((c) => (
                      <li
                        key={c.id}
                        className={`fcs-modal-customer-item${selectedCustomerId === c.id ? ' is-active' : ''}`}
                        onMouseDown={(e) => {
                          // onBlur보다 먼저 동작하도록 mouseDown 사용
                          e.preventDefault();
                          setSelectedCustomerId(c.id);
                          setCustomerKeyword(c.phone ? `${c.name}(${c.phone})` : c.name);
                          setCustomerDropdownOpen(false);
                        }}
                      >
                        <span className="fcs-modal-customer-name">{c.name}</span>
                        <span className="fcs-modal-customer-sub">{c.birthDate ?? ''}</span>
                        <span className="fcs-modal-customer-sub">{c.phone}</span>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </div>
          )}

          {/* 일정 시간 */}
          <div className="fcs-modal-field">
            <label className="fcs-modal-label fcs-modal-label-required">일정 시간</label>
            <div className="fcs-modal-time-row">
              <input
                type="date"
                className="fcs-modal-input fcs-modal-input--date"
                value={scheduleDate}
                min="1900-01-01"
                max="2100-12-31"
                onChange={(e) => {
                  const v = e.target.value;
                  // YYYY-MM-DD 정확히 (year 4자) 또는 빈 값만 허용 — 20240-05-07 같은 5자리 차단
                  if (v === '' || /^\d{4}-\d{2}-\d{2}$/.test(v)) {
                    setScheduleDate(v);
                  }
                }}
              />
              <div className="fcs-modal-time-range">
                <SegmentedTimeInput
                  value={allDay ? '00:00' : startTime}
                  onChange={setStartTime}
                  fallback="09:00"
                  disabled={allDay}
                />
                <span className="fcs-modal-tilde">~</span>
                <SegmentedTimeInput
                  value={allDay ? '24:00' : endTime}
                  onChange={setEndTime}
                  fallback="10:00"
                  disabled={allDay}
                />
              </div>
              <label className="fcs-modal-allday">
                <input
                  type="checkbox"
                  checked={allDay}
                  onChange={(e) => setAllDay(e.target.checked)}
                />
                <span>종일</span>
              </label>
            </div>
          </div>

          {/* 메모 */}
          <div className="fcs-modal-field fcs-modal-field--memo">
            <label className="fcs-modal-label">메모</label>
            <textarea
              className="fcs-modal-textarea"
              placeholder="메모를 입력하세요."
              rows={4}
              value={scheduleMemo}
              onChange={(e) => setScheduleMemo(e.target.value)}
            />
          </div>
        </div>
      </FcModal>
    </div>
  );
}

/** 24시간 segmented 시간 입력 — 시(HH) / 분(MM) 두 segment.
 * 클릭 시 전체 select (input[type=date] 유사 경험), HH 2자리 입력 시 MM로 자동 focus.
 * 잘못된 입력은 onBlur에서 cap (HH<=23, MM<=59) 또는 fallback. */
function SegmentedTimeInput({
  value,
  onChange,
  fallback,
  disabled,
}: {
  value: string;
  onChange: (v: string) => void;
  fallback: string;
  disabled?: boolean;
}) {
  const [hh, mm] = (value || fallback).split(':');
  const mmRef = useRef<HTMLInputElement>(null);

  const setSegment = (h: string, m: string) => onChange(`${h}:${m}`);

  const handleHhChange = (raw: string) => {
    const v = raw.replace(/\D/g, '').slice(0, 2);
    setSegment(v, mm);
    if (v.length === 2) mmRef.current?.focus();
  };
  const handleMmChange = (raw: string) => {
    setSegment(hh, raw.replace(/\D/g, '').slice(0, 2));
  };
  const normalize = () => {
    // 두 자리 모두 채워졌을 때만 cap (한 자리만 입력하고 blur해도 자동 패딩 X)
    // 예: "1" 한 자리만 입력 후 blur → "01"로 강제 변환 안 함 (사용자가 "10" 의도일 수 있음)
    if (hh.length !== 2 || mm.length !== 2) return;
    const h = Math.min(23, Math.max(0, parseInt(hh, 10)));
    const m = Math.min(59, Math.max(0, parseInt(mm, 10)));
    if (Number.isNaN(h) || Number.isNaN(m)) {
      onChange(fallback);
      return;
    }
    onChange(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`);
  };

  return (
    <span className={`fcs-modal-time-input${disabled ? ' is-disabled' : ''}`}>
      <input
        type="text"
        inputMode="numeric"
        maxLength={2}
        value={hh}
        readOnly={disabled}
        disabled={disabled}
        onFocus={(e) => e.currentTarget.select()}
        onChange={(e) => handleHhChange(e.target.value)}
        onBlur={normalize}
        aria-label="시"
      />
      <span className="fcs-modal-time-input-colon">:</span>
      <input
        ref={mmRef}
        type="text"
        inputMode="numeric"
        maxLength={2}
        value={mm}
        readOnly={disabled}
        disabled={disabled}
        onFocus={(e) => e.currentTarget.select()}
        onChange={(e) => handleMmChange(e.target.value)}
        onBlur={normalize}
        aria-label="분"
      />
    </span>
  );
}

