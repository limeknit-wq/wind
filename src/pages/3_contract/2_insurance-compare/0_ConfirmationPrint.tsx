import { useState, useEffect} from 'react';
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
import { contractApi } from '../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';
import { getStoreCode } from '../../../components/shared/FilterField';

const SUB_TABS = [
  '# 상품비교공시 생보',
  '# 상품비교공시 손보',
  '+ 신규 확인서 추가',
] as const;

const columns = [
  { key: 'contractCode', label: '신청번호', width: 90 },
  { key: 'insuranceStartDate', label: '선정일자', width: 100 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'contractorResidentNumber', label: '계약자생년월일', width: 110 },
  { key: 'contractorPhone', label: '사업자번호', width: 110 },
  { key: 'insuranceCompanyCode', label: '보험사명', width: 100 },
  { key: 'productName', label: '보험상품', width: 140 },
  { key: 'recruitEmployeeCode', label: '설계사원코드', width: 100 },
  { key: 'recruitAgentCode', label: '사원명', width: 80 },
  { key: 'contractTransferType', label: '사업단명', width: 100 },
  { key: 'endorsementType', label: '본부', width: 80 },
  { key: 'receiptStatus', label: '지점', width: 80 },
  { key: 'collectionMethod', label: '센터(팀)', width: 80 },
  { key: 'collectionAgentCode', label: '팀', width: 60 },
  { key: 'prepaymentYn', label: '출력여부', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'registerEmployeeCode', label: '등록사원코드', width: 100 },
  { key: 'modifyEmployeeCode', label: '등록사원명', width: 90 },
];

const footerData: Record<string, any> = {
  contractCode: '건수',
  insuranceStartDate: '0',
  contractorName: '',
  contractorResidentNumber: '',
  contractorPhone: '',
  insuranceCompanyCode: '',
  productName: '',
  recruitEmployeeCode: '',
  recruitAgentCode: '',
  contractTransferType: '',
  endorsementType: '',
  receiptStatus: '',
  collectionMethod: '',
  collectionAgentCode: '',
  prepaymentYn: '',
  policyNumber: '',
  contractDate: '',
  registerEmployeeCode: '',
  modifyEmployeeCode: '',
};

export default function ConfirmationPrint() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [employee, setEmployee] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [productName, setProductName] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getContracts({
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode: insuranceCompany || undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      contractorName: contractorName || undefined,
      recruitEmployeeCode: employee || undefined,
    }).then((res) => {
      setData(res.data?.content ?? []);
      setTotalCount(res.data?.totalElements ?? 0);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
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
    </div>
  );
}
