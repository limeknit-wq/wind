import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { TRANSFER_REASON_OPTIONS } from '../../../../constants/options';
import { getStoreCode } from '../../../../components/shared/FilterField';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'no', label: 'No', width: 50 },
  {
    key: 'currentCollector',
    label: '(현)수금자',
    children: [
      { key: 'collectionHeadquartersName', label: '본부', width: 80 },
      { key: 'currentCollectionEmployeeCode', label: '사번', width: 80 },
      { key: 'currentCollectionEmployeeName', label: '이름', width: 80 },
    ],
  },
  {
    key: 'previousCollector',
    label: '(이전)수금자',
    children: [
      { key: 'previousHeadquartersName', label: '본부', width: 80 },
      { key: 'previousCollectionEmployeeCode', label: '사번', width: 80 },
      { key: 'previousCollectionEmployeeName', label: '이름', width: 80 },
    ],
  },
  { key: 'transferDate', label: '이관일자', width: 100 },
  { key: 'transferType', label: '이관구분', width: 80 },
  { key: 'transferReason', label: '이관사유', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'paymentCycle', label: '납입주기', width: 60 },
  { key: 'originalPremium', label: '납입보험료', width: 100 },
  { key: 'monthlyConvertedPremium', label: '환산보험료', width: 100 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'maturityDate', label: '만기일자', width: 100 },
];

const footerData: Record<string, any> = {
  no: '합계',
  collectionHeadquartersName: '',
  currentCollectionEmployeeCode: '',
  currentCollectionEmployeeName: '',
  previousHeadquartersName: '',
  previousCollectionEmployeeCode: '',
  previousCollectionEmployeeName: '',
  transferDate: '',
  transferType: '',
  transferReason: '',
  policyNumber: '',
  recruitEmployeeName: '',
  insuranceCompanyName: '',
  productName: '',
  paymentCycle: '',
  originalPremium: '0',
  monthlyConvertedPremium: '0',
  contractorName: '',
  contractDate: '',
  maturityDate: '',
};

export default function CollectionTransferInquiry() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [orgCriteria, setOrgCriteria] = useState('received');
  const [receivedEmployee, setReceivedEmployee] = useState('');
  const [sentEmployee, setSentEmployee] = useState('');
  const [transferType, setTransferType] = useState('A');
  const [transferReason, setTransferReason] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getCollectionTransfer({
      storeCode: getStoreCode(orgValues),
      transferDateFrom: startDate?.replace(/-/g, '') || undefined,
      transferDateTo: endDate?.replace(/-/g, '') || undefined,
      receivedEmployeeCode: receivedEmployee || undefined,
      sentEmployeeCode: sentEmployee || undefined,
      transferType: transferType || undefined,
      transferReason: transferReason || undefined,
      orgCriteria: orgCriteria === 'received' ? '01' : '02',
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result.result ?? result;
      setData(Array.isArray(items) ? items.map((item: any, idx: number) => ({ ...item, no: idx + 1 })) : []);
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter
            label="이관일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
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
          onSearch={() => setEmployeeDialogOpen(true)} />
          <span className="filter-label">이관보낸사원</span>
          <SearchInput
            value={sentEmployee}
            onChange={setSentEmployee}
            placeholder="이관보낸사원"
          onSearch={() => setEmployeeDialogOpen(true)} />
          <RadioFilter
            label="이관구분"
            name="transferType"
            value={transferType}
            onChange={setTransferType}
            options={[
              { label: '본사Data', value: 'A' },
              { label: '사업단Data', value: 'B' },
            ]}
          />
          <SelectFilter
            label="이관사유"
            value={transferReason}
            onChange={setTransferReason}
            options={TRANSFER_REASON_OPTIONS}
          />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="이관 수금사원 조회"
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
