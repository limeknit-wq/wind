import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'expiryDate', label: '만기일' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'insured', label: '피보험자' },
  { key: 'vehicleNo', label: '차량번호' },
  { key: 'premium', label: '보험료' },
  { key: 'status', label: '상태' },
];

export default function ExpiryList() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="만기기간" />
          <SelectFilter label="보험사" options={[]} />
          <SelectFilter label="상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="만기리스트" totalCount={0} />
    </div>
  );
}
