import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, DateRangeFilter, TextFilter } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { EDUCATION_TYPE_OPTIONS } from '../../../../constants/options';

/* ── 상단 교육현황 조회표 컬럼 ── */
const summaryColumns = [
  { key: 'educationType', label: '교육형태', width: 100 },
  { key: 'education2', label: '교육일시', width: 120 },
  { key: 'educationCourseName', label: '교육과정명', width: 200 },
  {
    key: 'attendance',
    label: '교육참석인원',
    children: [
      { key: 'attendAll', label: '전체', width: 60 },
      { key: 'attendComplete', label: '이수', width: 60 },
      { key: 'attendIncomplete', label: '미이수', width: 60 },
    ],
  },
  {
    key: 'completionGroup',
    label: '교육이수현황',
    children: [
      { key: 'completeCount', label: '이수', width: 60 },
      { key: 'incompleteCount', label: '미이수', width: 60 },
      { key: 'exemptCount', label: '면제', width: 60 },
    ],
  },
  { key: 'education5', label: '교육강사', width: 100 },
  { key: 'remarks', label: '비고', width: 120 },
];

/* ── 하단 교육기관별 목록 컬럼 ── */
const detailColumns = [
  { key: 'serialNumber', label: '번호', width: 60 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'educationType', label: '교육형태', width: 100 },
  { key: 'educationCourseName', label: '교육과정명', width: 200 },
  { key: 'education2', label: '교육일시', width: 120 },
  { key: 'trainingCompletedYn', label: '이수여부', width: 80 },
  { key: 'completionFileName', label: '이수확인파일', width: 150 },
];

export default function CourseCompletion() {
  /* ── 필터 상태 ── */
  const [educationType, setEducationType] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [courseTitle, setCourseTitle] = useState('');
  const [completionMin, setCompletionMin] = useState('');

  /* ── 상단 교육현황 조회표 ── */
  const [courses, setCourses] = useState<any[]>([]);
  const [courseTotalCount, setCourseTotalCount] = useState(0);
  const [coursePage, setCoursePage] = useState(0);
  const [courseTotalPages, setCourseTotalPages] = useState(0);

  /* ── 하단 교육기관별 목록 ── */
  const [completions, setCompletions] = useState<any[]>([]);
  const [completionTotalCount, setCompletionTotalCount] = useState(0);
  const [completionPage, setCompletionPage] = useState(0);
  const [completionTotalPages, setCompletionTotalPages] = useState(0);

  /* ── 탭 상태 ── */
  const [activeTab, setActiveTab] = useState('attendance');

  const fetchCourses = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getCourses({
          educationType: educationType || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          keyword: courseTitle || undefined,
          page: fetchPage ?? coursePage,
          size: 20,
        });
        const result = res.data as any;
        const content = result?.content ?? [];
        setCourses(content);
        setCourseTotalCount(result?.totalElements ?? content.length);
        setCourseTotalPages(result?.totalPages ?? 1);
      } catch {
        setCourses([]);
        setCourseTotalCount(0);
        setCourseTotalPages(0);
      }
    },
    [educationType, startDate, endDate, courseTitle, coursePage],
  );

  const fetchCompletions = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getCompletionStatus({
          page: fetchPage ?? completionPage,
          size: 20,
        });
        const result = res.data as any;
        const content = result?.content ?? [];
        setCompletions(content);
        setCompletionTotalCount(result?.totalElements ?? content.length);
        setCompletionTotalPages(result?.totalPages ?? 1);
      } catch {
        setCompletions([]);
        setCompletionTotalCount(0);
        setCompletionTotalPages(0);
      }
    },
    [completionPage],
  );

  const handleSearch = () => {
    setCoursePage(0);
    setCompletionPage(0);
    fetchCourses(0);
    fetchCompletions(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter
            label="구분"
            options={EDUCATION_TYPE_OPTIONS}
            value={educationType}
            onChange={setEducationType}
          />
          <DateRangeFilter
            label="기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <TextFilter label="교육제목" value={courseTitle} onChange={setCourseTitle} placeholder="교육과정명" />
        </FilterRow>
        <FilterRow>
          <TextFilter label="교육수료 기준" value={completionMin} onChange={setCompletionMin} type="number" width={60} min={0} />
          <span className="filter-label">건 이상</span>
        </FilterRow>
      </FilterArea>

      {/* ── 상단 교육현황 조회표 ── */}
      <div className="toggle-tabs mt-2">
        <button className={`btn btn-sm${activeTab === 'attendance' ? ' btn-primary' : ''}`} onClick={() => setActiveTab('attendance')}>
          교육참석현황
        </button>
        <button className={`btn btn-sm${activeTab === 'completion' ? ' btn-primary' : ''}`} onClick={() => setActiveTab('completion')}>
          교육이수현황
        </button>
        <button className={`btn btn-sm${activeTab === 'incomplete' ? ' btn-primary' : ''}`} onClick={() => setActiveTab('incomplete')}>
          미이수현황
        </button>
        <button className={`btn btn-sm${activeTab === 'all' ? ' btn-primary' : ''}`} onClick={() => setActiveTab('all')}>
          교육참석/미이수/면제현황
        </button>
      </div>

      <DataTable
        columns={summaryColumns}
        data={courses}
        title="교육현황 조회표"
        totalCount={courseTotalCount}
        currentPage={coursePage}
        totalPages={courseTotalPages}
        onPageChange={(p: number) => {
          setCoursePage(p);
          fetchCourses(p);
        }}
      />

      {/* ── 하단 교육기관별 목록 ── */}
      <DataTable
        columns={detailColumns}
        data={completions}
        title="교육기관별 목록"
        totalCount={completionTotalCount}
        currentPage={completionPage}
        totalPages={completionTotalPages}
        onPageChange={(p: number) => {
          setCompletionPage(p);
          fetchCompletions(p);
        }}
      />
    </div>
  );
}
