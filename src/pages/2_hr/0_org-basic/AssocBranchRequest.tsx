
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'requestType', label: '신청종류', width: 100 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'processDate', label: '처리일', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function AssocBranchRequest() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="협회_개설,변경,폐점 신청" totalCount={0} />
    </div>
  );
}
