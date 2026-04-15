
import { useState, useEffect, useCallback } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS, INCOMPLETE_SALES_TYPE_OPTIONS, INCOMPLETE_SALES_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'Number', label: '접수번호', width: 80 },
  { key: 'processDate', label: '처리일자', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'relatedEmployeeCode', label: '관련사원', width: 90 },
  { key: 'Code', label: '불판사유코드', width: 110 },
  { key: 'colUnnamed', label: '비매칭확정', width: 90 },
  { key: 'remarks', label: '비고', width: 200 },
];

export default function IncompleteSalesMgmt() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [salesType, setSalesType] = useState('');
  const [salesStatus, setSalesStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [searchEmployee, setSearchEmployee] = useState('');
  const [searchContract, setSearchContract] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const keyword = searchEmployee || searchContract || undefined;
      const res = await complianceApi.getImperfectSales({
        insuranceCompanyCode: insuranceCompany || undefined,
        imperfectType: salesType || undefined,
        imperfectStatus: salesStatus || undefined,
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
  }, [page, orgValues, insuranceCompany, salesType, salesStatus, startDate, endDate, searchEmployee, searchContract]);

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
          <SelectFilter label="유형" options={INCOMPLETE_SALES_TYPE_OPTIONS} value={salesType} onChange={setSalesType} />
          <SelectFilter label="상태" options={INCOMPLETE_SALES_STATUS_OPTIONS} value={salesStatus} onChange={setSalesStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" value={searchEmployee} onChange={setSearchEmployee} />
          <SearchInput placeholder="계약자 / 증권번호" value={searchContract} onChange={setSearchContract} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="불완전판매관리" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
    </div>
  );
}
