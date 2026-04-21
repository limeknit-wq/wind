
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'division', label: '사업단' },
  { key: 'headquarters', label: '본부' },
  { key: 'branch', label: '지점' },
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'basicAllowance', label: '기본수당' },
  { key: 'additionalAllowance', label: '추가수당' },
  { key: 'deductionAmount', label: '공제금액' },
  { key: 'paymentAmount', label: '지급액' },
];

export default function AllowanceOrg() {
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
      <DataTable columns={columns} data={[]} title="수당명세서(조직)" totalCount={0} />
    </div>
  );
}
