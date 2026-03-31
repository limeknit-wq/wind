
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insurerName', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'insured', label: '피보험자' },
  { key: 'commissionType', label: '수수료종류' },
  { key: 'commissionAmount', label: '수수료금액' },
  { key: 'paymentRound', label: '납입회차' },
  { key: 'contractDate', label: '계약일자' },
];

export default function ListCollection() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="수수료건별리스트(표준)_수금조직" totalCount={0} />
    </div>
  );
}
