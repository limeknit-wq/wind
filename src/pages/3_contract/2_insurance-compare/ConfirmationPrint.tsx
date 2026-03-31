import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../components/shared/FilterField';

const SUB_TABS = [
  '# 상품비교공시 생보',
  '# 상품비교공시 손보',
  '+ 신규 확인서 추가',
] as const;

const columns = [
  { key: 'requestNumber', label: '신청번호', width: 90 },
  { key: 'selectionDate', label: '선정일자', width: 100 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'contractorBirthDate', label: '계약자생년월일', width: 110 },
  { key: 'businessNumber', label: '사업자번호', width: 110 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'insuranceProduct', label: '보험상품', width: 140 },
  { key: 'designEmployeeCode', label: '설계사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'divisionName', label: '사업단명', width: 100 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'center', label: '센터(팀)', width: 80 },
  { key: 'team', label: '팀', width: 60 },
  { key: 'printStatus', label: '출력여부', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'registerEmployeeCode', label: '등록사원코드', width: 100 },
  { key: 'registerEmployeeName', label: '등록사원명', width: 90 },
];

const footerData: Record<string, any> = {
  requestNumber: '건수',
  selectionDate: '0',
  contractor: '',
  contractorBirthDate: '',
  businessNumber: '',
  insuranceCompanyName: '',
  insuranceProduct: '',
  designEmployeeCode: '',
  employeeName: '',
  divisionName: '',
  headquarters: '',
  branch: '',
  center: '',
  team: '',
  printStatus: '',
  policyNumber: '',
  contractDate: '',
  registerEmployeeCode: '',
  registerEmployeeName: '',
};

export default function ConfirmationPrint() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [employee, setEmployee] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [productName, setProductName] = useState('');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter
            label="선정기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employee}
            onChange={setEmployee}
            placeholder="사원"
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={[{ label: '-전체-', value: '' }]}
          />
          <TextFilter
            label="계약자명"
            value={contractorName}
            onChange={setContractorName}
          />
          <TextFilter
            label="보험상품명"
            value={productName}
            onChange={setProductName}
          />
        </FilterRow>
      </FilterArea>

      {/* Sub-tabs */}
      <div style={{ marginTop: 16 }}>
        <div className="sub-tab-bar">
          {SUB_TABS.map((tab) => (
            <button
              key={tab}
              type="button"
              className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
              onClick={() => setActiveSubTab(tab)}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
        title="확인서출력"
      />
    </div>
  );
}
