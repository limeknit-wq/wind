
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { HR_CAUTION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'cautionReason', label: '유의사유' },
  { key: 'registerDate', label: '등록일' },
  { key: 'releaseDate', label: '해제일' },
  { key: 'status', label: '상태' },
];

export default function HrCautionPerson() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="등록기간" />
          <SelectFilter label="상태" options={HR_CAUTION_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="인사유의자관리" totalCount={0} />
    </div>
  );
}
