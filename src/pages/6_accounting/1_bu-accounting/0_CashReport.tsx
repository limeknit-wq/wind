
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'excelDeptnm', label: '계정과목' },
  { key: 'deductF01', label: '전기이월' },
  { key: 'deductF02', label: '당기입금' },
  { key: 'deductF03', label: '당기출금' },
  { key: 'deductF04', label: '잔액' },
];

export default function CashReport() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    if (!baseMonth) return;
    accountingApi.getBranchDeduct({ accyymm: baseMonth }).then((res) => {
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
      <DataTable columns={columns} data={data} title="시재표" totalCount={totalCount} />
    </div>
  );
}
