
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'depositBalance', label: '예치금잔액' },
  { key: 'depositTotal', label: '예치금누계' },
  { key: 'withdrawalTotal', label: '인출누계' },
];

export default function RiskDeposit() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="위험예치준비금(리치)" totalCount={0} />
    </div>
  );
}
