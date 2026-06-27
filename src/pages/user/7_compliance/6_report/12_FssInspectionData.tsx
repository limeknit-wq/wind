import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { MonthFilter, SelectFilter, SearchInput } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'dataName', label: '자료명', width: 220 },
  { key: 'category', label: '항목', width: 140 },
  { key: 'baseDate', label: '기준일', width: 100, align: 'center' as const },
  { key: 'submitStatus', label: '제출상태', width: 90, align: 'center' as const },
  { key: 'submitDate', label: '제출일', width: 100, align: 'center' as const },
  { key: 'manager', label: '담당자', width: 90 },
  { key: 'remarks', label: '비고', width: 200 },
];

const SUBMIT_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '준비중', value: 'preparing' },
  { label: '제출완료', value: 'submitted' },
  { label: '보완요청', value: 'revision' },
];

export default function FssInspectionData() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('');
  const [submitStatus, setSubmitStatus] = useState('');
  const [keyword, setKeyword] = useState('');

  const fetchData = useCallback(async () => {
    try {
      const res = await complianceApi.getFssInspectionData({
        baseMonth: baseMonth ? baseMonth.replace(/-/g, '') : undefined,
        submitStatus: submitStatus || undefined,
        keyword: keyword || undefined,
      });
      const result = res.data as any;
      const list = result?.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [baseMonth, submitStatus, keyword]);

  useEffect(() => { fetchData(); }, [fetchData]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} showQuickButtons />
          <SelectFilter label="제출상태" options={SUBMIT_STATUS_OPTIONS} value={submitStatus} onChange={setSubmitStatus} />
          <SearchInput placeholder="자료명" value={keyword} onChange={setKeyword} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="금감원검사기초자료" totalCount={totalCount} />
    </div>
  );
}
