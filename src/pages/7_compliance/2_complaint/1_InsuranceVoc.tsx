
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS, COMPLAINT_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '접수번호' },
  { key: 'receptionDate', label: '접수일' },
  { key: 'insuranceCompanyCode', label: '보험사' },
  { key: 'complaintCategory', label: '민원유형' },
  { key: 'complaintName', label: '민원인' },
  { key: 'EmployeeName', label: '사원명' },
  { key: 'complaintContent', label: '내용요약' },
  { key: 'processingCategory', label: '처리상태' },
  { key: 'complaintProcessing_ProcessDate', label: '처리일' },
];

export default function InsuranceVoc() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [complaintType, setComplaintType] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getInsuranceCompanyComplaints({
        insuranceCompanyCode: insuranceCompany || undefined,
        complaintCategory: complaintType || undefined,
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
  }, [page, insuranceCompany, complaintType]);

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
          <DateRangeFilter label="접수기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
          <SelectFilter label="민원유형" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
          <SelectFilter label="처리상태" options={PROCESSING_STATUS_OPTIONS} value={processingStatus} onChange={setProcessingStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="민원인" />
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보험사 민원(VOC)" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
