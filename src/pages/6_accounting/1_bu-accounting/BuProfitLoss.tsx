
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'division', label: '사업단' },
  { key: 'incomeTotal', label: '수입합계' },
  { key: 'expenseTotal', label: '지출합계' },
  { key: 'profitLoss', label: '손익' },
  { key: 'remark', label: '비고' },
];

export default function BuProfitLoss() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="기준년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사업단손익관리" totalCount={0} />
    </div>
  );
}
