import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { getStoreCode } from '../../../../components/shared/FilterField';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const SUB_TABS = [
  '# 상품비교공시 생보',
  '# 상품비교공시 손보',
  '+ 신규 확인서 추가',
] as const;

const columns = [
  { key: 'documentNumber', label: '신청번호', width: 90 },
  { key: 'requestDate', label: '신청일자', width: 100 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'birthDate', label: '계약자생년월일', width: 110 },
  { key: 'businessNumber', label: '사업자번호', width: 110 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'insuranceProduct', label: '보험상품', width: 140 },
  { key: 'employeeCode', label: '설계사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'businessUnitName', label: '사업단명', width: 100 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 60 },
  { key: 'printYn', label: '출력여부', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'registerEmployeeCode', label: '등록사원코드', width: 100 },
  { key: 'registerEmployeeName', label: '등록사원명', width: 90 },
];

const footerData: Record<string, any> = {
  documentNumber: '건수',
  requestDate: '0',
  contractor: '',
  birthDate: '',
  businessNumber: '',
  insuranceCompanyName: '',
  insuranceProduct: '',
  employeeCode: '',
  employeeName: '',
  businessUnitName: '',
  headquartersName: '',
  subBranchName: '',
  centerName: '',
  teamName: '',
  printYn: '',
  policyNumber: '',
  contractDate: '',
  registerEmployeeCode: '',
  registerEmployeeName: '',
};

export default function ConfirmationPrint() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [employee, setEmployee] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [contractorName, setContractorName] = useState('');
  const [productName, setProductName] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getInsuranceComparison({
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode: insuranceCompany || undefined,
      startDate: startDate?.replace(/-/g, '') || undefined,
      endDate: endDate?.replace(/-/g, '') || undefined,
      contractorName: contractorName || undefined,
      productName: productName || undefined,
      employeeCode: employee || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} label="영업조직" />
          <DateRangeFilter
            label="신청기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당월', '당월말', '전월', '전전월', '전체']}
          />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employee}
            onChange={setEmployee}
            placeholder="사원"
          onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={ALL_INSURANCE_OPTIONS}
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

      <div className="mt-3">
        <div className="sub-tabs">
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
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="확인서출력"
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
