
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 120 },
  { key: 'branchCode', label: '지점코드', width: 100 },
  { key: 'mgmtBranchName', label: '관리지점명', width: 150 },
  { key: 'insuranceBranchName', label: '보험사지점명', width: 150 },
];

export default function InsuranceBranchCode() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보험사지점코드 조회" totalCount={0} />
    </div>
  );
}
