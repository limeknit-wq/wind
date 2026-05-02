import { useState, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { COMPLAINT_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '번호', width: 60 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 100 },
  { key: 'complaintContent', label: '접수사항', width: 200 },
  { key: 'EmployeeCode', label: '관련사원', width: 100 },
  { key: 'EmployeeName', label: '사원명', width: 80 },
  { key: 'processingCategory', label: '처리현황', width: 80 },
  { key: 'complaintProcessing', label: '처리결과', width: 100 },
  { key: 'complaintProcessing_ProcessDate', label: '처리일', width: 100 },
  { key: 'etc', label: '비고', width: 150 },
];

export default function InsuranceVoc() {
  /* ── 필터 상태 ── */
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [complaintType, setComplaintType] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');

  /* ── 테이블 상태 ── */
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getInsuranceCompanyComplaints({
          storeCode: getStoreCode(orgValues),
          complaintCategory: complaintType || undefined,
          processingCategory: processingStatus || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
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
    },
    [orgValues, startDate, endDate, complaintType, processingStatus, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="구분" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
          <DateRangeFilter
            label="기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <SelectFilter label="처리상태" options={PROCESSING_STATUS_OPTIONS} value={processingStatus} onChange={setProcessingStatus} />
        </FilterRow>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="고충접수현황"
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        onPageChange={(p: number) => {
          setPage(p);
          fetchData(p);
        }}
      />
    </div>
  );
}
