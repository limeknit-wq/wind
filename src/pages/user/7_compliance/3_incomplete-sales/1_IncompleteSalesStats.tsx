
import { useState, useEffect, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'accyymm', label: '기준월', width: 80 },
  { key: 'cdBranch', label: '사업단코드', width: 100 },
  { key: 'nmBranch', label: '사업단명', width: 120 },
  { key: 'lifeQuallity', label: '생보품질', width: 80 },
  { key: 'lifeComplain', label: '생보민원', width: 80 },
  { key: 'lifeNullity', label: '생보무효', width: 80 },
  { key: 'lifeRetract', label: '생보철회', width: 80 },
  { key: 'fireQuallity', label: '손보품질', width: 80 },
  { key: 'fireCompain', label: '손보민원', width: 80 },
  { key: 'fireNullity', label: '손보무효', width: 80 },
  { key: 'fireRetract', label: '손보철회', width: 80 },
];

export default function IncompleteSalesStats() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [accyymm, setAccyymm] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const cdBranch = orgValues[0] || orgValues[1] || orgValues[2] || orgValues[3] || undefined;
      const res = await complianceApi.getImperfectSalesStats({
      storeCode: getStoreCode(orgValues),
        accyymm: accyymm ? accyymm.replace('-', '') : undefined,
        cdBranch,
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
  }, [page, orgValues, accyymm]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="기준월" value={accyymm} onChange={setAccyymm} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="불완전판매통계" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
