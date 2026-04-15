
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { EDUCATION_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '일련번호', width: 80 },
  { key: 'educationCourseName', label: '교육과정명', width: 200 },
  { key: 'educationType', label: '교육유형', width: 100 },
  { key: 'education', label: '교육대상', width: 80 },
  { key: 'education2', label: '교육시작일', width: 100 },
  { key: 'education3', label: '교육종료일', width: 100 },
  { key: 'education4', label: '교육시간', width: 80 },
  { key: 'education5', label: '교육강사', width: 120 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function CompleteSalesTarget() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [educationType, setEducationType] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [searchKeyword, setSearchKeyword] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getCourses({
        educationType: educationType || undefined,
        startDate: startDate || undefined,
        endDate: endDate || undefined,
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
  }, [page, orgValues, educationType, startDate, endDate, searchKeyword]);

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
          <DateRangeFilter label="교육기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="교육유형" options={EDUCATION_TYPE_OPTIONS} value={educationType} onChange={setEducationType} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="교육과정명 / 강사명" value={searchKeyword} onChange={setSearchKeyword} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="교육과정관리" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
