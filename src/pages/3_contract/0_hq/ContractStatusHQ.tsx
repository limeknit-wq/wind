import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../components/shared/FilterField';
import { contractApi } from '../../../api/3_contract';
import {
  ALL_INSURANCE_OPTIONS,
  CONTRACT_STATUS_OPTIONS,
  COLLECTION_STATUS_OPTIONS,
  MANAGEMENT_TRANSFER_OPTIONS,
  EMPLOYEE_STATUS_OPTIONS,
} from '../../../constants/options';

const SUB_TABS = ['보유계약'] as const;

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 90 },
  { key: 'recruitEmployeeCode', label: '모집사원코드', width: 100 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'insuranceCompanyCode', label: '보험사명', width: 100 },
  { key: 'contractType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'contractorResidentNumber', label: '계약자주민번호', width: 120 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100 },
  { key: 'actualPremium', label: '보험료', width: 100 },
  { key: 'convertedP1stYear', label: '환산보험료', width: 100 },
  { key: 'convertedP2ndYear', label: '2차년환산', width: 90 },
  { key: 'convertedP3rdYear', label: '3차년환산', width: 90 },
  { key: 'totalConvertedPremium', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetailStatus', label: '계약상세', width: 80 },
  { key: 'receiptStatus', label: '수납상태', width: 80 },
];

const footerData: Record<string, any> = {
  no: '합계',
  collectionEmployeeCode: '',
  collectionEmployeeName: '',
  recruitEmployeeCode: '',
  recruitEmployeeName: '',
  insuranceCompanyCode: '',
  contractType: '',
  policyNumber: '',
  contractorName: '',
  contractorResidentNumber: '',
  insuredName: '',
  monthlyPremium: '0',
  actualPremium: '0',
  convertedP1stYear: '0',
  convertedP2ndYear: '0',
  convertedP3rdYear: '0',
  totalConvertedPremium: '0',
  contractStatus: '',
  contractDetailStatus: '',
  receiptStatus: '',
};

export default function ContractStatusHQ() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [managementType, setManagementType] = useState('recruit');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [contractType, setContractType] = useState('all');
  const [contractStatus, setContractStatus] = useState('');
  const [collectionStatus, setCollectionStatus] = useState('');
  const [maGwanType, setMaGwanType] = useState('');
  const [employeeStatus, setEmployeeStatus] = useState('');
  const [insuredName, setInsuredName] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getContracts({
      insuranceTypeCode: insuranceType === 'all' ? undefined : insuranceType,
      insuranceCompanyCode: insuranceCompany || undefined,
      contractType: contractType === 'all' ? undefined : contractType,
      contractStatus: contractStatus || undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      policyNumber: policyNumber || undefined,
      contractorName: contractorName || undefined,
      insuredName: insuredName || undefined,
      recruitEmployeeCode: recruitEmployee || undefined,
      collectionEmployeeCode: collectionEmployee || undefined,
    }).then((res) => {
      const content = res.data.content || res.data;
      setData(content.map((item: any, idx: number) => ({ ...item, no: idx + 1 })));
      setTotalCount(res.data.totalElements ?? content.length);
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
          <OrgFilter />
          <RadioFilter
            label="관리구분"
            name="managementType"
            value={managementType}
            onChange={setManagementType}
            options={[
              { label: '모집사원', value: 'recruit' },
              { label: '수금사원', value: 'collection' },
            ]}
          />
          <span className="filter-label">모집사원</span>
          <SearchInput
            value={recruitEmployee}
            onChange={setRecruitEmployee}
            placeholder="모집사원"
          />
          <span className="filter-label">수금사원</span>
          <SearchInput
            value={collectionEmployee}
            onChange={setCollectionEmployee}
            placeholder="수금사원"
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
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="계약구분"
            name="contractType"
            value={contractType}
            onChange={setContractType}
            options={[
              { label: '전체', value: 'all' },
              { label: '장기', value: 'longterm' },
              { label: '일반', value: 'general' },
            ]}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={CONTRACT_STATUS_OPTIONS}
          />
          <SelectFilter
            label="수금상태"
            value={collectionStatus}
            onChange={setCollectionStatus}
            options={COLLECTION_STATUS_OPTIONS}
          />
          <SelectFilter
            label="마관구분"
            value={maGwanType}
            onChange={setMaGwanType}
            options={MANAGEMENT_TRANSFER_OPTIONS}
          />
          <SelectFilter
            label="수금사원 재적구분"
            value={employeeStatus}
            onChange={setEmployeeStatus}
            options={EMPLOYEE_STATUS_OPTIONS}
          />
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
          <TextFilter
            label="계약자"
            value={contractorName}
            onChange={setContractorName}
          />
          <TextFilter
            label="피보험자"
            value={insuredName}
            onChange={setInsuredName}
          />
        </FilterRow>
      </FilterArea>

      {/* Info texts */}
      <div style={{ margin: '8px 0', fontSize: 12 }}>
        <div style={{ color: '#e74c3c' }}>
          ※ '가상계좌/방문수금'은 수납상태에서 확인 가능합니다.
        </div>
        <div style={{ color: '#e74c3c' }}>
          ※ 계약상태 : 유지, 실효, 해지, 만기 등 보험사에서 제공하는 상태입니다.
        </div>
        <div style={{ color: '#e74c3c' }}>
          ※ '환납화보험료'란, 보험료 납입방법 (월납, 2개월납...) 보험료를 월단위로 환산한 보험료를 의미합니다.
        </div>
      </div>

      {/* Sub-tabs */}
      <div style={{ marginTop: 8 }}>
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
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="계약현황(본사)"
      />
    </div>
  );
}
