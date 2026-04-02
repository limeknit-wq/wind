
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'branchName', label: '지점' },
  { key: 'lifeCount', label: '생보건수' },
  { key: 'nonLifeCount', label: '손보건수' },
  { key: 'totalCount', label: '합계건수' },
  { key: 'premiumTotal', label: '보험료합계' },
];

export default function AssocBranchPerformance() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="(협회등록)지점별 실적" totalCount={0} />
    </div>
  );
}
