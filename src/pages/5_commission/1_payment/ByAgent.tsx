
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'agentCode', label: '사원코드' },
  { key: 'agentName', label: '사원명' },
  { key: 'insurerName', label: '보험사' },
  { key: 'incomeCommission', label: '수입수수료' },
  { key: 'paymentCommission', label: '지급수수료' },
  { key: 'reserve', label: '적립금' },
  { key: 'unreturned', label: '미환수' },
  { key: 'settlement', label: '정산액' },
];

export default function ByAgent() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="지급수수료설계사별현황" totalCount={0} />
    </div>
  );
}
