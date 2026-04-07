import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import { OrgFilter } from '../../../components/shared/FilterField';

export default function Attendance() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [attendMonth, setAttendMonth] = useState('2026-03');

  const today = new Date();
  const year = today.getFullYear();
  const month = today.getMonth(); // 0-indexed
  const daysInMonth = new Date(year, month + 1, 0).getDate();
  const days = Array.from({ length: daysInMonth }, (_, i) => i + 1);

  // Day headers for calendar
  const DAY_HEADERS = ['일', '월', '화', '수', '목', '금', '토'];
  const firstDayOfWeek = new Date(year, month, 1).getDay();

  // Build calendar cells
  const prevMonthDays = new Date(year, month, 0).getDate();
  const calendarCells: { day: number; currentMonth: boolean }[] = [];

  for (let i = firstDayOfWeek - 1; i >= 0; i--) {
    calendarCells.push({ day: prevMonthDays - i, currentMonth: false });
  }
  for (let d = 1; d <= daysInMonth; d++) {
    calendarCells.push({ day: d, currentMonth: true });
  }
  const remaining = 7 - (calendarCells.length % 7);
  if (remaining < 7) {
    for (let d = 1; d <= remaining; d++) {
      calendarCells.push({ day: d, currentMonth: false });
    }
  }

  const handleSearch = () => {
    // Mock search
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">출석년월</span>
          <input
            type="month"
            className="filter-date"
            value={attendMonth}
            onChange={(e) => setAttendMonth(e.target.value)}
          />
        </FilterRow>
      </FilterArea>

      <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
        {/* Left: Organization tree */}
        <div style={{ width: 240, flexShrink: 0 }}>
          <div className="section-title">
            <span>조직</span>
            <span className="record-count">[총 0 건]</span>
          </div>
          <div
            style={{
              border: '1px solid var(--border-primary)',
              borderRadius: 4,
              minHeight: 400,
              padding: 8,
              fontSize: 13,
              color: 'var(--text-muted)',
            }}
          >
            조직 트리가 여기에 표시됩니다.
          </div>
        </div>

        {/* Right: Attendance area */}
        <div style={{ flex: 1, minWidth: 0 }}>
          {/* Overall attendance rate */}
          <div className="section-title">
            <span>전체 직원 출석률</span>
          </div>

          {/* Day bar 1-31 */}
          <div
            style={{
              display: 'flex',
              border: '1px solid var(--border-primary)',
              borderRadius: 4,
              overflow: 'hidden',
              marginBottom: 12,
            }}
          >
            {days.map((d) => {
              const dateObj = new Date(year, month, d);
              const dow = dateObj.getDay();
              const isSun = dow === 0;
              const isSat = dow === 6;
              return (
                <div
                  key={d}
                  style={{
                    flex: 1,
                    textAlign: 'center',
                    padding: '6px 0',
                    fontSize: 11,
                    borderRight: d < daysInMonth ? '1px solid var(--border-secondary)' : 'none',
                    background: isSun || isSat ? 'var(--bg-secondary)' : '#fff',
                    color: isSun ? 'var(--color-danger)' : isSat ? 'var(--text-secondary)' : 'var(--text-primary)',
                    fontWeight: 500,
                  }}
                >
                  {d}
                </div>
              );
            })}
          </div>

          {/* Attendance bar (empty since no data) */}
          <div
            style={{
              display: 'flex',
              border: '1px solid var(--border-primary)',
              borderRadius: 4,
              overflow: 'hidden',
              marginBottom: 16,
              minHeight: 28,
            }}
          >
            {days.map((d) => (
              <div
                key={d}
                style={{
                  flex: 1,
                  textAlign: 'center',
                  padding: '4px 0',
                  fontSize: 11,
                  borderRight: d < daysInMonth ? '1px solid var(--border-secondary)' : 'none',
                  color: 'var(--text-muted)',
                }}
              >
                0
              </div>
            ))}
          </div>

          {/* Calendar grid */}
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(7, 1fr)',
              border: '1px solid var(--border-primary)',
              borderRadius: 4,
            }}
          >
            {/* Day headers */}
            {DAY_HEADERS.map((day, i) => (
              <div
                key={day}
                style={{
                  textAlign: 'center',
                  padding: '8px 4px',
                  fontWeight: 600,
                  fontSize: 12,
                  background: 'var(--bg-secondary)',
                  borderBottom: '1px solid var(--border-primary)',
                  color: i === 0 ? 'var(--color-danger)' : i === 6 ? 'var(--text-secondary)' : 'var(--text-primary)',
                }}
              >
                {day}
              </div>
            ))}

            {/* Calendar cells */}
            {calendarCells.map((cell, idx) => {
              const dateObj = new Date(year, cell.currentMonth ? month : (cell.day > 15 ? month - 1 : month + 1), cell.day);
              const dow = dateObj.getDay();
              return (
                <div
                  key={idx}
                  style={{
                    minHeight: 60,
                    padding: 4,
                    borderBottom: '1px solid var(--border-secondary)',
                    borderRight: (idx % 7 !== 6) ? '1px solid var(--border-secondary)' : 'none',
                    opacity: cell.currentMonth ? 1 : 0.35,
                    background: 'var(--bg-primary)',
                  }}
                >
                  <div
                    style={{
                      fontSize: 12,
                      fontWeight: 500,
                      color: dow === 0 ? 'var(--color-danger)' : dow === 6 ? 'var(--text-secondary)' : 'var(--text-primary)',
                      marginBottom: 2,
                    }}
                  >
                    {cell.day}
                  </div>
                  {cell.currentMonth && (
                    <div style={{ fontSize: 11, color: 'var(--text-muted)' }}>0명</div>
                  )}
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
}
