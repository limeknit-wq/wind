
import { useState, useEffect, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, MonthFilter, SearchInput, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { useOrgTreeWithRoot, orgStore, type OrgTreeNode } from '../../../../store/orgStore';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'performanceMonth', label: '업적월', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employmentStatus', label: '재직', width: 50 },
  { key: 'newContractCount', label: '건(신계약)', width: 75, align: 'right' as const },
  { key: 'newContractPremium', label: '월보험료(신계약)', width: 110, align: 'right' as const },
  { key: 'maintenanceContractCount', label: '건(유지계약)', width: 80, align: 'right' as const },
  { key: 'maintenanceContractPremium', label: '월보험료(유지계약)', width: 115, align: 'right' as const },
  { key: 'cancellationCount', label: '해약건수', width: 65, align: 'right' as const },
  { key: 'preTaxPayment', label: '세전지급액', width: 85, align: 'right' as const },
  { key: 'tax', label: '세금', width: 75, align: 'right' as const },
  { key: 'actualPayment', label: '실지급', width: 80, align: 'right' as const },
  { key: 'otherDeductionAfterTax', label: '세후지급공제', width: 90, align: 'right' as const },
  { key: 'currentMonthRefundAmount', label: '당월환수액', width: 85, align: 'right' as const },
  { key: 'currentMonthUnrecoveredBalance', label: '환수잔액', width: 80, align: 'right' as const },
  { key: 'detail', label: '상세보기', width: 70 },
];

function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function AllowanceOrg() {
  const orgTreeWithRoot = useOrgTreeWithRoot();
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [selectedOrgCode, setSelectedOrgCode] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const lastMonth = getLastMonth();
  const [startMonth, setStartMonth] = useState(lastMonth);
  const [endMonth, setEndMonth] = useState(lastMonth);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [includeTerminated, setIncludeTerminated] = useState(false);
  const [includeClosed, setIncludeClosed] = useState(false);

  useEffect(() => {
    orgStore.fetch();
  }, []);

  const fetchData = async (storeCodeOverride?: string) => {
    const treeCode = storeCodeOverride ?? selectedOrgCode;
    const filterCode = getStoreCode(orgValues);
    const storeCode = treeCode || filterCode || undefined;
    const res = await commissionApi.getAllowanceSummary({
      performanceMonth: startMonth.replace(/-/g, ''),
      performanceMonthTo: endMonth.replace(/-/g, '') || undefined,
      storeCode,
      employeeCode: employeeCode || undefined,
      activeOnly: includeTerminated ? undefined : 'Y',
      size: 10000,
    });
    const content = (res.data.content || []).map((row: any) => ({
      ...row,
      tax: (row.incomeTax || 0) + (row.residentTax || 0),
    }));
    setData(content);
    setTotalCount(res.data.totalElements || 0);
  };

  const handleSearch = () => fetchData();

  const handleTreeSelect = (node: OrgTreeNode) => {
    setSelectedOrgCode(node.storeCode);
    fetchData(node.storeCode);
  };

  const footerData = useMemo(() => {
    if (data.length === 0) return undefined;
    return {
      performanceMonth: '합계',
      newContractCount: data.reduce((s: number, r: any) => s + (Number(r.newContractCount) || 0), 0),
      newContractPremium: data.reduce((s: number, r: any) => s + (Number(r.newContractPremium) || 0), 0),
      maintenanceContractCount: data.reduce((s: number, r: any) => s + (Number(r.maintenanceContractCount) || 0), 0),
      maintenanceContractPremium: data.reduce((s: number, r: any) => s + (Number(r.maintenanceContractPremium) || 0), 0),
      cancellationCount: data.reduce((s: number, r: any) => s + (Number(r.cancellationCount) || 0), 0),
      preTaxPayment: data.reduce((s: number, r: any) => s + (Number(r.preTaxPayment) || 0), 0),
      tax: data.reduce((s: number, r: any) => s + (Number(r.tax) || 0), 0),
      actualPayment: data.reduce((s: number, r: any) => s + (Number(r.actualPayment) || 0), 0),
      otherDeductionAfterTax: data.reduce((s: number, r: any) => s + (Number(r.otherDeductionAfterTax) || 0), 0),
      currentMonthRefundAmount: data.reduce((s: number, r: any) => s + (Number(r.currentMonthRefundAmount) || 0), 0),
      currentMonthUnrecoveredBalance: data.reduce((s: number, r: any) => s + (Number(r.currentMonthUnrecoveredBalance) || 0), 0),
    };
  }, [data]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '수당명세서_조직')}
        onExcelDownload={() => exportToExcel(data, columns, '수당명세서_조직')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={startMonth} onChange={setStartMonth} showQuickButtons />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <div style={{ display: 'flex', gap: 16, marginTop: 8 }}>
        <div style={{ width: 220, minWidth: 220, border: '1px solid var(--border-primary)', borderRadius: 4, overflow: 'auto', maxHeight: 600 }}>
          <div style={{ padding: '8px 12px', backgroundColor: 'var(--bg-secondary)', borderBottom: '1px solid var(--border-primary)', fontWeight: 600, fontSize: 13 }}>
            조직
          </div>
          <div style={{ padding: '4px 12px', borderBottom: '1px solid var(--border-primary)', display: 'flex', gap: 12, fontSize: 12 }}>
            <CheckboxFilter label="폐쇄" checked={includeClosed} onChange={setIncludeClosed} />
            <CheckboxFilter label="해촉자 포함" checked={includeTerminated} onChange={setIncludeTerminated} />
          </div>
          <OrgTree nodes={orgTreeWithRoot} selectedCode={selectedOrgCode} onSelect={handleTreeSelect} />
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <BasicTable columns={columns} data={data} title="수당명세서(조직)" totalCount={totalCount} footerData={footerData} />
        </div>
      </div>

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setEmployeeCode(emp.employeeCode)}
        title="사원 선택"
      />
    </div>
  );
}
