
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'performanceMonth', label: '업적일자', width: 70 },
  { key: 'paymentDate', label: '지급일자', width: 75 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'headquartersCode', label: '사업단코드', width: 80 },
  { key: 'headquartersName', label: '사업단명', width: 85 },
  { key: 'branchCode', label: '본부코드', width: 75 },
  { key: 'branchName', label: '본부명', width: 85 },
  { key: 'subBranchCode', label: '지점코드', width: 75 },
  { key: 'subBranchName', label: '지점명', width: 85 },
  { key: 'centerCode', label: '센터(팀)코드', width: 85 },
  { key: 'centerName', label: '센터(팀)명', width: 85 },
  { key: 'teamCode', label: '팀코드', width: 65 },
  { key: 'teamName', label: '팀명', width: 70 },
  { key: 'paymentType', label: '지급구분', width: 60 },
  { key: 'newContractCount', label: '신계약건수', width: 75, align: 'right' as const },
  { key: 'newContractPremium', label: '신계약보험료', width: 90, align: 'right' as const },
  { key: 'maintenanceContractCount', label: '유지계약건수', width: 80, align: 'right' as const },
  { key: 'maintenanceContractPremium', label: '유지계약보험료', width: 95, align: 'right' as const },
  { key: 'cancellationCount', label: '해약건수', width: 65, align: 'right' as const },
  { key: 'recruitmentCommission', label: '모집고객관리수수료', width: 110, align: 'right' as const },
  { key: 'overrideCommission', label: '오버라이드', width: 85, align: 'right' as const },
  { key: 'otherCommission', label: '기타수수료', width: 80, align: 'right' as const },
  { key: 'totalCommission', label: '수수료총계(1)', width: 95, align: 'right' as const },
  { key: 'otherPaymentPreTax', label: '기타지급세전(예외과표)', width: 125, align: 'right' as const },
  { key: 'otherPaymentPreTaxGoods', label: '기타지급세전물품(예외과표)', width: 140, align: 'right' as const },
  { key: 'otherDeductionPreTax', label: '기타공제세전(예외과표)', width: 125, align: 'right' as const },
  { key: 'preTaxPayment', label: '세전지급액(과표합계)', width: 120, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 70, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 70, align: 'right' as const },
  { key: 'afterTaxPayment', label: '세후지급액', width: 85, align: 'right' as const },
  { key: 'otherDeductionAfterTax', label: '기타공제세후', width: 90, align: 'right' as const },
  { key: 'otherPaymentAfterTax', label: '기타지급세후', width: 90, align: 'right' as const },
  { key: 'withholdingTaxDeduction', label: '원천세기공제', width: 85, align: 'right' as const },
  { key: 'previousPaymentDeduction', label: '기지급공제', width: 80, align: 'right' as const },
  { key: 'unrecoveredMonthlyRefund', label: '미환수수수료당월환수액', width: 130, align: 'right' as const },
  { key: 'monthlyAccumulation', label: '적립금당월적립액', width: 100, align: 'right' as const },
  { key: 'holdPayment', label: '지급보류액', width: 80, align: 'right' as const },
  { key: 'heldPayment', label: '보류지급액', width: 80, align: 'right' as const },
  { key: 'actualPayment', label: '실지급액', width: 80, align: 'right' as const },
  { key: 'monthlyDeposit', label: '당월예치액', width: 80, align: 'right' as const },
  { key: 'previousMonthUnrecoveredBalance', label: '전월미환수잔액', width: 100, align: 'right' as const },
  { key: 'currentMonthRefundAmount', label: '당월환수금액', width: 90, align: 'right' as const },
  { key: 'currentMonthUnrecoveredBalance', label: '당월미환수잔액', width: 100, align: 'right' as const },
];

function getPrevMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function AgentStatus() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [footerRow, setFooterRow] = useState<Record<string, any> | undefined>(undefined);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [startMonth, setStartMonth] = useState(getPrevMonth);
  const [endMonth, setEndMonth] = useState(getPrevMonth);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') { setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전체') { setStartMonth('2014-01'); setEndMonth(fmt(new Date())); }
  };

  const pageSize = 50;

  const fetchData = () => {
    commissionApi.getSummary({
      storeCode: getStoreCode(orgValues),
      performanceMonth: startMonth?.replace(/-/g, '') || undefined,
      performanceMonthTo: endMonth?.replace(/-/g, '') || undefined,
      employeeCode: employeeCode || undefined,
    } as any).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];

      // 합계 행 계산 → footerData로 전달
      if (items.length > 0) {
        const numKeys = [
          'newContractCount', 'newContractPremium', 'maintenanceContractCount', 'maintenanceContractPremium',
          'cancellationCount', 'recruitmentCommission', 'overrideCommission', 'otherCommission', 'totalCommission',
          'otherPaymentPreTax', 'otherPaymentPreTaxGoods', 'otherDeductionPreTax', 'preTaxPayment',
          'incomeTax', 'residentTax', 'afterTaxPayment', 'otherDeductionAfterTax', 'otherPaymentAfterTax',
          'holdPayment', 'heldPayment', 'actualPayment', 'monthlyAccumulation', 'monthlyDeposit',
          'previousMonthUnrecoveredBalance', 'currentMonthRefundAmount', 'currentMonthUnrecoveredBalance',
          'withholdingTaxDeduction', 'previousPaymentDeduction', 'unrecoveredMonthlyRefund',
          'paidCommission', 'refundCommission',
        ];
        const totalRow: Record<string, any> = { employeeCode: '합계' };
        for (const key of numKeys) {
          totalRow[key] = items.reduce((sum: number, r: any) => sum + (r[key] || 0), 0);
        }
        setFooterRow(totalRow);
      } else {
        setFooterRow(undefined);
      }

      setData(items);
      setTotalCount(items.length);
      setTotalPages(Math.ceil(items.length / pageSize));
      setCurrentPage(0);
    });
  };

  const handleSearch = () => fetchData();

  const handlePageChange = (page: number) => setCurrentPage(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '설계사별현황')}
        onExcelDownload={() => exportToExcel(data, columns, '설계사별현황')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기간" value={startMonth} onChange={setStartMonth} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전체')}>전체</button>
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data.slice(currentPage * pageSize, (currentPage + 1) * pageSize)} footerData={footerRow} title="설계사별현황" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} scrollable />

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
