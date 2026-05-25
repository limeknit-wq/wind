
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { SANCTION_INSTITUTION_OPTIONS, SANCTION_TYPE_OPTIONS, SANCTION_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '일련번호' },
  { key: 'colUnnamed', label: '기관명' },
  { key: 'sanctionCategory', label: '제재종류' },
  { key: 'classification', label: '분류' },
  { key: 'detail', label: '상세' },
  { key: 'relatedEmployeeCode', label: '대상자' },
  { key: 'receptionDate', label: '제재일' },
  { key: 'sanctionDetailType', label: '제재유형상세' },
  { key: 'remarks', label: '비고' },
];

export default function InstitutionSanction() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [institution, setInstitution] = useState('');
  const [sanctionType, setSanctionType] = useState('');
  const [sanctionStatus, setSanctionStatus] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getSanctions({
        sanctionCategory: sanctionType || undefined,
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
  }, [page, sanctionType]);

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
          <DateRangeFilter label="제재기간" />
          <SelectFilter label="기관명" options={SANCTION_INSTITUTION_OPTIONS} value={institution} onChange={setInstitution} />
          <SelectFilter label="제재종류" options={SANCTION_TYPE_OPTIONS} value={sanctionType} onChange={setSanctionType} />
          <SelectFilter label="상태" options={SANCTION_STATUS_OPTIONS} value={sanctionStatus} onChange={setSanctionStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="대상자" />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="기관제재등록관리" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
