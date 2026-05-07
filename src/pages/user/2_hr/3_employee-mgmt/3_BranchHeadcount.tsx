import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  {
    key: 'affiliation', label: '소속', children: [
      { key: 'businessUnitName', label: '사업단', width: 120 },
      { key: 'headquartersName', label: '본부', width: 120 },
      { key: 'branchName', label: '지점', width: 120 },
    ],
  },
  {
    key: 'headcount', label: '재적인원', children: [
      { key: 'currentMonth', label: '당월', width: 80, align: 'right' as const },
      { key: 'previousMonth', label: '전월', width: 80, align: 'right' as const },
      { key: 'twoMonthsAgo', label: '전전월', width: 80, align: 'right' as const },
    ],
  },
  {
    key: 'byPosition', label: '재적대상(직책별)', children: [
      { key: 'buHead', label: '사업단장', width: 80, align: 'right' as const },
      { key: 'hqHead', label: '본부장', width: 80, align: 'right' as const },
      { key: 'branchHead', label: '지점장', width: 80, align: 'right' as const },
      { key: 'fc', label: 'FC', width: 80, align: 'right' as const },
      { key: 'officeWorker', label: '내근', width: 80, align: 'right' as const },
    ],
  },
];

/** 조회기준 → 표시할 최대 rowLevel */
const LEVEL_MAP: Record<string, number> = { '사업단': 1, '본부': 2, '지점': 3 };

export default function BranchHeadcount() {
  const [rawData, setRawData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [searchLevel, setSearchLevel] = useState('사업단');

  const fetchData = () => {
    const storeCode = getStoreCode(orgValues);
    if (!storeCode || !baseMonth) return;

    const baseMonthParam = baseMonth.replace(/-/g, '').substring(0, 6);

    hrApi.getBranchEnrollment({
      baseMonth: baseMonthParam,
      storeCode,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setRawData(Array.isArray(items) ? items : []);
    });
  };

  // 조회기준에 따라 rowLevel 필터링
  const filteredData = useMemo(() => {
    const maxLevel = LEVEL_MAP[searchLevel] ?? 1;
    return rawData.filter((row) => (row.rowLevel ?? 0) <= maxLevel);
  }, [rawData, searchLevel]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
          <RadioFilter label="조회기준" value={searchLevel} onChange={setSearchLevel} options={['사업단', '본부', '지점']} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={filteredData} title="점포별 재적현황 리스트" totalCount={filteredData.length} />
    </div>
  );
}
