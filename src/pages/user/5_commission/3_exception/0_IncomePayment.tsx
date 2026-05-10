
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, MonthFilter, RadioFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

const INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

const columns = [
  { key: 'checkbox', label: '', width: 35 },
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'exceptionType', label: '예외구분', width: 65 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 85 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 75 },
  { key: 'divisionLeaderCode', label: '사업단장코드', width: 85 },
  { key: 'divisionLeaderName', label: '사업단장명', width: 75 },
  { key: 'paymentAmount', label: '지급액', width: 80, align: 'right' as const },
  { key: 'deductionAmount', label: '공제액', width: 80, align: 'right' as const },
  { key: 'taxableYn', label: '과표여부', width: 60 },
  { key: 'prePaidDeductionYn', label: '기지급공제여부', width: 95 },
  { key: 'withholdingTaxDeductionYn', label: '원천세(기)공제여부', width: 110 },
  { key: 'paymentDeductionItem', label: '지급공제항목', width: 85 },
  { key: 'remarks', label: '비고', width: 100 },
  { key: 'directReflectionYn', label: '해당사원직접반영', width: 105 },
  { key: 'contributionReflectionYn', label: '분담금반영여부', width: 95 },
  { key: 'incentiveYn', label: '시책여부', width: 60 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'partnerCompany', label: '보험사', width: 85 },
  { key: 'headquartersName', label: '사업단', width: 85 },
  { key: 'branchName', label: '본부', width: 85 },
  { key: 'subBranchName', label: '지점', width: 85 },
  { key: 'centerName', label: '센터(팀)', width: 85 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'registerEmployee', label: '등록사원', width: 70 },
  { key: 'workDate', label: '작업일', width: 80 },
];

export default function IncomePayment() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [rangeStartMonth, setRangeStartMonth] = useState('');
  const [rangeEndMonth, setRangeEndMonth] = useState('');

  const handleSearch = () => {
    // TODO: connect to commission exception API when available
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={setInsurerType} options={INSURER_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="구간조회년월" value={rangeStartMonth} onChange={setRangeStartMonth} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={rangeEndMonth} onChange={setRangeEndMonth} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="예외처리[수입_지급]" totalCount={totalCount} />
    </div>
  );
}
