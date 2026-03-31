import { useState } from 'react';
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

const SUB_TABS = ['신계약'] as const;

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionCode', label: '수금코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'insuranceCompany', label: '보험사명', width: 100 },
  { key: 'lifeNonLifeType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'insured', label: '피보험자', width: 80 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100 },
  { key: 'premium', label: '보험료', width: 100 },
  { key: 'convertedPremium', label: '환산보험료', width: 100 },
  { key: 'adjustedConvertedAmount', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetail', label: '계약상세', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'paymentDate', label: '납입일', width: 100 },
  { key: 'lastPayment', label: '최종납입', width: 100 },
  { key: 'lastInstallment', label: '최종절도', width: 80 },
];

const footerData: Record<string, any> = {
  no: '합계',
  collectionCode: '',
  employeeName: '',
  collectionEmployeeCode: '',
  recruitEmployeeName: '',
  insuranceCompany: '',
  lifeNonLifeType: '',
  policyNumber: '',
  contractor: '',
  insured: '',
  monthlyPremium: '0',
  premium: '0',
  convertedPremium: '0',
  adjustedConvertedAmount: '0',
  contractStatus: '',
  contractDetail: '',
  contractDate: '',
  paymentMethod: '',
  paymentDate: '',
  lastPayment: '',
  lastInstallment: '',
};

export default function NewContractClosing() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [managementType, setManagementType] = useState('recruit');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [contractType, setContractType] = useState('all');
  const [contractStatus, setContractStatus] = useState('');
  const [closingType, setClosingType] = useState('settlement');
  const [insuredName, setInsuredName] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showExcel
        showCsv
        extraButtons={
          <button type="button" className="btn">
            정산업로드현황
          </button>
        }
      >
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
            options={[{ label: '-전체-', value: '' }]}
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
            options={[{ label: '-전체-', value: '' }]}
          />
          <RadioFilter
            label="마감구분"
            name="closingType"
            value={closingType}
            onChange={setClosingType}
            options={[{ label: '정산(마감)', value: 'settlement' }]}
          />
          <TextFilter
            label="피보험자"
            value={insuredName}
            onChange={setInsuredName}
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

      {/* Info text */}
      <div className="info-text" style={{ margin: '8px 0', fontSize: 12, color: '#e74c3c' }}>
        ※ '환납화보험료'란, 보험료 납입방법 (월납, 2개월납...) 보험료를 월단위로 환산한 보험료를 의미합니다.
      </div>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
        title="신계약 마감조회(전월)"
      />
    </div>
  );
}
