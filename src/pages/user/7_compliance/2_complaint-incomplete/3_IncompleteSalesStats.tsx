import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

const PROCESSING_RESULT_OPTIONS = [
  { value: '', label: '전체' },
  { value: '수용', label: '수용' },
  { value: '불수용', label: '불수용' },
  { value: '종결', label: '종결' },
];

/* ── 그리드 컬럼 (백엔드 응답 필드 기준) ── */
const columns = [
  { key: 'number', label: '번호', width: 60 },
  { key: 'processDate', label: '처리일자', width: 100 },
  { key: 'code', label: '코드', width: 80 },
  { key: 'colUnnamed', label: '구분', width: 100 },
  { key: 'relatedEmployeeCode', label: '관련사원코드', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'remarks', label: '비고', width: 200 },
];

export default function IncompleteSalesStats() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-06-30');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [processingResult, setProcessingResult] = useState('');
  const [relatedEmployee, setRelatedEmployee] = useState('');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getImperfectSales({
          storeCode: getStoreCode(orgValues),
          insuranceCompanyCode: insuranceCompany || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          employeeCode: relatedEmployee || undefined,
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
    [orgValues, startDate, endDate, insuranceCompany, relatedEmployee, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={relatedEmployee} onChange={setRelatedEmployee} placeholder="관련임직원" />
          <DateRangeFilter
            label="처리일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
          <SelectFilter label="처리결과" options={PROCESSING_RESULT_OPTIONS} value={processingResult} onChange={setProcessingResult} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="불완전판매통계"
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
