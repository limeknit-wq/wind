
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'debit', label: '차변' },
  { key: 'credit', label: '대변' },
  { key: 'balance', label: '잔액' },
  { key: 'remark', label: '비고' },
];

export default function RiskDepositBalance() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="위험예치준비금대차(리치)" totalCount={0} />
    </div>
  );
}
