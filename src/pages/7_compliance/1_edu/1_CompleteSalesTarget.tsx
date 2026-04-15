
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { EDUCATION_TYPE_OPTIONS, COMPLETION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '사원코드' },
  { key: 'educationCourseName', label: '사원명' },
  { key: 'education', label: '사업단' },
  { key: 'education2', label: '지점' },
  { key: 'educationType', label: '교육종류' },
  { key: 'education3', label: '대상여부' },
  { key: 'education4', label: '이수여부' },
  { key: 'remarks', label: '이수일' },
];

export default function CompleteSalesTarget() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [educationType, setEducationType] = useState('');
  const [completionStatus, setCompletionStatus] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getCourses({
        educationType: educationType || undefined,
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
  }, [page, educationType]);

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
          <OrgFilter />
          <SelectFilter label="교육종류" options={EDUCATION_TYPE_OPTIONS} value={educationType} onChange={setEducationType} />
          <SelectFilter label="이수여부" options={COMPLETION_STATUS_OPTIONS} value={completionStatus} onChange={setCompletionStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="완전판매교육대상자" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
