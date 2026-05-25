import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  DateRangeFilter,
  getStoreCode,
  getMonthRange,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { INSURANCE_NAME_MAP, CONTRACT_STATUS_OPTIONS } from '../../../../constants/options';

const CONTRACT_STATUS_MAP: Record<string, string> = Object.fromEntries(
  CONTRACT_STATUS_OPTIONS.filter((o) => o.value).map((o) => [o.value, o.label])
);

const columns = [
  {
    key: 'recruitEmployee',
    label: '모집사원',
    children: [
      { key: 'recruitEmployeeName', label: '사원명', width: 80 },
      { key: 'recruitEmployeeCode', label: '사원코드', width: 90 },
    ],
  },
  {
    key: 'collectionEmployee',
    label: '수금사원',
    children: [
      { key: 'collectionEmployeeName', label: '사원명', width: 80 },
      { key: 'collectionEmployeeCode', label: '사원코드', width: 90 },
    ],
  },
  {
    key: 'contractorInfo',
    label: '계약자',
    children: [
      { key: 'contractor', label: '계약자명', width: 80 },
      { key: 'contractorResidentNumber', label: '생년월일', width: 100 },
      { key: 'contractorMobile', label: '휴대폰', width: 120 },
    ],
  },
  { key: 'samePersonInfo', label: '신상정보동일', width: 90 },
  {
    key: 'insuredInfo',
    label: '피보험자',
    children: [
      { key: 'insured', label: '피보험자명', width: 80 },
      { key: 'insuredResidentNumber', label: '생년월일', width: 100 },
      { key: 'insuredMobile', label: '휴대폰', width: 120 },
    ],
  },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'blank', label: '', width: 30 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  {
    key: 'insurancePeriod',
    label: '보험기간',
    children: [
      { key: 'dateValue', label: '시작일자', width: 100 },
      { key: 'maturityDate', label: '종료일자', width: 100 },
    ],
  },
  { key: 'paidPremium', label: '납입보험료', width: 100 },
  { key: 'convertedPremium', label: '환산보험료', width: 100 },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'collectionMethod', label: '수금방법', width: 80 },
  { key: 'transferDate', label: '수납일', width: 90 },
  {
    key: 'paymentPeriod',
    label: '납입기간',
    children: [
      { key: 'paymentInstallment', label: '년납', width: 60 },
      { key: 'Installment', label: '세납', width: 60 },
    ],
  },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function SimpleContractRegister() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState(() => getMonthRange(0).start);
  const [endDate, setEndDate] = useState(() => getMonthRange(0).end);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const handleSearch = () => {
    const params = {
      storeCode: getStoreCode(orgValues),
      contractDateFrom: startDate?.replace(/-/g, '') || undefined,
      contractDateTo: endDate?.replace(/-/g, '') || undefined,
      simpleRegistrationOnly: true,
      page: 0,
      size: 10000,
    };
    console.log('[SimpleContractRegister] 조회 params:', params);
    contractApi.getContractsGa(params).then((res) => {
      console.log('[SimpleContractRegister] 응답 res.data:', res.data);
      const result = res.data as any;
      const items = result.content ?? result;
      console.log('[SimpleContractRegister] items:', Array.isArray(items) ? items.length : items, 'totalElements:', result.totalElements);
      setData(Array.isArray(items) ? items.map((item: any) => ({
        ...item,
        insuranceCompanyName: INSURANCE_NAME_MAP[item.partnerCompany] || item.partnerCompany,
        contractStatus: CONTRACT_STATUS_MAP[item.contractStatus] || item.contractStatus,
      })) : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    }).catch((err) => {
      console.error('[SimpleContractRegister] 조회 에러:', err);
    });
  };

  const handleAddRow = () => {
    setData((prev) => [
      ...prev,
      {
        recruitEmployeeName: '',
        recruitEmployeeCode: '',
        collectionEmployeeName: '',
        collectionEmployeeCode: '',
        contractor: '',
        contractorResidentNumber: '',
        contractorMobile: '',
        insured: '',
        insuredResidentNumber: '',
        insuredMobile: '',
        partnerCompany: '',
        productName: '',
        policyNumber: '',
        contractDate: '',
        dateValue: '',
        maturityDate: '',
        paidPremium: '',
        convertedPremium: '',
        collectionMethod: '',
        transferDate: '',
        paymentMethod: '',
        contractStatus: '',
        remarks: '',
      },
    ]);
  };

  const handleDeleteRow = () => {
    setData((prev) => (prev.length > 0 ? prev.slice(0, -1) : prev));
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '당월말', '전월', '전전월', '전체']}
          />
        </FilterRow>
      </FilterArea>

      <div className="info-text" style={{ color: 'var(--color-danger)', fontWeight: 600 }}>
        ※ 본 메뉴는 ■은 계약입력을 위한 메뉴로 계약 입력 후 저장만 가능합니다. 입력된 계약의 수정, 삭제처리는 [계약등록(사업단)] 메뉴에서 처리 바랍니다.
      </div>

      <div className="page-top-bar">
        <div className="section-title">
          <span>조회건수</span>
          <span className="record-count">[총 {totalCount} 건]</span>
        </div>
        <div className="page-actions" style={{ marginBottom: 0 }}>
          <button type="button" className="btn btn-sm" onClick={handleAddRow}>
            행추가
          </button>
          <button type="button" className="btn btn-sm" onClick={handleDeleteRow}>
            행삭제
          </button>
        </div>
      </div>

      <BasicTable
        columns={columns}
        data={data}
        totalCount={totalCount}
        pageSize={10000}
      />
    </div>
  );
}
