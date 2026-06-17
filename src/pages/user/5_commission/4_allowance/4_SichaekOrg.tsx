
import { useState, useEffect, useMemo, useRef } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { useOrgTreeWithRoot, orgStore, type OrgTreeNode } from '../../../../store/orgStore';
import megaLogo from '../../../../assets/mega_logo.png';
import megaWatermark from '../../../../assets/mega_logo_water_mark.png';
import html2canvas from 'html2canvas';
import jsPDF from 'jspdf';

/** contentRef 영역을 A4 가로 1장에 비율 유지하며 꽉 차게 축소하여 PDF 저장 */
async function downloadSinglePagePdf(el: HTMLElement, fileName: string) {
  const canvas = await html2canvas(el, { scale: 2, useCORS: true, backgroundColor: '#ffffff' });
  const imgData = canvas.toDataURL('image/jpeg', 0.85);
  const pdf = new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4', compress: true });
  const pageW = pdf.internal.pageSize.getWidth();
  const pageH = pdf.internal.pageSize.getHeight();
  const margin = 6;
  const availW = pageW - margin * 2;
  const availH = pageH - margin * 2;
  // 가로/세로 중 더 빡빡한 비율로 축소 → 1장 안에 전체가 들어오게
  const ratio = Math.min(availW / canvas.width, availH / canvas.height);
  const imgW = canvas.width * ratio;
  const imgH = canvas.height * ratio;
  const x = (pageW - imgW) / 2;
  const y = (pageH - imgH) / 2;
  pdf.addImage(imgData, 'JPEG', x, y, imgW, imgH);
  pdf.save(fileName);
}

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

const SC_ACCENT = '#ea580c';
const SC_LABEL = '#6b7280';

function SichaekDetailModal({ loading, data, onClose }: { loading: boolean; data: any; onClose: () => void }) {
  const rows: any[] = data?.content ?? [];
  const contentRef = useRef<HTMLDivElement>(null);

  const handlePdfDownload = async () => {
    if (!contentRef.current) return;
    const fileName = `시책명세서_${data?.employeeName || ''}_${data?.performanceMonth || ''}.pdf`;
    await downloadSinglePagePdf(contentRef.current, fileName);
  };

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

  const monthLabelKo = data?.performanceMonth
    ? `${data.performanceMonth.slice(0, 4)}년 ${data.performanceMonth.slice(4, 6)}월` : '';

  // 요약 합계 (건수 / 보험료 / 환산보험료 / 지급수수료)
  const totals = useMemo(() => ({
    count: rows.length,
    premium: rows.reduce((s: number, r: any) => s + (Number(r.premium) || 0), 0),
    converted: rows.reduce((s: number, r: any) => s + (Number(r.convertedPremium) || 0), 0),
    paid: rows.reduce((s: number, r: any) => s + (Number(r.paidCommission) || 0), 0),
  }), [rows]);

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div style={{
          maxWidth: 1200, width: '95vw', maxHeight: '85vh', margin: '4vh auto',
          display: 'flex', flexDirection: 'column', padding: 0,
          backgroundColor: '#fff', color: '#1f2937',
          borderRadius: 8, boxShadow: '0 8px 32px rgba(0,0,0,0.2)',
        }}
        onClick={(e) => e.stopPropagation()}>

        {/* ─── 상단 버튼 바 (수수료명세서 디자인) ─── */}
        <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, padding: '12px 20px', borderBottom: '1px solid #eee', flexShrink: 0 }}>
          <button type="button"
            onClick={handlePdfDownload}
            disabled={rows.length === 0}
            style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '8px 16px', fontSize: 13, fontWeight: 600, color: '#344054', background: '#fff', border: '1px solid #d0d5dd', borderRadius: 10, boxShadow: '0 1px 2px rgba(16,24,40,0.05)', cursor: rows.length === 0 ? 'not-allowed' : 'pointer', opacity: rows.length === 0 ? 0.5 : 1 }}>
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" /><polyline points="7 10 12 15 17 10" /><line x1="12" y1="15" x2="12" y2="3" />
            </svg>
            PDF 다운로드
          </button>
          <button type="button"
            onClick={() => exportToExcel(rows, detailColumns, `시책명세서_${data?.employeeName || ''}_${data?.performanceMonth || ''}`)}
            disabled={rows.length === 0}
            style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '8px 16px', fontSize: 13, fontWeight: 600, color: '#344054', background: '#fff', border: '1px solid #d0d5dd', borderRadius: 10, boxShadow: '0 1px 2px rgba(16,24,40,0.05)', cursor: rows.length === 0 ? 'not-allowed' : 'pointer', opacity: rows.length === 0 ? 0.5 : 1 }}>
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" /><polyline points="7 10 12 15 17 10" /><line x1="12" y1="15" x2="12" y2="3" />
            </svg>
            엑셀
          </button>
          <button type="button" onClick={onClose}
            style={{ display: 'inline-flex', alignItems: 'center', padding: '8px 18px', fontSize: 13, fontWeight: 600, color: '#fff', background: SC_ACCENT, border: `1px solid ${SC_ACCENT}`, borderRadius: 10, boxShadow: '0 1px 2px rgba(234,88,12,0.25)', cursor: 'pointer' }}>
            닫기
          </button>
        </div>

        {loading && <div style={{ textAlign: 'center', padding: 60, fontSize: 13 }}>조회 중...</div>}
        {!loading && rows.length === 0 && (
          <div style={{ textAlign: 'center', padding: 60, color: '#999', fontSize: 13 }}>데이터가 없습니다.</div>
        )}
        {!loading && rows.length > 0 && (
          <div style={{ overflow: 'auto', flex: 1 }}>
          <div ref={contentRef} style={{
            padding: '18px 24px 24px', backgroundColor: '#fff',
            backgroundImage: `url(${megaWatermark})`, backgroundRepeat: 'no-repeat',
            backgroundPosition: 'center', backgroundSize: '460px auto',
          }}>
            {/* ─── 헤더: 로고 + 타이틀 + 사원정보 ─── */}
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', borderBottom: '1px solid #e6e8ec', paddingBottom: 14, marginBottom: 16 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                <img src={megaLogo} alt="MEGA" style={{ height: 30, width: 'auto', display: 'block' }} />
                <h2 style={{ margin: 0, fontSize: 20, fontWeight: 800 }}>시책 명세서</h2>
              </div>
              <div style={{ fontSize: 12, color: '#374151', textAlign: 'right' }}>
                <span style={{ fontWeight: 700, marginRight: 8 }}>{data?.employeeName || ''} ({data?.employeeCode || ''})</span>
                <span style={{ color: SC_LABEL }}>{monthLabelKo}</span>
              </div>
            </div>

            {/* ─── 요약 카드 ─── */}
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', border: '1px solid #eadfce', borderRadius: 8, overflow: 'hidden', marginBottom: 18 }}>
              {[
                { label: '건수', value: `${totals.count.toLocaleString()}건`, color: '#111827' },
                { label: '보험료', value: `${fmt(totals.premium)}원`, color: '#111827' },
                { label: '환산보험료', value: `${fmt(totals.converted)}원`, color: '#111827' },
                { label: '지급수수료', value: `${fmt(totals.paid)}원`, color: '#16a34a' },
              ].map((c, i) => (
                <div key={c.label} style={{ padding: '12px 16px', borderRight: i !== 3 ? '1px solid #eadfce' : undefined, background: '#fbf6ee' }}>
                  <div style={{ fontSize: 11, color: SC_LABEL, marginBottom: 6 }}>{c.label}</div>
                  <div style={{ fontSize: 16, fontWeight: 700, color: c.color }}>{c.value}</div>
                </div>
              ))}
            </div>

            {/* ─── 상세 내역 ─── */}
            <div style={{ fontSize: 13, fontWeight: 700, color: '#111827', margin: '4px 0 8px' }}>상세 내역</div>
            <BasicTable columns={detailColumns} data={rows} totalCount={rows.length} footerData={footerData} pageSize={1000} />
          </div>
          </div>
        )}
      </div>
    </div>
  );
}
