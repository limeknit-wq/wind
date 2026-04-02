
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'department', label: '소속', width: 120 },
  { key: 'resignationReason', label: '퇴사사유', width: 150 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'resignationDate', label: '퇴사일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function ResignationMgmt() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="퇴사신청관리" totalCount={0} />
    </div>
  );
}
