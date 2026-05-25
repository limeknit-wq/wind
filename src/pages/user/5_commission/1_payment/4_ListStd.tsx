
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter, InsurerFilter, MonthFilter, SearchInput, SelectFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'headquartersName', label: '사업부', width: 85 },
  { key: 'branchName', label: '본부', width: 85 },
  { key: 'subBranchName', label: '지점', width: 85 },
  { key: 'centerName', label: '센터(팀)', width: 85 },
  { key: 'teamName', label: '팀', width: 70 },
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
  { key: 'partnerType', label: '제휴사구분', width: 75 },
  { key: 'insuranceType', label: '보종', width: 60 },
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

export default function ListStd() {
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
  const [commissionName, setCommissionName] = useState('전체');

  const fetchData = () => {
    commissionApi.getPaymentList({
      storeCode: getStoreCode(orgValues),
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      insuranceTypeCode: insurerType || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      policyNumber: policyNumber || undefined,
      employeeCode: employeeCode || undefined,
      commissionName: commissionName || undefined,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];

      // [6] 보험사코드 → 보험사명 매핑
      // [7] 상품구분 매핑 (장기/일반/자동차)
      for (const item of items) {
        if (item.partnerCompany && !item.partnerCompanyName) {
          item.partnerCompanyName = INSURANCE_NAME_MAP[item.partnerCompany] || item.partnerCompany;
        }
        if (!item.productInsuranceType && item.productCategory) {
          item.productInsuranceType = item.productCategory;
        }
        // 제휴사구분: ISR1=생보, ISR2=손보
        if (!item.partnerType && item.partnerCompany) {
          item.partnerType = item.partnerCompany.startsWith('ISR1') ? '생보' : item.partnerCompany.startsWith('ISR2') ? '손보' : '';
        }
      }

      setAllData(items);
      setTotalCount(items.length);
      setCurrentPage(0);
    });
  };


  const pageSize = 100;
  const totalPages = Math.ceil(allData.length / pageSize);
  const pageData = useMemo(() => {
    const start = currentPage * pageSize;
    return allData.slice(start, start + pageSize);
  }, [allData, currentPage]);

  // [9] 합계 행 → footerData로 전달 (전체 데이터 기준)
  const footerRow = useMemo(() => {
    if (allData.length === 0) return undefined;
    const row: Record<string, any> = { employeeCode: '합계' };
    for (const key of NUM_KEYS) {
      row[key] = allData.reduce((sum: number, r: any) => sum + (Number(r[key]) || 0), 0);
    }
    return row;
  }, [allData]);

  const handleSearch = () => fetchData();

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    if (type === '당월') setPerformanceMonth(`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`);
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setPerformanceMonth(`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setPerformanceMonth(`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`); }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(allData, columns, '수수료건별리스트_표준')}
        onExcelDownload={() => exportToExcel(allData, columns, '수수료건별리스트_표준')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <SelectFilter label="조회구분" value={commissionName} onChange={setCommissionName}
            options={[
              { value: '전체', label: '전체' },
              { value: '정상', label: '정상' },
              { value: '예외', label: '예외' },
              { value: '시책제외', label: '시책제외' },
            ]} />
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">증권번호</span>
          <SearchInput value={policyNumber} onChange={setPolicyNumber} placeholder="증권번호" />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={pageData} title="수수료건별리스트(표준)" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={setCurrentPage} footerData={footerRow} />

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
