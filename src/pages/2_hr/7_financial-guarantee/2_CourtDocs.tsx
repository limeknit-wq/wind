
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'documentType', label: '서류종류', width: 120 },
  { key: 'receiptDate', label: '접수일', width: 100 },
  { key: 'processDate', label: '처리일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function CourtDocs() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="법원서류관리" totalCount={0} />
    </div>
  );
}
