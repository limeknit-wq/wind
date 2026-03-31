
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'unreturnedBalance', label: '미환수잔액' },
  { key: 'unreturnedTotal', label: '미환수누계' },
  { key: 'recoveryTotal', label: '회수금누계' },
  { key: 'remark', label: '비고' },
];

export default function Unreturned() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="미환수관리" totalCount={0} />
    </div>
  );
}
