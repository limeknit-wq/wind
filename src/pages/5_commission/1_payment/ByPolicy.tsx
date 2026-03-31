
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insurerName', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'insured', label: '피보험자' },
  { key: 'productName', label: '상품명' },
  { key: 'incomeCommission', label: '수입수수료' },
  { key: 'paymentCommission', label: '지급수수료' },
  { key: 'reserve', label: '적립금' },
  { key: 'unreturned', label: '미환수' },
  { key: 'settlement', label: '정산액' },
];

export default function ByPolicy() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="지급수수료증번별현황" totalCount={0} />
    </div>
  );
}
