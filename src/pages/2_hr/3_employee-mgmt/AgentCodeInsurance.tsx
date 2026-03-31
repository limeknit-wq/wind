
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'appointmentDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
];

export default function AgentCodeInsurance() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사용인코드(보험사)" totalCount={0} />
    </div>
  );
}
