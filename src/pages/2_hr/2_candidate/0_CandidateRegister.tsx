
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'candidateName', label: '후보자명', width: 80 },
  { key: 'residentNo', label: '주민번호', width: 120 },
  { key: 'contact', label: '연락처', width: 120 },
  { key: 'recommender', label: '추천자', width: 80 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function CandidateRegister() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="후보자등록" totalCount={0} />
    </div>
  );
}
