import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter,
  MonthFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
  CheckboxFilter,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { getStoreCode } from '../../../../components/shared/FilterField';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  {
    key: 'relatedEmployee',
    label: '관련사원',
    children: [
      { key: 'businessUnitName', label: '사업단명', width: 100 },
      { key: 'headquartersName', label: '본부명', width: 100 },
      { key: 'subBranchName', label: '지점명', width: 100 },
      { key: 'employeeCode', label: '사원코드', width: 90 },
      { key: 'employeeName', label: '사원명', width: 80 },
      { key: 'hireDate', label: '입사일자', width: 100 },
      { key: 'resignDate', label: '퇴사일자', width: 100 },
    ],
  },
  {
    key: 'highRetentionRate',
    label: '해당월도 산출 고액계약유지율',
    children: [
      { key: 'recruit2', label: '2회 모집고', width: 70 },
      { key: 'maintain2', label: '2회 유지고', width: 70 },
      { key: 'rate2', label: '2회 유지율', width: 70 },
      { key: 'recruit4', label: '4회 모집고', width: 70 },
      { key: 'maintain4', label: '4회 유지고', width: 70 },
      { key: 'rate4', label: '4회 유지율', width: 70 },
      { key: 'recruit7', label: '7회 모집고', width: 70 },
      { key: 'maintain7', label: '7회 유지고', width: 70 },
      { key: 'rate7', label: '7회 유지율', width: 70 },
      { key: 'recruit13', label: '13회 모집고', width: 70 },
      { key: 'maintain13', label: '13회 유지고', width: 70 },
      { key: 'rate13', label: '13회 유지율', width: 70 },
      { key: 'recruit14', label: '14회 모집고', width: 70 },
      { key: 'maintain14', label: '14회 유지고', width: 70 },
      { key: 'rate14', label: '14회 유지율', width: 70 },
      { key: 'recruit18', label: '18회 모집고', width: 70 },
      { key: 'maintain18', label: '18회 유지고', width: 70 },
      { key: 'rate18', label: '18회 유지율', width: 70 },
      { key: 'recruit19', label: '19회 모집고', width: 70 },
      { key: 'maintain19', label: '19회 유지고', width: 70 },
      { key: 'rate19', label: '19회 유지율', width: 70 },
      { key: 'recruit24', label: '24회 모집고', width: 70 },
      { key: 'maintain24', label: '24회 유지고', width: 70 },
      { key: 'rate24', label: '24회 유지율', width: 70 },
      { key: 'recruit25', label: '25회 모집고', width: 70 },
      { key: 'maintain25', label: '25회 유지고', width: 70 },
      { key: 'rate25', label: '25회 유지율', width: 70 },
    ],
  },
  {
    key: 'dropRate',
    label: '낙폭-고액계약유지율차',
    children: [
      { key: 'drop13_14', label: '13-14', width: 60 },
      { key: 'drop18_19', label: '18-19', width: 60 },
      { key: 'drop24_25', label: '24-25', width: 60 },
    ],
  },
  {
    key: 'cumulativeRate',
    label: '고액계약통산유지율',
    children: [
      { key: 'cumRecruit2_6', label: '2~6회 모집고', width: 80 },
      { key: 'cumMaintain2_6', label: '2~6회 유지고', width: 80 },
      { key: 'cumRate2_6', label: '2~6회 유지율', width: 80 },
      { key: 'cumRecruit2_13', label: '2~13회 모집고', width: 80 },
      { key: 'cumMaintain2_13', label: '2~13회 유지고', width: 80 },
      { key: 'cumRate2_13', label: '2~13회 유지율', width: 80 },
      { key: 'cumRecruit2_19', label: '2~19회 모집고', width: 80 },
      { key: 'cumMaintain2_19', label: '2~19회 유지고', width: 80 },
      { key: 'cumRate2_19', label: '2~19회 유지율', width: 80 },
      { key: 'cumRecruit2_25', label: '2~25회 모집고', width: 80 },
      { key: 'cumMaintain2_25', label: '2~25회 유지고', width: 80 },
      { key: 'cumRate2_25', label: '2~25회 유지율', width: 80 },
    ],
  },
];

const footerData: Record<string, any> = { businessUnitName: '합계' };

export default function RetentionHigh() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [targetMonth, setTargetMonth] = useState('2022-01');
  const [employee, setEmployee] = useState('');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [searchCriteria, setSearchCriteria] = useState('division');
  const [includeOrgName, setIncludeOrgName] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    const month = targetMonth ? targetMonth.replace(/-/g, '').substring(0, 6) : undefined;
    contractApi.getRetentionRateHigh({
      storeCode: getStoreCode(orgValues),
      calculationMonth: month,
      insuranceCompanyCode: insuranceCompany || undefined,
      insuranceTypeCode: insuranceType !== 'all' ? insuranceType : undefined,
      employeeCode: employee || undefined,
      searchCriteria: searchCriteria || undefined,
    }).then((res) => {
      setData(res.data?.content ?? []);
      setTotalCount(res.data?.totalElements ?? 0);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter
            label="해당월"
            value={targetMonth}
            onChange={setTargetMonth}
          />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employee}
            onChange={setEmployee}
            placeholder="사원"
          onSearch={() => setEmployeeDialogOpen(true)} />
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
            options={ALL_INSURANCE_OPTIONS}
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

      <div className="info-text mt-3">
        · 유지율을 클릭하면 상세내역을 볼 수 있습니다.
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="유지율(고액)"
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
