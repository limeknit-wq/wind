import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'checkbox', label: '' },
  { key: 'progressStatus', label: '진행상태' },
  { key: 'reasonUpload', label: '사유서 업로드' },
  { key: 'rmsGrade', label: 'RMS등급' },
  { key: 'prevMonthHighAmountLapse', label: '직전월고액미유지건여부' },
  { key: 'prevMonthHighAmountLapseYn', label: '직전월고액미유지여부' },
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'joinDate', label: '입사일' },
  { key: 'leaveDate', label: '퇴사일' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'lifeNonLifeType', label: '생손보구분' },
  { key: 'midCategory', label: '중분류' },
  { key: 'premium', label: '보험료' },
  { key: 'installment', label: '회차' },
];

export default function HighAmountLapse() {
  const [activeTab, setActiveTab] = useState<'고액계약' | '사유서 업로드 다운로드'>('고액계약');

  const handleSearch = () => {};
  const handleExtract = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="기준년월" />
          <button type="button" className="btn btn-sm btn-outline-primary" onClick={handleExtract}>
            고액미유지건 추출
          </button>
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="소멸조회" />
          <SelectFilter label="진행상태" options={[]} />
          <SearchInput placeholder="관련임직원" />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="관심계약 등록여부" options={[]} />
          <SelectFilter label="인사유의자 등록여부" options={[]} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" options={[]} />
          <SelectFilter label="사유서" options={[]} />
          <SelectFilter label="사업단 자기계약" options={[]} />
          <SelectFilter label="패널터" options={[]} />
        </FilterRow>
      </FilterArea>

      <div className="tab-buttons" style={{ display: 'flex', gap: '4px', marginBottom: '8px' }}>
        <button
          type="button"
          className={`btn btn-sm ${activeTab === '고액계약' ? 'btn-primary' : 'btn-outline-secondary'}`}
          onClick={() => setActiveTab('고액계약')}
        >
          고액계약
        </button>
        <button
          type="button"
          className={`btn btn-sm ${activeTab === '사유서 업로드 다운로드' ? 'btn-primary' : 'btn-outline-secondary'}`}
          onClick={() => setActiveTab('사유서 업로드 다운로드')}
        >
          사유서 업로드 다운로드
        </button>
      </div>

      {activeTab === '고액계약' && (
        <DataTable columns={columns} data={[]} title="고액계약미유지" totalCount={0} />
      )}
      {activeTab === '사유서 업로드 다운로드' && (
        <div className="card p-4">
          <h6>사유서 업로드 다운로드</h6>
          <div style={{ display: 'flex', gap: '8px', marginTop: '12px' }}>
            <button type="button" className="btn btn-sm btn-outline-primary">사유서 업로드</button>
            <button type="button" className="btn btn-sm btn-outline-primary">사유서 다운로드</button>
          </div>
        </div>
      )}
    </div>
  );
}
