
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'department', label: '소속', width: 120 },
  { key: 'position', label: '직급', width: 80 },
  { key: 'joinDate', label: '입사일', width: 100 },
  { key: 'enrollmentType', label: '재적구분', width: 80 },
  { key: 'contact', label: '연락처', width: 120 },
];

export default function EmployeeInfo() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사원정보" totalCount={0} />
    </div>
  );
}
