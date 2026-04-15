
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드' },
  { key: 'caseNumber', label: '사원명' },
  { key: 'baseMonth', label: '사업단' },
  { key: 'seizureType', label: '보류사유' },
  { key: 'receptionDate', label: '보류일' },
  { key: 'releaseDate', label: '해제일' },
  { key: 'seizureStatus', label: '상태' },
];

export default function HoldPerson() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getHoldPersons({ baseMonth: performanceMonth || undefined }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? []);
      setTotalCount(result.totalElements ?? 0);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보류자관리" totalCount={totalCount} />
    </div>
  );
}
