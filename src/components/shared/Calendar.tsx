import React, { useState } from 'react';

interface CalendarProps {
  initialYear?: number;
  initialMonth?: number;
  onDateClick?: (date: Date) => void;
  renderCell?: (date: Date) => React.ReactNode;
}

const DAY_HEADERS = ['일', '월', '화', '수', '목', '금', '토'];

function isSameDay(a: Date, b: Date): boolean {
  return (
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate()
  );
}

export default function Calendar({
  initialYear,
  initialMonth,
  onDateClick,
  renderCell,
}: CalendarProps) {
  const today = new Date();
  const [year, setYear] = useState(initialYear ?? today.getFullYear());
  const [month, setMonth] = useState(initialMonth ?? today.getMonth() + 1);

  const handlePrev = () => {
    if (month === 1) {
      setYear((y) => y - 1);
      setMonth(12);
    } else {
      setMonth((m) => m - 1);
    }
  };

  const handleNext = () => {
    if (month === 12) {
      setYear((y) => y + 1);
      setMonth(1);
    } else {
      setMonth((m) => m + 1);
    }
  };

  // Build calendar grid
  const firstDay = new Date(year, month - 1, 1);
  const startDayOfWeek = firstDay.getDay(); // 0=Sun
  const daysInMonth = new Date(year, month, 0).getDate();

  // Previous month fill
  const prevMonthDays = new Date(year, month - 1, 0).getDate();
  const cells: { date: Date; currentMonth: boolean }[] = [];

  for (let i = startDayOfWeek - 1; i >= 0; i--) {
    const d = prevMonthDays - i;
    cells.push({ date: new Date(year, month - 2, d), currentMonth: false });
  }

  for (let d = 1; d <= daysInMonth; d++) {
    cells.push({ date: new Date(year, month - 1, d), currentMonth: true });
  }

  // Next month fill to complete the grid (rows of 7)
  const remaining = 7 - (cells.length % 7);
  if (remaining < 7) {
    for (let d = 1; d <= remaining; d++) {
      cells.push({ date: new Date(year, month, d), currentMonth: false });
    }
  }

  return (
    <div className="calendar-container">
      <div className="calendar-header">
        <button type="button" className="calendar-nav-btn" onClick={handlePrev}>
          ◀
        </button>
        <span className="calendar-title">
          {year}년 {month}월
        </span>
        <button type="button" className="calendar-nav-btn" onClick={handleNext}>
          ▶
        </button>
      </div>
      <div className="calendar-grid">
        {/* Day headers */}
        {DAY_HEADERS.map((day, i) => (
          <div
            key={day}
            className={`calendar-day-header${i === 0 ? ' sun' : ''}${i === 6 ? ' sat' : ''}`}
          >
            {day}
          </div>
        ))}

        {/* Day cells */}
        {cells.map((cell, i) => {
          const dayOfWeek = cell.date.getDay();
          const isToday = isSameDay(cell.date, today);
          const dayNum = cell.date.getDate();

          let dayClass = 'day-num';
          if (dayOfWeek === 0) dayClass += ' sun';
          if (dayOfWeek === 6) dayClass += ' sat';

          return (
            <div
              key={i}
              className={`calendar-cell${isToday ? ' today' : ''}`}
              style={!cell.currentMonth ? { opacity: 0.35 } : undefined}
              onClick={() => onDateClick?.(cell.date)}
            >
              <div className={dayClass}>{dayNum}</div>
              {cell.currentMonth && renderCell?.(cell.date)}
            </div>
          );
        })}
      </div>
    </div>
  );
}
