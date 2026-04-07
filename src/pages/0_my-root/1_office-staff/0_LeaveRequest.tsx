import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';

const columns = [
  { key: 'requestDate', label: '신청일자', width: 100 },
  { key: 'leaveType', label: '휴가구분', width: 100 },
  { key: 'leavePeriod', label: '휴가기간', width: 180 },
  { key: 'leaveDays', label: '휴가기간수', width: 80 },
  { key: 'approvalStatus', label: '승인상태', width: 80 },
  { key: 'approvalDate', label: '승인일자', width: 100 },
  { key: 'approver', label: '승인자', width: 80 },
  { key: 'remark', label: '비고', width: 200 },
];

export default function LeaveRequest() {
  const [leaveYear, setLeaveYear] = useState('2026');

  const handleSearch = () => {
    // Mock search
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <span className="filter-label">휴가년월</span>
          <input
            type="number"
            className="filter-input"
            value={leaveYear}
            onChange={(e) => setLeaveYear(e.target.value)}
            min={2000}
            max={2100}
            style={{ width: 80 }}
          />
        </FilterRow>
      </FilterArea>

      {/* Warning text */}
      <div
        style={{
          padding: '8px 12px',
          fontSize: 13,
          color: 'var(--color-danger)',
          fontWeight: 500,
          marginBottom: 8,
        }}
      >
        현재년 기준으로 과거데이터는 삭제불가능.
      </div>

      {/* Leave stats */}
      <div
        style={{
          display: 'flex',
          gap: 24,
          padding: '10px 16px',
          background: 'var(--bg-secondary)',
          border: '1px solid var(--border-primary)',
          borderRadius: 4,
          marginBottom: 12,
          fontSize: 13,
        }}
      >
        <div>
          <span style={{ color: 'var(--text-secondary)', marginRight: 8 }}>연차일수</span>
          <span style={{ fontWeight: 600, color: 'var(--text-primary)' }}>&nbsp;&nbsp;</span>
        </div>
        <div>
          <span style={{ color: 'var(--text-secondary)', marginRight: 8 }}>사용가능 연차</span>
          <span style={{ fontWeight: 600, color: 'var(--text-primary)' }}>&nbsp;&nbsp;</span>
        </div>
        <div>
          <span style={{ color: 'var(--text-secondary)', marginRight: 8 }}>정기일수</span>
          <span style={{ fontWeight: 600, color: 'var(--text-primary)' }}>&nbsp;&nbsp;</span>
        </div>
        <div>
          <span style={{ color: 'var(--text-secondary)', marginRight: 8 }}>사용가능 정기일수</span>
          <span style={{ fontWeight: 600, color: 'var(--text-primary)' }}>&nbsp;&nbsp;</span>
        </div>
      </div>

      {/* Row actions */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
        <div className="section-title" style={{ marginBottom: 0 }}>
          <span className="record-count">[총 0 건]</span>
        </div>
        <div style={{ display: 'flex', gap: 4 }}>
          <button type="button" className="btn btn-sm">행추가</button>
          <button type="button" className="btn btn-sm">행삭제</button>
        </div>
      </div>

      <DataTable
        columns={columns}
        data={[]}
        totalCount={0}
      />
    </div>
  );
}
