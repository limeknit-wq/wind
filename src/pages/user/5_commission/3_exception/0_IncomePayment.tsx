
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'category', label: '구분' },
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'insurerName', label: '보험사' },
  { key: 'amount', label: '금액' },
  { key: 'reason', label: '사유' },
  { key: 'processDate', label: '처리일' },
  { key: 'status', label: '상태' },
];

export default function IncomePayment() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="예외처리[수입_지급]" totalCount={0} />
    </div>
  );
}
