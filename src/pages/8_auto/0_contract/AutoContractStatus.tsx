import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'division', label: '구분' },
  { key: 'contractDate', label: '계약일자' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'insuranceType', label: '보험종목' },
  { key: 'insured', label: '피보험자' },
  { key: 'contractor', label: '계약자' },
  { key: 'vehicleNo', label: '차량번호' },
  { key: 'premium', label: '보험료' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'status', label: '상태' },
];

export default function AutoContractStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="계약기간" />
          <SelectFilter label="보험사" options={[]} />
          <SelectFilter label="상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" />
          <SearchInput placeholder="피보험자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="자동차 계약현황" totalCount={0} />
    </div>
  );
}
