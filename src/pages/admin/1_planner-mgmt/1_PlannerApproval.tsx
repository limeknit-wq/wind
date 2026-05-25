import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { REQUEST_TYPE_OPTIONS, APPROVAL_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'name', label: '이름', width: 80 },
  { key: 'requestType', label: '요청유형', width: 90 },
  { key: 'requestDate', label: '요청일', width: 100 },
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'approver', label: '승인자', width: 80 },
  { key: 'approvalDate', label: '승인일', width: 100 },
];

const dummyData = [
  { plannerCode: 'P010', name: '김신규', requestType: '신규등록', requestDate: '2026-04-10', businessUnit: '1사업단', branch: '강남지점', status: '대기', approver: '', approvalDate: '' },
  { plannerCode: 'P011', name: '박변경', requestType: '정보변경', requestDate: '2026-04-08', businessUnit: '2사업단', branch: '서초지점', status: '승인', approver: '관리자A', approvalDate: '2026-04-09' },
  { plannerCode: 'P012', name: '이재등', requestType: '재등록', requestDate: '2026-04-07', businessUnit: '3사업단', branch: '마포지점', status: '반려', approver: '관리자B', approvalDate: '2026-04-08' },
  { plannerCode: 'P013', name: '최신규', requestType: '신규등록', requestDate: '2026-04-11', businessUnit: '1사업단', branch: '송파지점', status: '대기', approver: '', approvalDate: '' },
  { plannerCode: 'P014', name: '정변경', requestType: '정보변경', requestDate: '2026-04-06', businessUnit: '2사업단', branch: '영등포지점', status: '승인', approver: '관리자A', approvalDate: '2026-04-07' },
];

export default function PlannerApproval() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [requestType, setRequestType] = useState('');
  const [status, setStatus] = useState('');
  const [searchName, setSearchName] = useState('');

  const pendingCount = dummyData.filter((d) => d.status === '대기').length;
  const approvedCount = dummyData.filter((d) => d.status === '승인').length;
  const rejectedCount = dummyData.filter((d) => d.status === '반려').length;

  const handleSearch = () => { /* noop */ };
  const handleApprove = () => { alert('승인 처리되었습니다.'); };
  const handleReject = () => { alert('반려 처리되었습니다.'); };

  return (
    <div className="page-content">
      <div className="stat-bar">
        <div className="stat-label">대기</div>
        <div className="stat-value">{pendingCount}</div>
        <div className="stat-label">승인</div>
        <div className="stat-value">{approvedCount}</div>
        <div className="stat-label">반려</div>
        <div className="stat-value">{rejectedCount}</div>
      </div>
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="요청유형" options={REQUEST_TYPE_OPTIONS} value={requestType} onChange={setRequestType} />
          <SelectFilter label="상태" options={APPROVAL_STATUS_OPTIONS} value={status} onChange={setStatus} />
          <SearchInput placeholder="설계사명" value={searchName} onChange={setSearchName} />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="설계사 승인 관리"
        totalCount={totalCount}
      />
      <div className="page-actions">
        <button className="btn btn-primary" onClick={handleApprove}>승인</button>
        <button className="btn btn-danger" onClick={handleReject}>반려</button>
      </div>
    </div>
  );
}
