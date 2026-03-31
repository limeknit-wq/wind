
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'division', label: '사업단' },
  { key: 'holdReason', label: '보류사유' },
  { key: 'holdDate', label: '보류일' },
  { key: 'releaseDate', label: '해제일' },
  { key: 'status', label: '상태' },
];

export default function HoldPerson() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보류자관리" totalCount={0} />
    </div>
  );
}
