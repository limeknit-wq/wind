import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'division', label: '구분' },
  { key: 'processDate', label: '처리일' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'amount', label: '금액' },
  { key: 'status', label: '상태' },
];

export default function PaymentEndorsement() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="처리기간" />
          <SelectFilter label="보험사" options={[]} />
          <SelectFilter label="구분" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="수납,배서현황" totalCount={0} />
    </div>
  );
}
