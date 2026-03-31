
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'headquarters', label: '본부', width: 100 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'centerTeam', label: '센터(팀)', width: 100 },
  { key: 'team', label: '팀', width: 80 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'position', label: '직급', width: 80 },
  { key: 'enrollmentType', label: '재적구분', width: 80 },
  { key: 'joinDate', label: '입사일', width: 100 },
  { key: 'appointmentDate', label: '위촉일', width: 100 },
];

export default function OrgStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="조직현황" totalCount={0} />
    </div>
  );
}
