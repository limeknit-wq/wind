
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 120 },
  { key: 'branchCode', label: '지점코드', width: 100 },
  { key: 'mgmtBranchName', label: '관리지점명', width: 150 },
  { key: 'insuranceBranchName', label: '보험사지점명', width: 150 },
  { key: 'branchHead', label: '지점장', width: 100 },
];

export default function InsuranceBranchCodeHq() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보험사지점코드관리(본사)" totalCount={0} />
    </div>
  );
}
