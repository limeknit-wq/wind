
import { useState, useEffect } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { MonthFilter, SearchInput, CheckboxFilter } from '../../../../components/shared/FilterField';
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
  { key: 'newContractPremium', label: '보험료(신계약)', width: 100, align: 'right' as const },
  { key: 'maintenanceContractCount', label: '건(유지계약)', width: 80, align: 'right' as const },
  { key: 'maintenanceContractPremium', label: '보험료(유지계약)', width: 105, align: 'right' as const },
  { key: 'cancellationCount', label: '해약건수', width: 65, align: 'right' as const },
  { key: 'paidCommission', label: '지급수수료', width: 85, align: 'right' as const },
  { key: 'preTaxPayment', label: '세전지급액', width: 85, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 70, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 70, align: 'right' as const },
  { key: 'afterTaxPayment', label: '세후지급액', width: 85, align: 'right' as const },
  { key: 'actualPayment', label: '실지급', width: 75, align: 'right' as const },
  { key: 'currentMonthRefundAmount', label: '당월환수액', width: 85, align: 'right' as const },
  { key: 'currentMonthUnrecoveredBalance', label: '환수잔액', width: 80, align: 'right' as const },
];

export default function AllowanceOrg() {
  const orgTreeWithRoot = useOrgTreeWithRoot();
  const [selectedOrgCode, setSelectedOrgCode] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [activeOnly, setActiveOnly] = useState(true);

  useEffect(() => {
    orgStore.fetch();
  }, []);

  const handleSearch = async () => {
    const storeCode = selectedOrgCode || undefined;
    const res = await commissionApi.getSummary({
      performanceMonth: startMonth.replace(/-/g, ''),
      performanceMonthTo: endMonth.replace(/-/g, '') || undefined,
      storeCode,
      employeeCode: employeeCode || undefined,
      activeOnly: activeOnly ? 'Y' : undefined,
      size: 10000,
    });
    setData(res.data.content || []);
    setTotalCount(res.data.totalElements || 0);
  };

  const handleTreeSelect = (node: OrgTreeNode) => {
    setSelectedOrgCode(node.storeCode);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '수당명세서_조직')}
        onExcelDownload={() => exportToExcel(data, columns, '수당명세서_조직')}
      >
        <FilterRow>
          <MonthFilter label="업적년월" value={startMonth} onChange={setStartMonth} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
          <CheckboxFilter label="퇴직자 제외" checked={activeOnly} onChange={setActiveOnly} />
        </FilterRow>
      </FilterArea>

      <div style={{ display: 'flex', gap: 16, marginTop: 8 }}>
        {/* Left: Organization Tree */}
        <div
          style={{
            width: 220,
            minWidth: 220,
            border: '1px solid var(--border-primary)',
            borderRadius: 4,
            overflow: 'auto',
            maxHeight: 600,
          }}
        >
          <div
            style={{
              padding: '8px 12px',
              backgroundColor: 'var(--bg-secondary)',
              borderBottom: '1px solid var(--border-primary)',
              fontWeight: 600,
              fontSize: 13,
            }}
          >
            조직
          </div>
          <OrgTree
            nodes={orgTreeWithRoot}
            selectedCode={selectedOrgCode}
            onSelect={handleTreeSelect}
          />
        </div>

        {/* Right: Table area */}
        <div style={{ flex: 1, minWidth: 0 }}>
          <DataTable columns={columns} data={data} title="수당명세서(조직)" totalCount={totalCount} />
        </div>
      </div>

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
