import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'quoteNo', label: '견적번호' },
  { key: 'writeDate', label: '작성일' },
  { key: 'contractor', label: '계약자' },
  { key: 'vehicleNo', label: '차량번호' },
  { key: 'insuranceCompany1', label: '보험사1' },
  { key: 'premium1', label: '보험료1' },
  { key: 'insuranceCompany2', label: '보험사2' },
  { key: 'premium2', label: '보험료2' },
  { key: 'insuranceCompany3', label: '보험사3' },
  { key: 'premium3', label: '보험료3' },
];

export default function CompareStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="작성기간" />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" />
          <SearchInput placeholder="차량번호" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="비교견적 현황" totalCount={0} />
    </div>
  );
}
