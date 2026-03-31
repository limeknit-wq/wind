
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, CheckboxFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'itemName', label: '항목명' },
  { key: 'amount', label: '금액' },
];

export default function TransferFundStatement() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
          <CheckboxFilter label="지급제외" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="이전자금명세서" totalCount={0} />
    </div>
  );
}
