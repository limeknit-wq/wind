import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
  CheckboxFilter,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { getStoreCode } from '../../../../components/shared/FilterField';

const columns = [
  {
    key: 'relatedEmployee',
    label: '관련사원',
    children: [
      { key: 'businessUnitName', label: '사업단명', width: 100 },
      { key: 'headquartersName', label: '본부명', width: 100 },
      { key: 'subBranchName', label: '지점명', width: 100 },
      { key: 'recruitEmployeeCode', label: '사원코드', width: 90 },
      { key: 'recruitEmployeeName', label: '사원명', width: 80 },
      { key: 'hireDate', label: '입사일자', width: 100 },
      { key: 'resignDate', label: '퇴사일자', width: 100 },
    ],
  },
  {
    key: 'retentionRate',
    label: '유지율',
    children: [
      { key: 'col2', label: '2회 모집고', width: 80 },
      { key: 'col2_Maintenance', label: '2회 유지고', width: 80 },
      { key: 'col2_MaintenanceRate', label: '2회 유지율', width: 80 },
      { key: 'col4', label: '4회 모집고', width: 80 },
      { key: 'col4_Maintenance', label: '4회 유지고', width: 80 },
      { key: 'col4_MaintenanceRate', label: '4회 유지율', width: 80 },
      { key: 'col7', label: '7회 모집고', width: 80 },
      { key: 'col7_Maintenance', label: '7회 유지고', width: 80 },
      { key: 'col7_MaintenanceRate', label: '7회 유지율', width: 80 },
      { key: 'col13', label: '13회 모집고', width: 80 },
      { key: 'col13_Maintenance', label: '13회 유지고', width: 80 },
      { key: 'col13_MaintenanceRate', label: '13회 유지율', width: 80 },
      { key: 'col14', label: '14회 모집고', width: 80 },
      { key: 'col14_Maintenance', label: '14회 유지고', width: 80 },
    ],
  },
];

const footerData: Record<string, any> = {
  businessUnitName: '합계',
  headquartersName: '',
  subBranchName: '',
  recruitEmployeeCode: '',
  recruitEmployeeName: '',
  hireDate: '',
  resignDate: '',
  col2: '0',
  col2_Maintenance: '0',
  col2_MaintenanceRate: '0.00%',
  col4: '0',
  col4_Maintenance: '0',
  col4_MaintenanceRate: '0.00%',
  col7: '0',
  col7_Maintenance: '0',
  col7_MaintenanceRate: '0.00%',
  col13: '0',
  col13_Maintenance: '0',
  col13_MaintenanceRate: '0.00%',
  col14: '0',
  col14_Maintenance: '0',
};

export default function RetentionConfirmed() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [targetMonth, setTargetMonth] = useState('202201');
  const [employee, setEmployee] = useState('');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [searchCriteria, setSearchCriteria] = useState('division');
  const [includeOrgName, setIncludeOrgName] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    const month = targetMonth ? targetMonth.replace(/-/g, '').substring(0, 6) : undefined;
    contractApi.getRetentionRate({
      storeCode: getStoreCode(orgValues),
      calculationMonth: month,
      insuranceCompanyCode: insuranceCompany || undefined,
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
          <DateRangeFilter
            label="해당월"
            startDate={targetMonth}
            endDate={targetMonth}
            onStartDateChange={setTargetMonth}
            onEndDateChange={setTargetMonth}
            quickButtons={['당월', '전월', '전전월']}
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

      <div className="section-title mt-3">
        <span>조회건수</span>
        <span className="record-count">[총 0 건]</span>
      </div>

      <div className="info-text">
        · 유지율을 클릭하면 상세내역을 볼 수 있습니다.
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="유지율(확정)"
      />
    </div>
  );
}
