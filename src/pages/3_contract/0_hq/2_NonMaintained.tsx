import { useState, useEffect} from 'react';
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
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';
import { getStoreCode } from '../../../components/shared/FilterField';

const columns = [
  { key: 'no', label: 'No', width: 50 },
  {
    key: 'collectionEmployeeInfo',
    label: '수금원정보',
    children: [
      { key: 'contractTransferType', label: '사업단', width: 80 },
      { key: 'endorsementType', label: '본부', width: 80 },
      { key: 'receiptStatus', label: '지점', width: 80 },
      { key: 'collectionMethod', label: '센터(팀)', width: 80 },
      { key: 'collectionAgentCode', label: '팀', width: 60 },
      { key: 'collectionEmployeeCode', label: '실원', width: 60 },
      { key: 'recruitEmployeeCode', label: '사원명', width: 80 },
    ],
  },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetailStatus', label: '수납상태', width: 80 },
  { key: 'insuranceCompanyCode', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'paymentCycle', label: '납입주기', width: 70 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'actualPremium', label: '보험료', width: 100 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'monthlyPremium', label: '보험료', width: 100 },
  { key: 'lastPaymentDate', label: '최종납입일', width: 100 },
  { key: 'paymentDueName', label: '납입방법', width: 80 },
  { key: 'statusChangeDate', label: '환종결과일', width: 100 },
  { key: 'paymentDueCode', label: '납일기간', width: 80 },
  { key: 'insurancePeriod', label: '보험기간', width: 80 },
];

const footerData: Record<string, any> = {
  no: '합계',
  contractTransferType: '',
  endorsementType: '',
  receiptStatus: '',
  collectionMethod: '',
  collectionAgentCode: '',
  collectionEmployeeCode: '',
  recruitEmployeeCode: '',
  contractStatus: '',
  contractDetailStatus: '',
  insuranceCompanyCode: '',
  policyNumber: '',
  contractDate: '',
  productName: '',
  paymentCycle: '',
  contractorName: '',
  actualPremium: '0',
  insuredName: '',
  monthlyPremium: '0',
  lastPaymentDate: '',
  paymentDueName: '',
  statusChangeDate: '',
  paymentDueCode: '',
  insurancePeriod: '',
};

export default function NonMaintained() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [collectionStatusVal, setCollectionStatusVal] = useState('overdue');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [collectionEmployeeCode, setCollectionEmployeeCode] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getContracts({
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode: insuranceCompany || undefined,
      insuranceTypeCode: insuranceType !== 'all' ? insuranceType : undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      collectionEmployeeCode: collectionEmployeeCode || undefined,
      contractorName: contractor || undefined,
      insuredName: insured || undefined,
      policyNumber: policyNumber || undefined,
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
          <SelectFilter
            label="수납상태"
            value={collectionStatusVal}
            onChange={setCollectionStatusVal}
            options={[
              { label: '연체', value: 'overdue' },
              { label: '실효', value: 'lapsed' },
            ]}
          />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="계약년월"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <span style={{ fontSize: 12, color: 'var(--color-danger)', marginLeft: 4 }}>
            (기간은 가능하면 1개월씩)
          </span>
        </FilterRow>
        <FilterRow>
          <span className="filter-label">수금사원코드</span>
          <SearchInput
            value={collectionEmployeeCode}
            onChange={setCollectionEmployeeCode}
            placeholder="수금사원코드"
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
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
        </FilterRow>
      </FilterArea>

      <div className="warning-text">
        ※ 루트넷 본사DATA 기준으로 조회됩니다.
      </div>
      <div className="warning-text">
        ※ 보험사에서 제공하는 데이터 기준이며, 실제와 다를 수 있습니다.
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="미유지(연체,실효)"
      />
    </div>
  );
}
