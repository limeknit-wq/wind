
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'buName', label: '사업단' },
  { key: 'sanctionType', label: '제재종류' },
  { key: 'sanctionReason', label: '제재사유' },
  { key: 'sanctionDate', label: '제재일' },
  { key: 'releaseDate', label: '해제일' },
  { key: 'status', label: '상태' },
];

export default function MegaSanction() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="제재기간" />
          <SelectFilter label="제재종류" options={[]} />
          <SelectFilter label="상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="메가 제재등록관리" totalCount={0} />
    </div>
  );
}
