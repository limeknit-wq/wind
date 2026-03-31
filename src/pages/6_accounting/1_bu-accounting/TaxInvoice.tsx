
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'issueDate', label: '발행일' },
  { key: 'supplier', label: '공급자' },
  { key: 'receiver', label: '공급받는자' },
  { key: 'supplyAmount', label: '공급가액' },
  { key: 'taxAmount', label: '세액' },
  { key: 'total', label: '합계' },
  { key: 'status', label: '상태' },
];

export default function TaxInvoice() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="기준년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="전자(세금)계산서" totalCount={0} />
    </div>
  );
}
