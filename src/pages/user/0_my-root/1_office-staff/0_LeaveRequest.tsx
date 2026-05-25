import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { TextFilter } from '../../../../components/shared/FilterField';
import BasicTable from '../../../../components/shared/BasicTable';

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
          <TextFilter label="휴가년월" value={leaveYear} onChange={setLeaveYear} type="number" width={80} min={2000} max={2100} />
        </FilterRow>
      </FilterArea>

      <div className="info-box danger">
        현재년 기준으로 과거데이터는 삭제불가능.
      </div>

      <div className="stat-bar">
        <div>
          <span className="stat-label">연차일수</span>
          <span className="stat-value">&nbsp;&nbsp;</span>
        </div>
        <div>
          <span className="stat-label">사용가능 연차</span>
          <span className="stat-value">&nbsp;&nbsp;</span>
        </div>
        <div>
          <span className="stat-label">정기일수</span>
          <span className="stat-value">&nbsp;&nbsp;</span>
        </div>
        <div>
          <span className="stat-label">사용가능 정기일수</span>
          <span className="stat-value">&nbsp;&nbsp;</span>
        </div>
      </div>

      <div className="page-top-bar">
        <div className="section-title" style={{ marginBottom: 0 }}>
          <span className="record-count">[총 0 건]</span>
        </div>
        <div className="page-actions" style={{ marginBottom: 0 }}>
          <button type="button" className="btn btn-sm">행추가</button>
          <button type="button" className="btn btn-sm">행삭제</button>
        </div>
      </div>

      <BasicTable
        columns={columns}
        data={[]}
        totalCount={0}
      />
    </div>
  );
}
