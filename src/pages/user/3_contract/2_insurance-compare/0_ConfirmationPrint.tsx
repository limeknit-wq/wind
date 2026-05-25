import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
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

const makeFooterData = (count: number): Record<string, any> => ({
  documentNumber: '건수',
  requestDate: String(count),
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
});

export default function ConfirmationPrint() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [employee, setEmployee] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [productName, setProductName] = useState('');
  // data/totalCount는 allData + 탭 필터링으로 대체

  const [allData, setAllData] = useState<any[]>([]);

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
      const list = Array.isArray(items) ? items : [];
      setAllData(list);
    });
  };

  // 생손보 탭에 따라 데이터 필터링
  const filteredData = activeSubTab === SUB_TABS[0]
    ? allData.filter((r: any) => r.insuranceCompanyCode?.startsWith('ISR1'))
    : activeSubTab === SUB_TABS[1]
      ? allData.filter((r: any) => r.insuranceCompanyCode?.startsWith('ISR2'))
      : allData;

  // filteredData를 data/totalCount에 반영
  const displayData = filteredData;
  const displayCount = filteredData.length;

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
            quickButtons={['당일', '당월', '당월말', '전월', '전전월', '전체']}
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

      <BasicTable
        key={activeSubTab}
        columns={columns}
        data={displayData}
        footerData={makeFooterData(displayCount)}
        totalCount={displayCount}
        title="확인서출력"
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployee(emp.employeeCode);
        }}
        title="사원 선택"
      />
    </div>
  );
}
