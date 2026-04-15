
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'branchCode', label: '사업단' },
  { key: 'colUnnamed3', label: '수입합계' },
  { key: 'payment', label: '지출합계' },
  { key: 'colUnnamed4', label: '손익' },
  { key: 'remarks', label: '비고' },
];

export default function BuProfitLoss() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    if (!baseMonth) return;
    accountingApi.getProfitLoss({ performanceMonth: baseMonth }).then((res) => {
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
      <DataTable columns={columns} data={data} title="사업단손익관리" totalCount={totalCount} />
    </div>
  );
}
