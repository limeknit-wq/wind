import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../components/shared/FilterField';
import DataTable from '../../../components/shared/DataTable';

const columns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'docNo', label: '문서번호', width: 100 },
  {
    key: 'issuedTarget',
    label: '발급대상자',
    children: [
      { key: 'targetOrg', label: '소속', width: 80 },
      { key: 'targetEmpCode', label: '사원코드', width: 80 },
      { key: 'targetEmpName', label: '사원명', width: 70 },
      { key: 'targetSsn', label: '주민번호', width: 110 },
      { key: 'targetRank', label: '직급', width: 60 },
      { key: 'targetJoinDate', label: '입사일자', width: 90 },
      { key: 'targetLeaveDate', label: '퇴사일자', width: 90 },
      { key: 'targetEmpType', label: '사원구분', width: 70 },
    ],
  },
  { key: 'certType', label: '증명서종류', width: 90 },
  { key: 'issuePurpose', label: '발급용도', width: 90 },
  { key: 'submitTo', label: '제출처', width: 80 },
  { key: 'remark', label: '비고', width: 100 },
  { key: 'approvalYn', label: '승인여부', width: 70 },
  {
    key: 'approver',
    label: '승인자',
    children: [
      { key: 'approverCode', label: '사원코드', width: 80 },
      { key: 'approverName', label: '사원명', width: 70 },
      { key: 'approvalDate', label: '승인일자', width: 90 },
      { key: 'approverCode2', label: '사원코드', width: 80 },
      { key: 'approverName2', label: '사원명', width: 70 },
    ],
  },
  { key: 'issueYn', label: '발행여부', width: 70 },
  { key: 'issueDate', label: '발행일자', width: 90 },
  { key: 'reprint', label: '재출력증분', width: 80 },
];

export default function Certificate() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [certType, setCertType] = useState('');
  const [requestStatus, setRequestStatus] = useState('');
  const [issueStatus, setIssueStatus] = useState('');

  const handleSearch = () => {
    // Mock search
  };

  const handleSave = () => {
    // Mock save
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        extraButtons={
          <button type="button" className="btn" onClick={handleSave}>
            저장
          </button>
        }
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">발급원</span>
          <span style={{ fontSize: 13, color: 'var(--text-primary)' }}>COCEO, 공동대표</span>
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="신청일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="증명서종류"
            value={certType}
            onChange={setCertType}
            options={[
              { label: '-건-', value: '' },
              { label: '재직증명서', value: 'employment' },
              { label: '경력증명서', value: 'career' },
              { label: '소득증명서', value: 'income' },
              { label: '퇴직증명서', value: 'retirement' },
            ]}
          />
          <SelectFilter
            label="신청상태"
            value={requestStatus}
            onChange={setRequestStatus}
            options={[
              { label: '-전체-', value: '' },
              { label: '신청', value: 'requested' },
              { label: '승인', value: 'approved' },
              { label: '반려', value: 'rejected' },
            ]}
          />
          <SelectFilter
            label="발행여부"
            value={issueStatus}
            onChange={setIssueStatus}
            options={[
              { label: '-전체-', value: '' },
              { label: '발행', value: 'issued' },
              { label: '미발행', value: 'notIssued' },
            ]}
          />
        </FilterRow>
      </FilterArea>

      <div
        style={{
          padding: '8px 12px',
          background: 'var(--bg-secondary)',
          border: '1px solid var(--border-primary)',
          borderRadius: 4,
          fontSize: 13,
          color: 'var(--color-warning)',
          marginBottom: 12,
        }}
      >
        증명서 신청 및 발행 내역을 관리합니다. 행추가 후 정보를 입력하고 저장하세요.
      </div>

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
