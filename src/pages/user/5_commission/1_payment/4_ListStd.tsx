
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, MonthFilter, RadioFilter, SelectFilter, SearchInput, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'positionName', label: '직급', width: 60 },
  { key: 'headquartersName', label: '사업부', width: 85 },
  { key: 'branchName', label: '본부', width: 85 },
  { key: 'subBranchName', label: '지점', width: 85 },
  { key: 'centerName', label: '센터(팀)', width: 85 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productInsuranceType', label: '상품구분', width: 65 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'partnerCompany', label: '보험사', width: 70 },
  { key: 'contractor', label: '계약자', width: 70 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'installment', label: '납입회차', width: 60, align: 'right' as const },
  { key: 'productCategory', label: '계약구분', width: 60 },
  { key: 'commissionName', label: '수수료종류', width: 90 },
  { key: 'commissionType', label: '수수료구분', width: 65 },
  { key: 'paymentType', label: '지급구분', width: 55 },
  { key: 'contractStatus', label: '상태', width: 50 },
  { key: 'paidPremium', label: '보험료', width: 85, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 85, align: 'right' as const },
  { key: 'paymentRate', label: '지급율', width: 60, align: 'right' as const },
  { key: 'basePaymentRate', label: '기본지급율', width: 75, align: 'right' as const },
  { key: 'paymentAmount', label: '지급금액', width: 85, align: 'right' as const },
  { key: 'shareRate', label: '쉐어율', width: 55, align: 'right' as const },
  { key: 'collectionEmployeeCode', label: '수금사원', width: 80 },
  { key: 'closingType', label: '마감', width: 40 },
  { key: 'remarks', label: '비고', width: 100 },
];

export default function ListStd() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);

  const fetchData = (page = 0) => {
    commissionApi.getPaymentList({
      storeCode: getStoreCode(orgValues),
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      insuranceTypeCode: insurerType || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      policyNumber: policyNumber || undefined,
      employeeCode: employeeCode || undefined,
      page,
      size: 10000,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      setData(Array.isArray(result) ? result : []);
      setTotalCount(res.data?.totalElements ?? (Array.isArray(result) ? result.length : 0));
      setTotalPages(res.data?.totalPages ?? 1);
      setCurrentPage(res.data?.currentPage ?? page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '수수료건별리스트_표준')}
        onExcelDownload={() => exportToExcel(data, columns, '수수료건별리스트_표준')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); if (v) setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={(v) => { setInsurerCode(v); if (v) setInsurerType(''); }} options={insurerCompanyOptions} width={140} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">증권번호</span>
          <SearchInput value={policyNumber} onChange={setPolicyNumber} placeholder="증권번호" />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수수료건별리스트(표준)" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
        }}
        title="사원 선택"
      />
    </div>
  );
}
