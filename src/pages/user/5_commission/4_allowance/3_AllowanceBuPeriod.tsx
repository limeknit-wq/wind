
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'baseMonth', label: '기준년월' },
  { key: 'division', label: '사업단' },
  { key: 'basicAllowanceTotal', label: '기본수당합계' },
  { key: 'additionalAllowanceTotal', label: '추가수당합계' },
  { key: 'deductionTotal', label: '공제합계' },
  { key: 'paymentTotal', label: '지급합계' },
];

export default function AllowanceBuPeriod() {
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
      <DataTable columns={columns} data={[]} title="수당명세서(사업단)_시점별" totalCount={0} />
    </div>
  );
}
