
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'processDate', label: '처리일', width: 100 },
];

export default function AppointmentMgmt() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="위촉신청관리(사업단 본사)" totalCount={0} />
    </div>
  );
}
