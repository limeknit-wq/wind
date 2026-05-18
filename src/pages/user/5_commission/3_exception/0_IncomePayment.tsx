
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, MonthFilter, RadioFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

const INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

const columns = [
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'category', label: '구분', width: 50 },
  { key: 'exceptionType', label: '예외구분', width: 65 },
  { key: 'employeeCode', label: '사원코드', width: 85 },
  { key: 'amount', label: '지급액', width: 80, align: 'right' as const },
  { key: 'deductionAmount', label: '공제액', width: 80, align: 'right' as const },
  { key: 'paymentDeductionItem', label: '지급공제항목', width: 85 },
  { key: 'insuranceCompanyName', label: '보험사', width: 85 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'registrationCategory', label: '등록구분', width: 70 },
  { key: 'remarks', label: '비고', width: 120 },
  { key: 'serialNumber', label: '일련번호', width: 80 },
];

export default function IncomePayment() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [rangeStartMonth, setRangeStartMonth] = useState('');
  const [rangeEndMonth, setRangeEndMonth] = useState('');

  const handleSearch = () => {
    commissionApi.getException({
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      storeCode: getStoreCode(orgValues) || undefined,
    }).then((res) => {
      const raw = res.data as any;
      const items = raw?.content ?? raw ?? [];
      const list = Array.isArray(items) ? items : [];
      setData(list);
      setTotalCount(raw?.totalElements ?? list.length);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '예외처리_수입_지급')}
        onExcelDownload={() => exportToExcel(data, columns, '예외처리_수입_지급')}
      >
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
