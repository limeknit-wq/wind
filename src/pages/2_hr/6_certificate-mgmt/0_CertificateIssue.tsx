
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'certificateType', label: '증명서종류', width: 120 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'issueDate', label: '발급일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function CertificateIssue() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="증명서발급관리" totalCount={0} />
    </div>
  );
}
