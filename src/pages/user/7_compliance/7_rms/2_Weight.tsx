
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { INDICATOR_GROUP_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'clCode', label: '분류코드' },
  { key: 'subject', label: '지표그룹' },
  { key: 'nmCode', label: '지표명' },
  { key: 'cdCode', label: '코드' },
  { key: 'strRelation1', label: '가중치' },
];

export default function Weight() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [indicatorGroup, setIndicatorGroup] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getRmsWeights({
        page: fetchPage ?? page,
        size: 20,
      });
      const result = res.data as any;
      const content = result?.content ?? [];
      setData(content);
      setTotalCount(result?.totalElements ?? content.length);
      setTotalPages(result?.totalPages ?? 1);
    } catch {
      setData([]);
      setTotalCount(0);
      setTotalPages(0);
    }
  }, [page]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };
  const handleSave = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="지표그룹" options={INDICATOR_GROUP_OPTIONS} value={indicatorGroup} onChange={setIndicatorGroup} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
      </div>
      <BasicTable columns={columns} data={data} title="가중치설정" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
