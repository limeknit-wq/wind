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

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'lastPaymentMonth', label: '최종납입일분', width: 100 },
  { key: 'lastPaymentDate', label: '최종납일', width: 100 },
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'insured', label: '피보험자', width: 80 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'depositPremium', label: '업금보험료', width: 100 },
  { key: 'lastDepositAmount', label: '최종업금액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'collectionStatus', label: '수금상태', width: 80 },
  { key: 'collectionBusiness', label: '수금영업', width: 80 },
  { key: 'arrears', label: '미채', width: 60 },
  { key: 'collectionDate', label: '수금일자', width: 100 },
  {
    key: 'collectionPerson',
    label: '수금인',
    children: [
      { key: 'collectionOrg', label: '소속', width: 80 },
      { key: 'collectionTeam', label: '팀', width: 60 },
      { key: 'collectionFpCode', label: 'FP코드', width: 80 },
      { key: 'collectionEmployeeNo', label: '사변', width: 60 },
      { key: 'collectionName', label: '성명', width: 80 },
    ],
  },
];

const footerData: Record<string, any> = {
  no: '합계',
  lastPaymentMonth: '',
  lastPaymentDate: '',
  insuranceCompany: '',
  policyNumber: '',
  contractor: '',
  insured: '',
  productName: '',
  depositPremium: '0',
  lastDepositAmount: '0',
  contractStatus: '',
  collectionStatus: '',
  collectionBusiness: '',
  arrears: '',
  collectionDate: '',
  collectionOrg: '',
  collectionTeam: '',
  collectionFpCode: '',
  collectionEmployeeNo: '',
  collectionName: '',
};

export default function CollectionContract() {
  const [lastPaymentStartDate, setLastPaymentStartDate] = useState('');
  const [lastPaymentEndDate, setLastPaymentEndDate] = useState('');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractStatus, setContractStatus] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');
  const [collectionPerson, setCollectionPerson] = useState('');
  const [recruitPerson, setRecruitPerson] = useState('');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter
            label="최종납입월분"
            startDate={lastPaymentStartDate}
            endDate={lastPaymentEndDate}
            onStartDateChange={setLastPaymentStartDate}
            onEndDateChange={setLastPaymentEndDate}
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
          <span style={{ fontSize: 12, color: '#e74c3c', marginLeft: 8 }}>
            * 수금 조회시 보험사를 필수로 선택하세요
          </span>
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={[
              { label: '-전체-', value: '' },
              { label: '유지', value: 'active' },
              { label: '실효', value: 'lapsed' },
              { label: '해지', value: 'cancelled' },
            ]}
          />
          <TextFilter
            label="계약자"
            value={contractor}
            onChange={setContractor}
          />
          <TextFilter
            label="피보험자"
            value={insured}
            onChange={setInsured}
          />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">수금인</span>
          <SearchInput
            value={collectionPerson}
            onChange={setCollectionPerson}
            placeholder="수금인"
          />
          <span className="filter-label">모집인</span>
          <SearchInput
            value={recruitPerson}
            onChange={setRecruitPerson}
            placeholder="모집인"
          />
        </FilterRow>
      </FilterArea>

      <div className="section-title" style={{ marginTop: 16 }}>
        <span>조회건수</span>
        <span className="record-count">[총 0 건]</span>
      </div>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
      />
    </div>
  );
}
