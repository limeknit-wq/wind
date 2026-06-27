import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { MonthFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'indicatorName', label: '감시지표', width: 200 },
  { key: 'baseValue', label: '기준값', width: 100, align: 'right' as const },
  { key: 'actualValue', label: '실적값', width: 100, align: 'right' as const },
  { key: 'gap', label: '편차', width: 90, align: 'right' as const },
  { key: 'riskLevel', label: '위험도', width: 80, align: 'center' as const },
  { key: 'judgment', label: '판정', width: 80, align: 'center' as const },
  { key: 'remarks', label: '비고', width: 200 },
];

const RISK_LEVEL_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '정상', value: 'normal' },
  { label: '주의', value: 'warn' },
  { label: '위험', value: 'risk' },
];

export default function RiskMonitoringIndicator() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('');
  const [riskLevel, setRiskLevel] = useState('');

  const fetchData = useCallback(async () => {
    try {
      const res = await complianceApi.getRiskMonitoringIndicators({
        baseMonth: baseMonth ? baseMonth.replace(/-/g, '') : undefined,
        riskLevel: riskLevel || undefined,
      });
      const result = res.data as any;
      const list = result?.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [baseMonth, riskLevel]);

  useEffect(() => { fetchData(); }, [fetchData]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} showQuickButtons />
          <SelectFilter label="위험도" options={RISK_LEVEL_OPTIONS} value={riskLevel} onChange={setRiskLevel} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="리스크감시지표" totalCount={totalCount} />
    </div>
  );
}
