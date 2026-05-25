import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

/* ── 상단: 교육일정 리스트 컬럼 (MegaNet 기준) ── */
const scheduleColumns = [
  { key: 'educationCourseName', label: '교육과정명', width: 200 },
  { key: 'educationType', label: '교육유형', width: 100 },
  { key: 'education', label: '교육대상', width: 100 },
  {
    key: 'educationSchedule',
    label: '교육일정',
    children: [
      { key: 'educationRegistrationDate', label: '교육등록일', width: 110 },
      { key: 'educationStartDate', label: '교육시작일', width: 110 },
      { key: 'educationEndDate', label: '교육종료일', width: 110 },
      { key: 'educationHours', label: '결과제출마감일', width: 120 },
    ],
  },
  { key: 'educationMaterial', label: '교육자료', width: 300 },
  { key: 'educationInstructor', label: '교육강사', width: 100 },
  { key: 'completionStatus', label: '완료현황', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 하단: 사업단/지점 정보 컬럼 (MegaNet 기준) ── */
const branchColumns = [
  { key: 'progressStatus', label: '진행상태', width: 80 },
  { key: 'educationCourseName', label: '교육과정명', width: 200 },
  {
    key: 'branchInfo',
    label: '지점정보',
    children: [
      { key: 'buName', label: '사업단명', width: 120 },
      { key: 'hqName', label: '본부명', width: 120 },
      { key: 'branchName', label: '지점명', width: 120 },
      { key: 'blank', label: '', width: 80 },
    ],
  },
  { key: 'headcount', label: '재적인원(명)', width: 100 },
  { key: 'educationCompletionCount', label: '교육수료인원(명)', width: 120 },
  { key: 'educationCompletionRate', label: '교육이수율(%)', width: 110 },
  {
    key: 'reportGroup',
    label: '교육결과보고서',
    children: [
      { key: 'fileName', label: '파일명', width: 200 },
      { key: 'registration', label: '등록', width: 80 },
    ],
  },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'hqApprovalDate', label: '본사승인일', width: 110 },
];

export default function CourseCompletion() {
  /* ── 필터 상태 ── */
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-06-30');
  const [courseKeyword, setCourseKeyword] = useState('');

  /* ── 상단 교육일정 리스트 ── */
  const [schedules, setSchedules] = useState<any[]>([]);
  const [scheduleTotalCount, setScheduleTotalCount] = useState(0);
  const [schedulePage, setSchedulePage] = useState(0);
  const [scheduleTotalPages, setScheduleTotalPages] = useState(0);
  const [selectedCourseId, setSelectedCourseId] = useState<number | null>(null);

  /* ── 하단 사업단/지점 정보 ── */
  const [branches, setBranches] = useState<any[]>([]);
  const [branchTotalCount, setBranchTotalCount] = useState(0);
  const [branchPage, setBranchPage] = useState(0);
  const [branchTotalPages, setBranchTotalPages] = useState(0);

  const fetchSchedules = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getCourses({
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          educationCourseName: courseKeyword || undefined,
          page: fetchPage ?? schedulePage,
          size: 20,
        });
        const result = res.data as any;
        const content = result?.content ?? [];
        setSchedules(content);
        setScheduleTotalCount(result?.totalElements ?? content.length);
        setScheduleTotalPages(result?.totalPages ?? 1);
      } catch {
        setSchedules([]);
        setScheduleTotalCount(0);
        setScheduleTotalPages(0);
      }
    },
    [startDate, endDate, courseKeyword, schedulePage],
  );

  const fetchBranches = useCallback(
    async (courseId: number, fetchPage?: number) => {
      try {
        const res = await complianceApi.getCompletionStatus({
          storeCode: getStoreCode(orgValues),
          educationCourseSerialNumber: courseId,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          page: fetchPage ?? branchPage,
          size: 100,
        });
        const result = res.data as any;
        const content = result?.content ?? [];
        setBranches(content);
        setBranchTotalCount(result?.totalElements ?? content.length);
        setBranchTotalPages(result?.totalPages ?? 1);
      } catch {
        setBranches([]);
        setBranchTotalCount(0);
        setBranchTotalPages(0);
      }
    },
    [orgValues, startDate, endDate, branchPage],
  );

  const handleSearch = () => {
    setSchedulePage(0);
    setBranchPage(0);
    setSelectedCourseId(null);
    setBranches([]);
    setBranchTotalCount(0);
    fetchSchedules(0);
  };

  const handleRowClick = (row: any) => {
    const courseId = row.masterSerialNumber;
    setSelectedCourseId(courseId);
    setBranchPage(0);
    fetchBranches(courseId, 0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="교육등록일"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <TextFilter label="교육과정" value={courseKeyword} onChange={setCourseKeyword} placeholder="교육과정명" />
        </FilterRow>
      </FilterArea>

      {/* ── 상단: 교육일정 리스트 ── */}
      <BasicTable
        columns={scheduleColumns}
        data={schedules}
        title="교육일정 리스트"
        totalCount={scheduleTotalCount}
        currentPage={schedulePage}
        totalPages={scheduleTotalPages}
        onPageChange={(p: number) => {
          setSchedulePage(p);
          fetchSchedules(p);
        }}
        onRowClick={handleRowClick}
        selectedRowIndex={schedules.findIndex((s) => s.masterSerialNumber === selectedCourseId)}
      />

      {/* ── 하단: 사업단/지점 정보 ── */}
      <BasicTable
        columns={branchColumns}
        data={branches}
        title="사업단/지점 정보"
        totalCount={branchTotalCount}
        currentPage={branchPage}
        totalPages={branchTotalPages}
        onPageChange={(p: number) => {
          setBranchPage(p);
          if (selectedCourseId) fetchBranches(selectedCourseId, p);
        }}
      />
    </div>
  );
}
