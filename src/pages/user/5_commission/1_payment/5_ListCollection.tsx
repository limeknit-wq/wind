
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, InsurerFilter, MonthFilter, SearchInput, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  // 모집사원정보
  { key: 'employeeCode', label: '사원코드(모집)', width: 90 },
  { key: 'employeeName', label: '사원명(모집)', width: 80 },
  { key: 'headquartersName', label: '사업단명(모집)', width: 95 },
  { key: 'branchName', label: '본부명(모집)', width: 90 },
  { key: 'subBranchName', label: '지점명(모집)', width: 90 },
  { key: 'centerName', label: '센터(팀)명(모집)', width: 100 },
  { key: 'teamName', label: '팀명(모집)', width: 80 },
  // 계약정보+수수료
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productInsuranceType', label: '상품구분', width: 65 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'partnerCompanyName', label: '보험사명', width: 80 },
  { key: 'contractor', label: '계약자', width: 70 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'installment', label: '납입회차', width: 60, align: 'right' as const },
  { key: 'productCategory', label: '계약구분', width: 60 },
  { key: 'vehicleNumber', label: '차량번호', width: 85 },
  { key: 'detailType', label: '상세구분', width: 65 },
  { key: 'lastPaymentDate', label: '최종납입일', width: 75 },
  { key: 'contractStatus', label: '상태', width: 50 },
  { key: 'paidPremium', label: '보험료', width: 85, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 85, align: 'right' as const },
  { key: 'oaConversion', label: 'OA환산', width: 70, align: 'right' as const },
  { key: 'recruitCommission', label: '모집수수료', width: 85, align: 'right' as const },
  { key: 'oaCommission', label: 'OA수수료', width: 80, align: 'right' as const },
  { key: 'maintenanceCommission', label: '계약관리수수료', width: 95, align: 'right' as const },
  { key: 'refundCommission', label: '환수수수료', width: 85, align: 'right' as const },
  { key: 'otherCommission', label: '기타수수료', width: 80, align: 'right' as const },
  { key: 'totalCommission', label: '수수료총액', width: 85, align: 'right' as const },
  { key: 'totalExcludeOA', label: '총액(OA제외)', width: 90, align: 'right' as const },
  { key: 'collectionCommission', label: '수금수수료', width: 80, align: 'right' as const },
  { key: 'autoProportional', label: '자동차비례', width: 80, align: 'right' as const },
  { key: 'autoPerformance', label: '자동차성과', width: 80, align: 'right' as const },
  { key: 'partnerType', label: '보험사구분', width: 75 },
  { key: 'insuranceType', label: '보종', width: 60 },
  // 수금사원정보
  { key: 'collectionEmployeeCode', label: '사원코드(수금)', width: 90 },
  { key: 'collectionEmployeeName', label: '사원명(수금)', width: 80 },
  { key: 'collectionHeadquartersName', label: '사업단명(수금)', width: 95 },
  { key: 'collectionBranchName', label: '본부명(수금)', width: 90 },
  { key: 'collectionSubBranchName', label: '지점명(수금)', width: 90 },
  { key: 'collectionCenterName', label: '센터(팀)명(수금)', width: 100 },
  { key: 'collectionTeamName', label: '팀명(수금)', width: 80 },
];

const NUM_KEYS = [
  'paidPremium', 'convertedPremium', 'oaConversion',
  'recruitCommission', 'oaCommission', 'maintenanceCommission', 'refundCommission', 'otherCommission',
  'totalCommission', 'totalExcludeOA', 'collectionCommission', 'autoProportional', 'autoPerformance',
  'paymentAmount',
];

/** 전월 YYYY-MM */
function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function ListCollection() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [allData, setAllData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState(getLastMonth);
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const pageSize = 50;

  const fetchData = () => {
    commissionApi.getPaymentList({
      storeCode: getStoreCode(orgValues),
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      insuranceTypeCode: insurerType || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      policyNumber: policyNumber || undefined,
      employeeCode: employeeCode || undefined,
      managementMode: 'collection',
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];

      for (const item of items) {
        if (item.partnerCompany && !item.partnerCompanyName) {
          item.partnerCompanyName = INSURANCE_NAME_MAP[item.partnerCompany] || item.partnerCompany;
        }
        if (!item.productInsuranceType && item.productCategory) {
          item.productInsuranceType = item.productCategory;
        }
        if (!item.partnerType && item.partnerCompany) {
          item.partnerType = item.partnerCompany.startsWith('ISR1') ? '생보' : item.partnerCompany.startsWith('ISR2') ? '손보' : '';
        }
      }

      setAllData(items);
      setTotalCount(items.length);
      setCurrentPage(0);
    });
  };

  const totalRow = useMemo(() => {
    if (allData.length === 0) return null;
    const row: any = { employeeCode: '합계', _isSummary: true };
    for (const key of NUM_KEYS) {
      row[key] = allData.reduce((sum: number, r: any) => sum + (Number(r[key]) || 0), 0);
    }
    return row;
  }, [allData]);

  const totalPages = Math.ceil(allData.length / pageSize);
  const pageData = useMemo(() => {
    const start = currentPage * pageSize;
    const slice = allData.slice(start, start + pageSize);
    if (totalRow) slice.push(totalRow);
    return slice;
  }, [allData, currentPage, totalRow]);

  const handleSearch = () => fetchData();
  const handlePageChange = (page: number) => setCurrentPage(page);

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    if (type === '당월') setPerformanceMonth(`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`);
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setPerformanceMonth(`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setPerformanceMonth(`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`); }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(allData, columns, '수수료건별리스트_수금조직')}
        onExcelDownload={() => exportToExcel(allData, columns, '수수료건별리스트_수금조직')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">증권번호</span>
          <SearchInput value={policyNumber} onChange={setPolicyNumber} placeholder="증권번호" />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={pageData} title="수수료건별리스트(표준)_수금조직" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />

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
