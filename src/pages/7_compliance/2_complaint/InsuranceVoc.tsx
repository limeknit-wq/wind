
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'receiptNo', label: '접수번호' },
  { key: 'receiptDate', label: '접수일' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'complaintType', label: '민원유형' },
  { key: 'complainant', label: '민원인' },
  { key: 'empName', label: '사원명' },
  { key: 'summary', label: '내용요약' },
  { key: 'processStatus', label: '처리상태' },
  { key: 'processDate', label: '처리일' },
];

export default function InsuranceVoc() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="접수기간" />
          <SelectFilter label="보험사" options={[]} />
          <SelectFilter label="민원유형" options={[]} />
          <SelectFilter label="처리상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="민원인" />
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보험사 민원(VOC)" totalCount={0} />
    </div>
  );
}
