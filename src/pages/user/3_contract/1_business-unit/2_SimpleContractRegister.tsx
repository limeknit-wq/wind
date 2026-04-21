import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
} from '../../../../components/shared/FilterField';

const columns = [
  {
    key: 'recruitEmployee',
    label: '모집사원',
    children: [
      { key: 'recruitName', label: '사원명', width: 80 },
      { key: 'recruitCode', label: '사원코드', width: 90 },
    ],
  },
  {
    key: 'collectionEmployee',
    label: '수금사원',
    children: [
      { key: 'collectionName', label: '사원명', width: 80 },
      { key: 'collectionCode', label: '사원코드', width: 90 },
    ],
  },
  {
    key: 'contractorInfo',
    label: '계약자',
    children: [
      { key: 'contractorName', label: '계약자명', width: 80 },
      { key: 'contractorBirthDate', label: '생년월일', width: 100 },
      { key: 'contractorPhone', label: '휴대폰', width: 120 },
    ],
  },
  { key: 'lifeNonLifeType', label: '생손보구분', width: 80 },
  {
    key: 'insuredInfo',
    label: '피보험자',
    children: [
      { key: 'insuredName', label: '피보험자명', width: 80 },
      { key: 'insuredBirthDate', label: '생년월일', width: 100 },
      { key: 'insuredPhone', label: '휴대폰', width: 120 },
    ],
  },
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  {
    key: 'insurancePeriod',
    label: '보험기간',
    children: [
      { key: 'periodStartDate', label: '시작일자', width: 100 },
      { key: 'periodEndDate', label: '종료일자', width: 100 },
    ],
  },
  { key: 'paymentPremium', label: '납입보험료', width: 100 },
];

export default function SimpleContractRegister() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [data, setData] = useState<any[]>([]);

  const handleSearch = () => {
    // Search logic
  };

  const handleAddRow = () => {
    setData((prev) => [
      ...prev,
      {
        recruitName: '',
        recruitCode: '',
        collectionName: '',
        collectionCode: '',
        contractorName: '',
        contractorBirthDate: '',
        contractorPhone: '',
        lifeNonLifeType: '',
        insuredName: '',
        insuredBirthDate: '',
        insuredPhone: '',
        insuranceCompany: '',
        productName: '',
        policyNumber: '',
        contractDate: '',
        periodStartDate: '',
        periodEndDate: '',
        paymentPremium: '',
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
          />
        </FilterRow>
      </FilterArea>

      <div className="warning-text" style={{ fontWeight: 600 }}>
        ※ 계약간편등록은 사업단에서 간편하게 계약을 등록하는 기능입니다. 등록 후 본사에서 확인/승인 절차가 필요합니다.
      </div>

      <div className="page-top-bar">
        <div className="section-title">
          <span>조회건수</span>
          <span className="record-count">[총 {data.length} 건]</span>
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

      <DataTable
        columns={columns}
        data={data}
        totalCount={data.length}
      />
    </div>
  );
}
