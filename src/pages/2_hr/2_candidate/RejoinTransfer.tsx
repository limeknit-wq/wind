
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'requestType', label: '신청종류', width: 100 },
  { key: 'prevDept', label: '전소속', width: 120 },
  { key: 'newDept', label: '신소속', width: 120 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function RejoinTransfer() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="재입사(전출입)신청" totalCount={0} />
    </div>
  );
}
