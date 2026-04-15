
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'accyyyy', label: '발행일' },
  { key: 'cdBranch', label: '공급자' },
  { key: 'cdRegion', label: '공급받는자' },
  { key: 'mnappM01', label: '공급가액' },
  { key: 'premM01', label: '세액' },
  { key: 'mojiM01', label: '합계' },
  { key: 'cdDivision', label: '상태' },
];

export default function TaxInvoice() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    if (!baseMonth) return;
    accountingApi.getYearBizResult({ accyyyy: baseMonth }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? []);
      setTotalCount(result.totalElements ?? 0);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="전자(세금)계산서" totalCount={totalCount} />
    </div>
  );
}
