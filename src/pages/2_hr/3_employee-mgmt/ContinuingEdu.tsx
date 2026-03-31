
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'eduType', label: '교육종류', width: 100 },
  { key: 'completedHours', label: '이수시간', width: 80 },
  { key: 'completionDate', label: '이수일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function ContinuingEdu() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보수교육관리" totalCount={0} />
    </div>
  );
}
