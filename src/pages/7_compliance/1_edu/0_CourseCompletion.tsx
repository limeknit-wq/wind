
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { COMPLETION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'educationCourseSerialNumber', label: '교육과정번호', width: 110 },
  { key: 'serialNumber', label: '일련번호', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'trainingCompletedYn', label: '이수여부', width: 80 },
  { key: 'completionFileName', label: '이수확인파일', width: 150 },
  { key: 'registerDate', label: '등록일자', width: 120 },
];

export default function CourseCompletion() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [completionStatus, setCompletionStatus] = useState('');
  const [searchKeyword, setSearchKeyword] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getCompletionStatus({
        trainingCompletedYn: completionStatus || undefined,
        keyword: searchKeyword || undefined,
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
  }, [page, orgValues, completionStatus, searchKeyword]);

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
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="이수여부" options={COMPLETION_STATUS_OPTIONS} value={completionStatus} onChange={setCompletionStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원코드 / 사원명" value={searchKeyword} onChange={setSearchKeyword} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="교육과정이수현황" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
