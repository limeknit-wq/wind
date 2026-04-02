
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'requestType', label: '신청종류', width: 100 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'requester', label: '신청자', width: 80 },
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'processDate', label: '처리일', width: 100 },
];

export default function CorpDocsRequest() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="법인서류신청" totalCount={0} />
    </div>
  );
}
