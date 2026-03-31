import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
  CheckboxFilter,
} from '../../../components/shared/FilterField';

const columns = [
  {
    key: 'relatedEmployee',
    label: '관련사원',
    children: [
      { key: 'divisionName', label: '사업단명', width: 100 },
      { key: 'headquartersName', label: '본부명', width: 100 },
      { key: 'branchName', label: '지점명', width: 100 },
      { key: 'employeeCode', label: '사원코드', width: 90 },
      { key: 'employeeName', label: '사원명', width: 80 },
      { key: 'joinDate', label: '입사일자', width: 100 },
      { key: 'resignDate', label: '퇴사일자', width: 100 },
    ],
  },
  {
    key: 'highRetentionRate',
    label: '해당월도 산출 고액계약유지율',
    children: [
      { key: 'r2RecruitCount', label: '2회 모집고', width: 80 },
      { key: 'r2RetainCount', label: '2회 유지고', width: 80 },
      { key: 'r2Rate', label: '2회 유지율', width: 80 },
      { key: 'r4RecruitCount', label: '4회 모집고', width: 80 },
      { key: 'r4RetainCount', label: '4회 유지고', width: 80 },
      { key: 'r4Rate', label: '4회 유지율', width: 80 },
      { key: 'r7RecruitCount', label: '7회 모집고', width: 80 },
      { key: 'r7RetainCount', label: '7회 유지고', width: 80 },
      { key: 'r7Rate', label: '7회 유지율', width: 80 },
      { key: 'r13RecruitCount', label: '13회 모집고', width: 80 },
      { key: 'r13RetainCount', label: '13회 유지고', width: 80 },
      { key: 'r13Rate', label: '13회 유지율', width: 80 },
      { key: 'r14RecruitCount', label: '14회 모집고', width: 80 },
      { key: 'r14RetainCount', label: '14회 유지고', width: 80 },
    ],
  },
];

const footerData: Record<string, any> = {
  divisionName: '합계',
  headquartersName: '',
  branchName: '',
  employeeCode: '',
  employeeName: '',
  joinDate: '',
  resignDate: '',
  r2RecruitCount: '0',
  r2RetainCount: '0',
  r2Rate: '0.00%',
  r4RecruitCount: '0',
  r4RetainCount: '0',
  r4Rate: '0.00%',
  r7RecruitCount: '0',
  r7RetainCount: '0',
  r7Rate: '0.00%',
  r13RecruitCount: '0',
  r13RetainCount: '0',
  r13Rate: '0.00%',
  r14RecruitCount: '0',
  r14RetainCount: '0',
};

export default function RetentionHigh() {
  const [targetMonth, setTargetMonth] = useState('');
  const [employee, setEmployee] = useState('');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [searchCriteria, setSearchCriteria] = useState('division');
  const [includeOrgName, setIncludeOrgName] = useState(false);

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter
            label="해당월"
            startDate={targetMonth}
            endDate={targetMonth}
            onStartDateChange={setTargetMonth}
            onEndDateChange={setTargetMonth}
          />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employee}
            onChange={setEmployee}
            placeholder="사원"
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="보험사"
            name="insuranceType"
            value={insuranceType}
            onChange={setInsuranceType}
            options={[
              { label: '전체', value: 'all' },
              { label: '생보', value: 'life' },
              { label: '손보', value: 'nonlife' },
            ]}
          />
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={[{ label: '-전체-', value: '' }]}
          />
          <RadioFilter
            label="조회기준"
            name="searchCriteria"
            value={searchCriteria}
            onChange={setSearchCriteria}
            options={[
              { label: '사업단별', value: 'division' },
              { label: '본부별', value: 'headquarters' },
              { label: '지점별', value: 'branch' },
              { label: 'FP별', value: 'fp' },
            ]}
          />
          <CheckboxFilter
            label=""
            text="조직명포함(엑셀다운용)"
            checked={includeOrgName}
            onChange={setIncludeOrgName}
          />
        </FilterRow>
      </FilterArea>

      {/* Section header */}
      <div className="section-title" style={{ marginTop: 16 }}>
        <span>조회건수</span>
        <span className="record-count">[총 0 건]</span>
      </div>

      <div style={{ margin: '4px 0 8px', fontSize: 12, color: '#666' }}>
        ※ 해당월도 산출 고액계약유지율 데이터 기준으로 산출됩니다.
      </div>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
        title="유지율(고액)"
      />
    </div>
  );
}
