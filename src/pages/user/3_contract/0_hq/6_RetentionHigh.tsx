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
      { key: 'contractTransferType', label: '사업단명', width: 100 },
      { key: 'endorsementType', label: '본부명', width: 100 },
      { key: 'receiptStatus', label: '지점명', width: 100 },
      { key: 'recruitEmployeeCode', label: '사원코드', width: 90 },
      { key: 'contractorName', label: '사원명', width: 80 },
      { key: 'contractDate', label: '입사일자', width: 100 },
      { key: 'maturityDate', label: '퇴사일자', width: 100 },
    ],
  },
  {
    key: 'highRetentionRate',
    label: '해당월도 산출 고액계약유지율',
    children: [
      { key: 'convertedP1stYear', label: '2회 모집고', width: 80 },
      { key: 'convertedP2ndYear', label: '2회 유지고', width: 80 },
      { key: 'convertedP3rdYear', label: '2회 유지율', width: 80 },
      { key: 'mc1stYear', label: '4회 모집고', width: 80 },
      { key: 'mc2ndYear', label: '4회 유지고', width: 80 },
      { key: 'mc3rdYear', label: '4회 유지율', width: 80 },
      { key: 'monthlyPremium', label: '7회 모집고', width: 80 },
      { key: 'monthlyConvertedPremium', label: '7회 유지고', width: 80 },
      { key: 'actualPremium', label: '7회 유지율', width: 80 },
      { key: 'originalPremium', label: '13회 모집고', width: 80 },
      { key: 'firstPremium', label: '13회 유지고', width: 80 },
      { key: 'insuranceAmount', label: '13회 유지율', width: 80 },
      { key: 'totalConvertedPremium', label: '14회 모집고', width: 80 },
      { key: 'insurerConvertedP1stYear', label: '14회 유지고', width: 80 },
    ],
  },
];

const footerData: Record<string, any> = {
  contractTransferType: '합계',
  endorsementType: '',
  receiptStatus: '',
  recruitEmployeeCode: '',
  contractorName: '',
  contractDate: '',
  maturityDate: '',
  convertedP1stYear: '0',
  convertedP2ndYear: '0',
  convertedP3rdYear: '0.00%',
  mc1stYear: '0',
  mc2ndYear: '0',
  mc3rdYear: '0.00%',
  monthlyPremium: '0',
  monthlyConvertedPremium: '0',
  actualPremium: '0.00%',
  originalPremium: '0',
  firstPremium: '0',
  insuranceAmount: '0.00%',
  totalConvertedPremium: '0',
  insurerConvertedP1stYear: '0',
};

export default function RetentionHigh() {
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
    contractApi.getRetentionRateHigh({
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
        title="유지율(고액)"
      />
    </div>
  );
}
