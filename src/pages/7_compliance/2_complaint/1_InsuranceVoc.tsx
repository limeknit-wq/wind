
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS, COMPLAINT_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '일련번호', width: 80 },
  { key: 'receptionDate', label: '접수일', width: 90 },
  { key: 'insuranceCompanyCode', label: '보험사', width: 90 },
  { key: 'complaintCategory', label: '민원구분', width: 90 },
  { key: 'complaintName', label: '민원인', width: 100 },
  { key: 'EmployeeName', label: '수금사원', width: 100 },
  { key: 'EmployeeName2', label: '모집사원', width: 100 },
  { key: 'complaintContent', label: '민원내용', width: 200 },
  { key: 'processingCategory', label: '처리구분', width: 80 },
  { key: 'complaintProcessing_ProcessDate', label: '당사처리일', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
];

export default function InsuranceVoc() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [complaintType, setComplaintType] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [searchComplainant, setSearchComplainant] = useState('');
  const [searchEmployee, setSearchEmployee] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const keyword = searchComplainant || searchEmployee || undefined;
      const res = await complianceApi.getInsuranceCompanyComplaints({
        insuranceCompanyCode: insuranceCompany || undefined,
        complaintCategory: complaintType || undefined,
        processingCategory: processingStatus || undefined,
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
  }, [page, orgValues, insuranceCompany, complaintType, processingStatus, startDate, endDate, searchComplainant, searchEmployee]);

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
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
          <SelectFilter label="민원유형" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
          <SelectFilter label="처리상태" options={PROCESSING_STATUS_OPTIONS} value={processingStatus} onChange={setProcessingStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="민원인" value={searchComplainant} onChange={setSearchComplainant} />
          <SearchInput placeholder="사원명" value={searchEmployee} onChange={setSearchEmployee} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보험사 민원(VOC)" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
