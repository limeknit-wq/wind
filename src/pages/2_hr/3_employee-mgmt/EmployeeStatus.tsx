
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'headquarters', label: '본부', width: 100 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'centerTeam', label: '센터(팀)', width: 100 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'position', label: '직급', width: 80 },
  { key: 'joinDate', label: '입사일', width: 100 },
  { key: 'enrollmentType', label: '재적구분', width: 80 },
];

export default function EmployeeStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사원현황조회" totalCount={0} />
    </div>
  );
}
