import { useState, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS, INCOMPLETE_SALES_TYPE_OPTIONS, INCOMPLETE_SALES_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'processDate', label: '접수일', width: 90 },
  { key: 'relatedEmployeeCode', label: '설계사코드', width: 90 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'insuranceCompanyCode', label: '보험사', width: 90 },
  { key: 'Code', label: '보험종류', width: 90 },
  { key: 'colUnnamed', label: '계약일자', width: 90 },
  { key: 'remarks', label: '불완전사유', width: 200 },
  { key: 'Number', label: '처리상태', width: 80 },
];

export default function IncompleteSalesMgmt() {
  /* ── 필터 상태 ── */
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [salesType, setSalesType] = useState('');
  const [salesStatus, setSalesStatus] = useState('');
  const [agentName, setAgentName] = useState('');

  /* ── 테이블 상태 ── */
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
          imperfectType: salesType || undefined,
          imperfectStatus: salesStatus || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          employeeCode: agentName || undefined,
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
    [orgValues, startDate, endDate, insuranceCompany, salesType, salesStatus, agentName, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="구분" options={INCOMPLETE_SALES_TYPE_OPTIONS} value={salesType} onChange={setSalesType} />
          <SelectFilter label="상태" options={INCOMPLETE_SALES_STATUS_OPTIONS} value={salesStatus} onChange={setSalesStatus} />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
        </FilterRow>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="설계사" value={agentName} onChange={setAgentName} placeholder="설계사명 / 사원코드" />
          <DateRangeFilter
            label="기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="불완전판매현황(설계사별)"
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
