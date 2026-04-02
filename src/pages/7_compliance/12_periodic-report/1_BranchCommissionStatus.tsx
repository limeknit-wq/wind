
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'branchName', label: '지점' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'incomeCommission', label: '수입수수료' },
  { key: 'paymentCommission', label: '지급수수료' },
  { key: 'difference', label: '차액' },
];

export default function BranchCommissionStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="지점 보험사별수수료현황" totalCount={0} />
    </div>
  );
}
