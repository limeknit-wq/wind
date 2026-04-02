
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'accountSubject', label: '계정과목' },
  { key: 'previousCarryOver', label: '전기이월' },
  { key: 'currentDeposit', label: '당기입금' },
  { key: 'currentWithdrawal', label: '당기출금' },
  { key: 'balance', label: '잔액' },
];

export default function CashReportEtc() {
  const [baseMonth, setBaseMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="시재표(기타)" totalCount={0} />
    </div>
  );
}
