import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { SANCTION_TYPE_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'baseMonth', label: '기준월', width: 90, align: 'center' as const },
  { key: 'sanctionCategory', label: '제재종류', width: 120 },
  { key: 'count', label: '건수', width: 80, align: 'right' as const },
  { key: 'targetCount', label: '대상자수', width: 90, align: 'right' as const },
  { key: 'prevDiff', label: '전월대비', width: 90, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 200 },
];

export default function SanctionStats() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [sanctionType, setSanctionType] = useState('');

  const fetchData = useCallback(async () => {
    try {
      const res = await complianceApi.getSanctionStats({ sanctionCategory: sanctionType || undefined });
      const result = res.data as any;
      const list = result?.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [sanctionType]);

  useEffect(() => { fetchData(); }, [fetchData]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <DateRangeFilter label="제재기간" />
          <SelectFilter label="제재종류" options={SANCTION_TYPE_OPTIONS} value={sanctionType} onChange={setSanctionType} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="제재조치통계" totalCount={totalCount} />
    </div>
  );
}
