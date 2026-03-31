import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
} from '../../../components/shared/FilterField';

const columns = [
  { key: 'no', label: 'No', width: 50 },
  {
    key: 'currentCollector',
    label: '(현)수금자',
    children: [
      { key: 'curHeadquarters', label: '본부', width: 80 },
      { key: 'curBranch', label: '지점', width: 80 },
      { key: 'curEmployeeNo', label: '사변', width: 60 },
      { key: 'curName', label: '이름', width: 80 },
      { key: 'curLinkedCode', label: '사용연코드', width: 100 },
    ],
  },
  {
    key: 'previousCollector',
    label: '(이전)수금자',
    children: [
      { key: 'prevHeadquarters', label: '본부', width: 80 },
      { key: 'prevBranch', label: '지점', width: 80 },
      { key: 'prevEmployeeNo', label: '사변', width: 60 },
      { key: 'prevName', label: '이름', width: 80 },
      { key: 'prevLinkedCode', label: '사용연코드', width: 100 },
    ],
  },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 90 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'type', label: '종류', width: 60 },
  { key: 'paymentPremium', label: '납입보험료', width: 100 },
  { key: 'convertedPremium', label: '환산보험료', width: 100 },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'maturityDate', label: '만기일자', width: 100 },
];

const footerData: Record<string, any> = {
  no: '합계',
  curHeadquarters: '',
  curBranch: '',
  curEmployeeNo: '',
  curName: '',
  curLinkedCode: '',
  prevHeadquarters: '',
  prevBranch: '',
  prevEmployeeNo: '',
  prevName: '',
  prevLinkedCode: '',
  policyNumber: '',
  recruitEmployeeName: '',
  collectionEmployeeName: '',
  insuranceCompanyName: '',
  productName: '',
  type: '',
  paymentPremium: '0',
  convertedPremium: '0',
  paymentMethod: '',
  contractDate: '',
  maturityDate: '',
};

export default function CollectionTransferInquiry() {
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [orgCriteria, setOrgCriteria] = useState('received');
  const [receivedEmployee, setReceivedEmployee] = useState('');
  const [sentEmployee, setSentEmployee] = useState('');
  const [transferType, setTransferType] = useState('hq');
  const [transferReason, setTransferReason] = useState('');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter
            label="이관일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <RadioFilter
            label="조직기준"
            name="orgCriteria"
            value={orgCriteria}
            onChange={setOrgCriteria}
            options={[
              { label: '이관받은사원조직(현)', value: 'received' },
              { label: '이관보낸사원조직(이전)', value: 'sent' },
            ]}
          />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">이관받은사원</span>
          <SearchInput
            value={receivedEmployee}
            onChange={setReceivedEmployee}
            placeholder="이관받은사원"
          />
          <span className="filter-label">이관보낸사원</span>
          <SearchInput
            value={sentEmployee}
            onChange={setSentEmployee}
            placeholder="이관보낸사원"
          />
          <RadioFilter
            label="이관구분"
            name="transferType"
            value={transferType}
            onChange={setTransferType}
            options={[
              { label: '본사Data', value: 'hq' },
              { label: '사업단Data', value: 'bu' },
            ]}
          />
          <SelectFilter
            label="이관사유"
            value={transferReason}
            onChange={setTransferReason}
            options={[{ label: '-전체-', value: '' }]}
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
        title="이관 수금사원 조회"
      />
    </div>
  );
}
