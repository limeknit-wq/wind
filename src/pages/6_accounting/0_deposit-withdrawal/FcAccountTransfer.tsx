
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput, CheckboxFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'performanceDate', label: '업적일자' },
  { key: 'paymentDate', label: '지급일자' },
  { key: 'residentNo', label: '주민번호' },
  { key: 'bankCode', label: '은행코드' },
  { key: 'bankName', label: '은행명' },
  { key: 'accountNo', label: '계좌번호' },
  { key: 'accountHolder', label: '예금주' },
  { key: 'preTaxAmount', label: '세전지급액' },
  { key: 'incomeTax', label: '소득세' },
  { key: 'residentTax', label: '주민세' },
  { key: 'amount', label: '금액' },
  { key: 'agentName', label: '사원명' },
  { key: 'agentCode', label: '사원코드' },
  { key: 'enrollmentType', label: '재적구분' },
  { key: 'division', label: '사업단' },
  { key: 'headquarters', label: '본부' },
  { key: 'branch', label: '지점' },
  { key: 'center', label: '센터(팀)' },
  { key: 'holdTarget', label: '보류대상' },
];

export default function FcAccountTransfer() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="지급년월" />
          <SearchInput placeholder="사원" />
        </FilterRow>
        <FilterRow>
          <CheckboxFilter label="퇴직자 제외" />
          <SelectFilter label="보류여부" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="FC계좌이체" totalCount={0} />
    </div>
  );
}
