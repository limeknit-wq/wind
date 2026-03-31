
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'institutionName', label: '기관명' },
  { key: 'sanctionType', label: '제재종류' },
  { key: 'targetPerson', label: '대상자' },
  { key: 'sanctionReason', label: '제재사유' },
  { key: 'sanctionDate', label: '제재일' },
  { key: 'releaseDate', label: '해제일' },
  { key: 'status', label: '상태' },
];

export default function InstitutionSanction() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="제재기간" />
          <SelectFilter label="기관명" options={[]} />
          <SelectFilter label="제재종류" options={[]} />
          <SelectFilter label="상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="대상자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="기관제재등록관리" totalCount={0} />
    </div>
  );
}
