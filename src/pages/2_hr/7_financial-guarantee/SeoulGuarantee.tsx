
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'guaranteeNo', label: '보증번호', width: 120 },
  { key: 'guaranteeAmount', label: '보증금액', width: 120 },
  { key: 'guaranteeStartDate', label: '보증시작일', width: 100 },
  { key: 'guaranteeEndDate', label: '보증종료일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function SeoulGuarantee() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="서울보증보험관리" totalCount={0} />
    </div>
  );
}
