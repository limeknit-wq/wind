
import { useState, useEffect, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { useOrgTreeWithRoot, orgStore, type OrgTreeNode } from '../../../../store/orgStore';

function fmt(v: number | undefined | null): string {
  if (v == null || isNaN(Number(v))) return '0';
  return Number(v).toLocaleString();
}

function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function SichaekOrg() {
  const orgTreeWithRoot = useOrgTreeWithRoot();
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [selectedOrgCode, setSelectedOrgCode] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const lastMonth = getLastMonth();
  const [startMonth, setStartMonth] = useState(lastMonth);
  const [endMonth, setEndMonth] = useState(lastMonth);
  const [includeTerminated, setIncludeTerminated] = useState(false);

  const [detailOpen, setDetailOpen] = useState(false);
  const [detailLoading, setDetailLoading] = useState(false);
  const [detailData, setDetailData] = useState<any>(null);

  useEffect(() => { orgStore.fetch(); }, []);

  const fetchData = async (storeCodeOverride?: string) => {
    const treeCode = storeCodeOverride ?? selectedOrgCode;
    const filterCode = getStoreCode(orgValues);
    const storeCode = treeCode || filterCode || undefined;
    const res = await commissionApi.getSichaekOrgSummary({
      performanceMonth: startMonth.replace(/-/g, ''),
      performanceMonthTo: endMonth.replace(/-/g, '') || undefined,
      storeCode,
      activeOnly: includeTerminated ? undefined : 'Y',
    });
    const raw = res.data as any;
    const content = raw?.content ?? [];
    setData(Array.isArray(content) ? content : []);
    setTotalCount(raw?.totalElements ?? 0);
  };

  const handleSearch = () => fetchData();
  const handleTreeSelect = (node: OrgTreeNode) => {
    setSelectedOrgCode(node.storeCode);
    fetchData(node.storeCode);
  };

  const handleDetailClick = async (row: any) => {
    setDetailOpen(true);
    setDetailLoading(true);
    try {
      const res = await commissionApi.getSichaekOrgDetail({
        performanceMonth: row.performanceMonth,
        employeeCode: row.employeeCode,
      });
      setDetailData(res.data);
    } catch { setDetailData(null); }
    finally { setDetailLoading(false); }
  };

  const columns = useMemo(() => [
    { key: 'performanceMonth', label: '업적월', width: 70, align: 'center' as const },
    { key: 'employeeCode', label: '사원코드', width: 80 },
    { key: 'employeeName', label: '사원명', width: 70 },
    { key: 'employmentStatus', label: '재직', width: 50, align: 'center' as const },
    { key: 'count', label: '건수', width: 60, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'premiumSum', label: '보험료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'convertedPremiumSum', label: '환산보험료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'paidCommissionSum', label: '지급수수료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'buCommissionSum', label: '사업단장수수료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'branchCommissionSum', label: '지사장수수료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'subBranchCommissionSum', label: '지점장수수료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'teamCommissionSum', label: '팀장수수료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    {
      key: 'detail', label: '상세', width: 55,
      render: (_: any, row: any) => (
        <button style={{ padding: '1px 8px', fontSize: 11, cursor: 'pointer' }}
          onClick={(e) => { e.stopPropagation(); handleDetailClick(row); }}>상세</button>
      ),
    },
  ], []);

  const numericKeys = ['count', 'premiumSum', 'convertedPremiumSum', 'paidCommissionSum',
    'buCommissionSum', 'branchCommissionSum', 'subBranchCommissionSum', 'teamCommissionSum'] as const;

  const footerData = useMemo(() => {
    if (data.length === 0) return undefined;
    const footer: Record<string, any> = { performanceMonth: '합계' };
    for (const key of numericKeys) {
      footer[key] = data.reduce((s: number, r: any) => s + (Number(r[key]) || 0), 0);
    }
    return footer;
  }, [data]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '시책명세서_조직')}
        onExcelDownload={() => exportToExcel(data, columns, '시책명세서_조직')}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={startMonth} onChange={setStartMonth} showQuickButtons />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
      </FilterArea>

      <div style={{ display: 'flex', gap: 16, marginTop: 8 }}>
        <div style={{ width: 220, minWidth: 220, border: '1px solid var(--border-primary)', borderRadius: 4, overflow: 'auto', maxHeight: 600 }}>
          <div style={{ padding: '8px 12px', backgroundColor: 'var(--bg-secondary)', borderBottom: '1px solid var(--border-primary)', fontWeight: 600, fontSize: 13 }}>조직</div>
          <div style={{ padding: '4px 12px', borderBottom: '1px solid var(--border-primary)', display: 'flex', gap: 10, fontSize: 12, alignItems: 'center' }}>
            <label style={{ display: 'flex', alignItems: 'center', gap: 3, whiteSpace: 'nowrap', cursor: 'pointer' }}>
              <input type="checkbox" checked={includeTerminated} onChange={(e) => setIncludeTerminated(e.target.checked)} />해촉자 포함
            </label>
          </div>
          <OrgTree nodes={orgTreeWithRoot} selectedCode={selectedOrgCode} onSelect={handleTreeSelect} />
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <BasicTable columns={columns} data={data} title="시책명세서(조직)" totalCount={totalCount} footerData={footerData} />
        </div>
      </div>

      {detailOpen && (
        <SichaekDetailModal loading={detailLoading} data={detailData}
          onClose={() => { setDetailOpen(false); setDetailData(null); }} />
      )}
    </div>
  );
}

/* ================================================================
   시책 상세 모달 — 사원별 개별 계약 건 목록
   ================================================================ */

function SichaekDetailModal({ loading, data, onClose }: { loading: boolean; data: any; onClose: () => void }) {
  const rows: any[] = data?.content ?? [];

  const detailColumns = useMemo(() => [
    { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
    { key: 'policyNumber', label: '증권번호', width: 100 },
    { key: 'contractDate', label: '계약일자', width: 80, align: 'center' as const },
    { key: 'productName', label: '상품명', width: 150 },
    { key: 'productCategory', label: '상품종류', width: 80 },
    { key: 'contractorName', label: '계약자명', width: 70 },
    { key: 'contractStatus', label: '계약상태', width: 60, align: 'center' as const },
    { key: 'category', label: '구분', width: 50, align: 'center' as const },
    { key: 'premium', label: '보험료', width: 80, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'convertedPremium', label: '환산보험료', width: 80, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'paymentInstallment', label: '지급회차', width: 60, align: 'right' as const },
    { key: 'paidCommission', label: '지급수수료', width: 90, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'businessUnitCodeCommission', label: '사업단장수수료', width: 100, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'branchManagerCommission', label: '지사장수수료', width: 90, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'subBranchCodeCommission', label: '지점장수수료', width: 90, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'teamCommission', label: '팀장수수료', width: 80, align: 'right' as const, render: (v: any) => fmt(v) },
    { key: 'remarks', label: '비고', width: 120 },
  ], []);

  const detailNumericKeys = ['premium', 'convertedPremium', 'paidCommission',
    'businessUnitCodeCommission', 'branchManagerCommission', 'subBranchCodeCommission', 'teamCommission'] as const;

  const footerData = useMemo(() => {
    if (rows.length === 0) return undefined;
    const footer: Record<string, any> = { insuranceCompanyCode: '합계' };
    for (const key of detailNumericKeys) {
      footer[key] = rows.reduce((s: number, r: any) => s + (Number(r[key]) || 0), 0);
    }
    return footer;
  }, [rows]);

  const monthLabel = data?.performanceMonth
    ? `${data.performanceMonth.slice(0, 4)}-${data.performanceMonth.slice(4, 6)}` : '';

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div style={{
          maxWidth: 1200, width: '95vw', maxHeight: '82vh', margin: '5vh auto',
          display: 'flex', flexDirection: 'column', padding: 0,
          backgroundColor: 'var(--bg-primary)', color: 'var(--text-primary)',
          borderRadius: 6, boxShadow: '0 4px 24px rgba(0,0,0,0.25)',
        }}
        onClick={(e) => e.stopPropagation()}>

        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '10px 16px', borderBottom: '1px solid var(--border-primary)', flexShrink: 0 }}>
          <div style={{ fontSize: 14, fontWeight: 600 }}>
            시책 상세 - {data?.employeeName} ({data?.employeeCode}) / {monthLabel}
          </div>
          <button onClick={onClose} style={{ padding: '4px 16px', fontSize: 12, cursor: 'pointer', borderRadius: 3 }}>닫기</button>
        </div>

        {loading && <div style={{ textAlign: 'center', padding: 60, fontSize: 13 }}>조회 중...</div>}
        {!loading && rows.length === 0 && (
          <div style={{ textAlign: 'center', padding: 60, color: '#999', fontSize: 13 }}>데이터가 없습니다.</div>
        )}
        {!loading && rows.length > 0 && (
          <div style={{ overflow: 'auto', flex: 1, padding: '8px 16px 16px' }}>
            <BasicTable columns={detailColumns} data={rows} title={`시책 상세 (${rows.length}건)`} totalCount={rows.length} footerData={footerData} />
          </div>
        )}
      </div>
    </div>
  );
}
