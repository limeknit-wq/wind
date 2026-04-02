
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'guaranteeType', label: '보증종류', width: 100 },
  { key: 'guaranteeNo', label: '보증번호', width: 120 },
  { key: 'guaranteeAmount', label: '보증금액', width: 120 },
  { key: 'changeDate', label: '변경일', width: 100 },
  { key: 'changeContent', label: '변경내용', width: 150 },
];

export default function GuaranteeHistory() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="재정보증이력조회" totalCount={0} />
    </div>
  );
}
