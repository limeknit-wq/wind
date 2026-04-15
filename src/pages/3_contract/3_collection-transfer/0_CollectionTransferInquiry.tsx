import { useState, useEffect} from 'react';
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
import { contractApi } from '../../../api/3_contract';
import { TRANSFER_REASON_OPTIONS } from '../../../constants/options';
import { getStoreCode } from '../../../components/shared/FilterField';

const columns = [
  { key: 'no', label: 'No', width: 50 },
  {
    key: 'currentCollector',
    label: '(현)수금자',
    children: [
      { key: 'collectionEmployeeCode', label: '본부', width: 80 },
      { key: 'category', label: '지점', width: 80 },
      { key: 'employeeCode', label: '사변', width: 60 },
      { key: 'agentName', label: '이름', width: 80 },
      { key: 'agentCode', label: '사용연코드', width: 100 },
    ],
  },
  {
    key: 'previousCollector',
    label: '(이전)수금자',
    children: [
      { key: 'recruitEmployeeCode', label: '본부', width: 80 },
      { key: 'contractTransferYn', label: '지점', width: 80 },
      { key: 'collectionNumber', label: '사변', width: 60 },
      { key: 'worker', label: '이름', width: 80 },
      { key: 'manualRegistration', label: '사용연코드', width: 100 },
    ],
  },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'recruitEmployeeCode', label: '모집사원명', width: 90 },
  { key: 'collectionEmployeeCode', label: '수금사원명', width: 90 },
  { key: 'insuranceCompany', label: '보험사명', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'paymentCycle', label: '종류', width: 60 },
  { key: 'premium', label: '납입보험료', width: 100 },
  { key: 'elapsedInstallment', label: '환산보험료', width: 100 },
  { key: 'transferDate', label: '납입방법', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'collectionDate', label: '만기일자', width: 100 },
];

const footerData: Record<string, any> = {
  no: '합계',
  collectionEmployeeCode: '',
  category: '',
  employeeCode: '',
  agentName: '',
  agentCode: '',
  recruitEmployeeCode: '',
  contractTransferYn: '',
  collectionNumber: '',
  worker: '',
  manualRegistration: '',
  policyNumber: '',
  insuranceCompany: '',
  productName: '',
  paymentCycle: '',
  premium: '0',
  elapsedInstallment: '0',
  transferDate: '',
  contractDate: '',
  collectionDate: '',
};

export default function CollectionTransferInquiry() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [orgCriteria, setOrgCriteria] = useState('received');
  const [receivedEmployee, setReceivedEmployee] = useState('');
  const [sentEmployee, setSentEmployee] = useState('');
  const [transferType, setTransferType] = useState('hq');
  const [transferReason, setTransferReason] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getCollections({
      storeCode: getStoreCode(orgValues),
      collectionDateFrom: startDate || undefined,
      collectionDateTo: endDate || undefined,
      collectionEmployeeCode: receivedEmployee || undefined,
      recruitEmployeeCode: sentEmployee || undefined,
      collectionStatus: transferReason || undefined,
    }).then((res) => {
      setData((res.data?.content ?? []).map((item: any, idx: number) => ({ ...item, no: idx + 1 })));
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
            options={TRANSFER_REASON_OPTIONS}
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="이관 수금사원 조회"
      />
    </div>
  );
}
