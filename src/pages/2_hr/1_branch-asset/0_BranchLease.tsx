
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'leaseStartDate', label: '임차시작일', width: 100 },
  { key: 'leaseEndDate', label: '임차종료일', width: 100 },
  { key: 'leaseFee', label: '임차료', width: 100 },
  { key: 'deposit', label: '보증금', width: 100 },
  { key: 'maintenanceFee', label: '관리비', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function BranchLease() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="지점임차관리" totalCount={0} />
    </div>
  );
}
