
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'assocCode', label: '협회코드', width: 100 },
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'registrationDate', label: '등록일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function AssocBranchStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="협회_지점현황" totalCount={0} />
    </div>
  );
}
