
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { COMPLAINT_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'number', label: '접수번호', width: 80 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 100 },
  { key: 'complaintTypeMajor', label: '민원유형(대)', width: 110 },
  { key: 'complaintTypeMinor', label: '민원유형(소)', width: 110 },
  { key: 'complaint', label: '민원인', width: 100 },
  { key: 'receptionName', label: '접수처명', width: 120 },
  { key: 'relatedEmployeeCode', label: '관련사원', width: 90 },
  { key: 'content', label: '내용요약', width: 200 },
  { key: 'progressStatus', label: '처리상태', width: 80 },
  { key: 'closingDate', label: '종결일', width: 100 },
];

export default function ComplaintMgmt() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [complaintType, setComplaintType] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [searchComplainant, setSearchComplainant] = useState('');
  const [searchEmployee, setSearchEmployee] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const keyword = searchComplainant || searchEmployee || undefined;
      const res = await complianceApi.getComplaints({
        complaintCategory: complaintType || undefined,
        status: processingStatus || undefined,
        startDate: startDate || undefined,
        endDate: endDate || undefined,
        keyword,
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
  }, [page, orgValues, complaintType, processingStatus, startDate, endDate, searchComplainant, searchEmployee]);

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
          <DateRangeFilter label="접수기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="민원유형" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
          <SelectFilter label="처리상태" options={PROCESSING_STATUS_OPTIONS} value={processingStatus} onChange={setProcessingStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="민원인" value={searchComplainant} onChange={setSearchComplainant} />
          <SearchInput placeholder="사원명" value={searchEmployee} onChange={setSearchEmployee} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="민원관리" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
