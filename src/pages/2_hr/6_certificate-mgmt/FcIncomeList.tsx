
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'incomeType', label: '소득구분', width: 100 },
  { key: 'incomeAmount', label: '소득금액', width: 120 },
  { key: 'reportYear', label: '신고연도', width: 80 },
  { key: 'status', label: '상태', width: 80 },
];

export default function FcIncomeList() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="FC소득신고리스트" totalCount={0} />
    </div>
  );
}
