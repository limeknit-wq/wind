
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { COURSE_STATUS_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드' },
  { key: 'educationCourseSerialNumber', label: '사원명' },
  { key: 'completionFileName', label: '사업단' },
  { key: 'completionFilePath', label: '지점' },
  { key: 'serialNumber', label: '교육과정' },
  { key: 'trainingCompletedYn', label: '이수시간' },
  { key: 'registerDate', label: '이수일' },
  { key: 'trainingCompletedYn', label: '상태' },
];

export default function CourseCompletion() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [courseStatus, setCourseStatus] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getCompletionStatus({
        trainingCompletedYn: processingStatus || undefined,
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
  }, [page, processingStatus]);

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
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="교육과정" options={COURSE_STATUS_OPTIONS} value={courseStatus} onChange={setCourseStatus} />
          <SelectFilter label="상태" options={PROCESSING_STATUS_OPTIONS} value={processingStatus} onChange={setProcessingStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="교육과정이수현황" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
