
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'prevBranch', label: '이동전지점', width: 120 },
  { key: 'newBranch', label: '이동후지점', width: 120 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function Transfer() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보험사소석이동신청" totalCount={0} />
    </div>
  );
}
