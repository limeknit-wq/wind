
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
  // 모집사원정보 (MegaNet: 사원코드~팀명)
  { key: 'employeeCode', label: '사원코드(모집)', width: 90 },
  { key: 'employeeName', label: '사원명(모집)', width: 80 },
  { key: 'headquartersName', label: '사업단명(모집)', width: 95 },
  { key: 'branchName', label: '본부명(모집)', width: 90 },
  { key: 'subBranchName', label: '지점명(모집)', width: 90 },
  { key: 'centerName', label: '센터(팀)명(모집)', width: 100 },
  { key: 'teamName', label: '팀명(모집)', width: 80 },
  // 계약정보 (MegaNet: 증권번호~계약구분)
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productInsuranceType', label: '상품구분', width: 65 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'partnerCompany', label: '보험사명', width: 70 },
  { key: 'contractor', label: '계약자', width: 70 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'installment', label: '납입회차', width: 60, align: 'right' as const },
  { key: 'productCategory', label: '계약구분', width: 60 },
  // 상태/금액 (MegaNet: 상태~수수료총액)
  { key: 'contractStatus', label: '상태', width: 50 },
  { key: 'paidPremium', label: '보험료', width: 85, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 85, align: 'right' as const },
  { key: 'paymentAmount', label: '수수료', width: 85, align: 'right' as const },
  { key: 'insurerType', label: '보험사구분', width: 70 },
  // 수금사원정보 (MegaNet: 사원코드(수금)~팀명(수금))
  { key: 'collectionEmployeeCode', label: '사원코드(수금)', width: 90 },
  { key: 'collectionEmployeeName', label: '사원명(수금)', width: 80 },
  { key: 'collectionHeadquartersName', label: '사업단명(수금)', width: 95 },
  { key: 'collectionBranchName', label: '본부명(수금)', width: 90 },
  { key: 'collectionSubBranchName', label: '지점명(수금)', width: 90 },
  { key: 'collectionCenterName', label: '센터(팀)명(수금)', width: 100 },
  { key: 'collectionTeamName', label: '팀명(수금)', width: 80 },
  // 기타
  { key: 'commissionName', label: '수수료종류', width: 90 },
  { key: 'commissionType', label: '수수료구분', width: 65 },
  { key: 'paymentType', label: '지급구분', width: 55 },
  { key: 'shareRate', label: '쉐어율', width: 55, align: 'right' as const },
  { key: 'closingType', label: '마감', width: 40 },
  { key: 'remarks', label: '비고', width: 100 },
];

export default function ListCollection() {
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
        onCsvDownload={() => exportToCsv(data, columns, '수수료건별리스트_수금조직')}
        onExcelDownload={() => exportToExcel(data, columns, '수수료건별리스트_수금조직')}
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
      <DataTable columns={columns} data={data} title="수수료건별리스트(표준)_수금조직" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />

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
