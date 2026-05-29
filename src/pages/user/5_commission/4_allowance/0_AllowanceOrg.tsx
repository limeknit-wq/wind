
import { useState, useEffect, useMemo, useRef } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { useOrgTreeWithRoot, orgStore, type OrgTreeNode } from '../../../../store/orgStore';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import html2canvas from 'html2canvas';
import jsPDF from 'jspdf';

function fmt(v: number | undefined | null): string {
  if (v == null || isNaN(Number(v))) return '0';
  return Number(v).toLocaleString();
}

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

  const [detailOpen, setDetailOpen] = useState(false);
  const [detailLoading, setDetailLoading] = useState(false);
  const [detailData, setDetailData] = useState<any>(null);
  const [selectedRow, setSelectedRow] = useState<any>(null);
  const [isTestMode, setIsTestMode] = useState(false);

  useEffect(() => { orgStore.fetch(); }, []);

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
      afterTaxPayDeduction: row.afterTaxPayDeduction ?? ((row.otherPaymentAfterTax || 0) + (row.otherDeductionAfterTax || 0)),
    }));
    setData(content);
    setTotalCount(res.data.totalElements || 0);
    setIsTestMode(false);
  };

  const fetchTestData = async () => {
    const treeCode = selectedOrgCode;
    const filterCode = getStoreCode(orgValues);
    const storeCode = treeCode || filterCode || undefined;
    try {
      const res = await commissionApi.getCommissionSummaryTest({
        performanceMonth: startMonth.replace(/-/g, ''),
        storeCode,
        employeeCode: employeeCode || undefined,
        activeOnly: includeTerminated ? undefined : 'Y',
      });
      const raw = res.data as any;
      const items = raw?.content ?? raw ?? [];
      const list = Array.isArray(items) ? items : [];
      const content = list.map((row: any) => ({
        ...row,
        tax: (row.incomeTax || 0) + (row.residentTax || 0),
        afterTaxPayDeduction: row.afterTaxPayDeduction ?? ((row.otherPaymentAfterTax || 0) + (row.otherDeductionAfterTax || 0)),
      }));
      setData(content);
      setTotalCount(raw?.totalElements ?? content.length);
      setIsTestMode(true);
    } catch (err: any) {
      alert('테스트 조회 실패: ' + (err?.message || '알 수 없는 오류'));
    }
  };

  const handleSearch = () => fetchData();
  const handleTreeSelect = (node: OrgTreeNode) => {
    setSelectedOrgCode(node.storeCode);
    fetchData(node.storeCode);
  };

  const handleDetailClick = async (row: any) => {
    setSelectedRow(row);
    setDetailOpen(true);
    setDetailLoading(true);
    try {
      const res = await commissionApi.getAllowanceDetail({
        performanceMonth: row.performanceMonth,
        employeeCode: row.employeeCode,
        testMode: isTestMode || undefined,
      });
      setDetailData(res.data);
    } catch { setDetailData(null); }
    finally { setDetailLoading(false); }
  };

  const columns = useMemo(() => [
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
    { key: 'afterTaxPayDeduction', label: '세후지급공제', width: 90, align: 'right' as const },
    { key: 'currentMonthRefundAmount', label: '당월환수액', width: 85, align: 'right' as const },
    { key: 'currentMonthUnrecoveredBalance', label: '환수잔액', width: 80, align: 'right' as const },
    {
      key: 'detail', label: '상세보기', width: 70,
      render: (_: any, row: any) => (
        <button style={{ padding: '1px 8px', fontSize: 11, cursor: 'pointer' }}
          onClick={(e) => { e.stopPropagation(); handleDetailClick(row); }}>상세</button>
      ),
    },
  ], []);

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
      afterTaxPayDeduction: data.reduce((s: number, r: any) => s + (Number(r.afterTaxPayDeduction) || 0), 0),
      currentMonthRefundAmount: data.reduce((s: number, r: any) => s + (Number(r.currentMonthRefundAmount) || 0), 0),
      currentMonthUnrecoveredBalance: data.reduce((s: number, r: any) => s + (Number(r.currentMonthUnrecoveredBalance) || 0), 0),
    };
  }, [data]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '수당명세서_조직')}
        onExcelDownload={() => exportToExcel(data, columns, '수당명세서_조직')}
        extraButtons={
          <button type="button" className="btn" onClick={fetchTestData}
            style={{ backgroundColor: '#ea580c', color: '#fff', border: 'none', padding: '4px 14px', borderRadius: 3, fontSize: 13, cursor: 'pointer' }}>
            조회(테스트)
          </button>
        }>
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
          <div style={{ padding: '8px 12px', backgroundColor: 'var(--bg-secondary)', borderBottom: '1px solid var(--border-primary)', fontWeight: 600, fontSize: 13 }}>조직</div>
          <div style={{ padding: '4px 12px', borderBottom: '1px solid var(--border-primary)', display: 'flex', gap: 10, fontSize: 12, alignItems: 'center' }}>
            <label style={{ display: 'flex', alignItems: 'center', gap: 3, whiteSpace: 'nowrap', cursor: 'pointer' }}>
              <input type="checkbox" checked={includeClosed} onChange={(e) => setIncludeClosed(e.target.checked)} />폐쇄
            </label>
            <label style={{ display: 'flex', alignItems: 'center', gap: 3, whiteSpace: 'nowrap', cursor: 'pointer' }}>
              <input type="checkbox" checked={includeTerminated} onChange={(e) => setIncludeTerminated(e.target.checked)} />해촉자 포함
            </label>
          </div>
          <OrgTree nodes={orgTreeWithRoot} selectedCode={selectedOrgCode} onSelect={handleTreeSelect} />
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <BasicTable columns={columns} data={data} title="수당명세서(조직)" totalCount={totalCount} footerData={footerData} />
        </div>
      </div>

      <EmployeeSearchDialog open={employeeDialogOpen} onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setEmployeeCode(emp.employeeCode)} title="사원 선택" />

      {detailOpen && (
        <AllowanceDetailModal loading={detailLoading} data={detailData}
          onClose={() => { setDetailOpen(false); setDetailData(null); }} />
      )}
    </div>
  );
}

/* ================================================================
   수수료 명세서 모달 — PDF 레이아웃 100% 재현
   ================================================================ */

const B = '1px solid #aaa';
const HEADER_BG = '#c5d9f1';
const TOTAL_BG = '#dce6f1';

const cs: Record<string, React.CSSProperties> = {
  th: { padding: '4px 6px', border: B, backgroundColor: HEADER_BG, textAlign: 'center', fontSize: 11, fontWeight: 600, whiteSpace: 'nowrap' },
  td: { padding: '4px 6px', border: B, textAlign: 'right', fontSize: 11 },
  tdL: { padding: '4px 6px', border: B, textAlign: 'left', fontSize: 11 },
  tdC: { padding: '4px 6px', border: B, textAlign: 'center', fontSize: 11 },
  foot: { padding: '4px 6px', border: B, textAlign: 'right', fontSize: 11, fontWeight: 700, backgroundColor: TOTAL_BG },
  footL: { padding: '4px 6px', border: B, textAlign: 'left', fontSize: 11, fontWeight: 700, backgroundColor: TOTAL_BG },
};

function AllowanceDetailModal({ loading, data, onClose }: { loading: boolean; data: any; onClose: () => void }) {
  const contentRef = useRef<HTMLDivElement>(null);
  const info = data?.employeeInfo || {};
  const mp = data?.monthlyPerformance || {};
  const fc: any[] = data?.fcCommission || [];
  const ov: any[] = data?.ovCommission || [];
  const other: any[] = data?.otherCommission || [];
  const calc = data?.finalCalc || {};

  const monthLabel = info.performanceMonth
    ? `${info.performanceMonth.slice(0, 4)}-${info.performanceMonth.slice(4, 6)}` : '';

  const handlePdfDownload = async () => {
    const el = contentRef.current;
    if (!el) return;
    const canvas = await html2canvas(el, { scale: 2, useCORS: true, backgroundColor: '#ffffff' });
    const imgData = canvas.toDataURL('image/png');
    const pdf = new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
    const pageW = pdf.internal.pageSize.getWidth();
    const pageH = pdf.internal.pageSize.getHeight();
    const margin = 6;
    const contentW = pageW - margin * 2;
    const contentH = (canvas.height * contentW) / canvas.width;
    if (contentH <= pageH - margin * 2) {
      pdf.addImage(imgData, 'PNG', margin, margin, contentW, contentH);
    } else {
      // 여러 페이지 처리
      const pageContentH = pageH - margin * 2;
      let srcY = 0;
      const srcPageH = (pageContentH / contentW) * canvas.width;
      while (srcY < canvas.height) {
        const sliceH = Math.min(srcPageH, canvas.height - srcY);
        const sliceCanvas = document.createElement('canvas');
        sliceCanvas.width = canvas.width;
        sliceCanvas.height = sliceH;
        const ctx = sliceCanvas.getContext('2d')!;
        ctx.drawImage(canvas, 0, srcY, canvas.width, sliceH, 0, 0, canvas.width, sliceH);
        const sliceImg = sliceCanvas.toDataURL('image/png');
        const drawH = (sliceH * contentW) / canvas.width;
        if (srcY > 0) pdf.addPage();
        pdf.addImage(sliceImg, 'PNG', margin, margin, contentW, drawH);
        srcY += sliceH;
      }
    }
    const fileName = `수수료명세서_${info.employeeName || ''}_${info.performanceMonth || ''}.pdf`;
    pdf.save(fileName);
  };

  // FC 합계 행
  const fcTotals = {
    ltNewCount: fc.reduce((s: number, r: any) => s + (r.ltNewCount || 0), 0),
    ltNewAmount: fc.reduce((s: number, r: any) => s + (r.ltNewAmount || 0), 0),
    ltMaintCount: fc.reduce((s: number, r: any) => s + (r.ltMaintCount || 0), 0),
    ltMaintAmount: fc.reduce((s: number, r: any) => s + (r.ltMaintAmount || 0), 0),
    generalCount: fc.reduce((s: number, r: any) => s + (r.generalCount || 0), 0),
    generalAmount: fc.reduce((s: number, r: any) => s + (r.generalAmount || 0), 0),
    autoCount: fc.reduce((s: number, r: any) => s + (r.autoCount || 0), 0),
    autoAmount: fc.reduce((s: number, r: any) => s + (r.autoAmount || 0), 0),
    total: fc.reduce((s: number, r: any) => s + (r.total || 0), 0),
  };

  const ovTotalCount = ov.reduce((s: number, r: any) => s + (r.count || 0), 0);
  const ovTotalAmount = ov.reduce((s: number, r: any) => s + (r.amount || 0), 0);
  const otherTotalCount = other.reduce((s: number, r: any) => s + (r.count || 0), 0);
  const otherTotalAmount = other.reduce((s: number, r: any) => s + (r.amount || 0), 0);

  const commissionTotal = data?.commissionTotal ?? 0;

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog" style={{ maxWidth: 960, width: '95vw', maxHeight: '82vh', margin: '5vh auto', display: 'flex', flexDirection: 'column', padding: 0 }}
        onClick={(e) => e.stopPropagation()}>

        {loading && <div style={{ textAlign: 'center', padding: 60, fontSize: 13 }}>조회 중...</div>}
        {!loading && !data?.result && (
          <div style={{ textAlign: 'center', padding: 60, color: '#999', fontSize: 13 }}>데이터가 없습니다.
            <button onClick={onClose} style={{ marginLeft: 12 }}>닫기</button>
          </div>
        )}
        {!loading && data?.result && (<>
          {/* ─── 상단 버튼 바 ─── */}
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, padding: '8px 16px', borderBottom: '1px solid #ddd', flexShrink: 0 }}>
            <button onClick={handlePdfDownload} style={{ padding: '4px 16px', fontSize: 12, cursor: 'pointer', borderRadius: 3 }}>PDF 다운로드</button>
            <button onClick={onClose} style={{ padding: '4px 16px', fontSize: 12, cursor: 'pointer', borderRadius: 3 }}>닫기</button>
          </div>
          {/* ─── 스크롤 영역 ─── */}
          <div style={{ overflow: 'auto', flex: 1 }}>
          <div ref={contentRef} style={{ padding: '16px 24px', backgroundColor: '#fff' }}>
            {/* ─── 타이틀 ─── */}
            <h2 style={{ textAlign: 'center', margin: '0 0 12px', fontSize: 18, fontWeight: 700, letterSpacing: 2 }}>수수료 명세서</h2>

            {/* ─── 사원정보 헤더 ─── */}
            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: 14, border: B }}>
              <tbody>
                <tr>
                  <td style={{ padding: '5px 10px', border: B, fontWeight: 700, fontSize: 12, width: '20%' }}>
                    {info.employeeName} ({info.rankName})
                  </td>
                  <td style={{ padding: '5px 10px', border: B, textAlign: 'center', fontSize: 12, width: '50%' }}>
                    소속 : {info.departmentName}
                  </td>
                  <td style={{ padding: '5px 10px', border: B, textAlign: 'center', fontWeight: 600, fontSize: 12, backgroundColor: HEADER_BG, width: '10%' }}>업적월</td>
                  <td style={{ padding: '5px 10px', border: B, textAlign: 'center', fontSize: 12, width: '20%' }}>{monthLabel}</td>
                </tr>
              </tbody>
            </table>

            {/* ─── ◎ 당월업적 ─── */}
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>◎ 당월업적</div>
            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: 12 }}>
              <thead>
                <tr>
                  <th style={{ ...cs.th, width: 60 }} rowSpan={2}>구분</th>
                  <th style={cs.th} colSpan={3}>장기</th>
                  <th style={cs.th} colSpan={2}>일반</th>
                  <th style={cs.th} colSpan={2}>자동차</th>
                </tr>
                <tr>
                  <th style={cs.th}>건수</th><th style={cs.th}>보험료</th><th style={cs.th}>환산보험료</th>
                  <th style={cs.th}>건수</th><th style={cs.th}>보험료</th>
                  <th style={cs.th}>건수</th><th style={cs.th}>보험료</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td style={cs.tdC}>신계약</td>
                  <td style={cs.td}>{fmt(mp['장기_count'])}</td>
                  <td style={cs.td}>{fmt(mp['장기_premium'])}</td>
                  <td style={cs.td}>{fmt(mp['장기_converted'])}</td>
                  <td style={cs.td}>{fmt(mp['일반_count'])}</td>
                  <td style={cs.td}>{fmt(mp['일반_premium'])}</td>
                  <td style={cs.td}>{fmt(mp['자동차_count'])}</td>
                  <td style={cs.td}>{fmt(mp['자동차_premium'])}</td>
                </tr>
              </tbody>
            </table>

            {/* ─── ◎ 모집/고객관리 수수료 ─── */}
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>◎ 모집/고객관리 수수료</div>
            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: 14 }}>
              <thead>
                <tr>
                  <th style={{ ...cs.th, width: 90 }} rowSpan={3}>보험사</th>
                  <th style={cs.th} colSpan={4}>장기</th>
                  <th style={cs.th} colSpan={2} rowSpan={2}>일반</th>
                  <th style={cs.th} colSpan={2} rowSpan={2}>자동차</th>
                  <th style={{ ...cs.th, width: 90 }} rowSpan={3}>합계</th>
                </tr>
                <tr>
                  <th style={cs.th} colSpan={2}>신계약</th>
                  <th style={cs.th} colSpan={2}>고객관리</th>
                </tr>
                <tr>
                  <th style={cs.th}>건수</th><th style={cs.th}>수수료</th>
                  <th style={cs.th}>건수</th><th style={cs.th}>수수료</th>
                  <th style={cs.th}>건수</th><th style={cs.th}>수수료</th>
                  <th style={cs.th}>건수</th><th style={cs.th}>수수료</th>
                </tr>
              </thead>
              <tbody>
                {fc.map((r: any, i: number) => (
                  <tr key={i}>
                    <td style={cs.tdC}>{r.insurerName}</td>
                    <td style={cs.td}>{fmt(r.ltNewCount)}</td><td style={cs.td}>{fmt(r.ltNewAmount)}</td>
                    <td style={cs.td}>{fmt(r.ltMaintCount)}</td><td style={cs.td}>{fmt(r.ltMaintAmount)}</td>
                    <td style={cs.td}>{fmt(r.generalCount)}</td><td style={cs.td}>{fmt(r.generalAmount)}</td>
                    <td style={cs.td}>{fmt(r.autoCount)}</td><td style={cs.td}>{fmt(r.autoAmount)}</td>
                    <td style={{ ...cs.td, fontWeight: 600 }}>{fmt(r.total)}</td>
                  </tr>
                ))}
                <tr>
                  <td style={cs.footL}>합계</td>
                  <td style={cs.foot}>{fmt(fcTotals.ltNewCount)}</td><td style={cs.foot}>{fmt(fcTotals.ltNewAmount)}</td>
                  <td style={cs.foot}>{fmt(fcTotals.ltMaintCount)}</td><td style={cs.foot}>{fmt(fcTotals.ltMaintAmount)}</td>
                  <td style={cs.foot}>{fmt(fcTotals.generalCount)}</td><td style={cs.foot}>{fmt(fcTotals.generalAmount)}</td>
                  <td style={cs.foot}>{fmt(fcTotals.autoCount)}</td><td style={cs.foot}>{fmt(fcTotals.autoAmount)}</td>
                  <td style={cs.foot}>{fmt(fcTotals.total)}</td>
                </tr>
              </tbody>
            </table>

            {/* ─── ◎ OV + ◎ 기타 수수료 (가로 배치) ─── */}
            <div style={{ display: 'flex', gap: 16, marginBottom: 6 }}>
              {/* OV */}
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>◎ OV</div>
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                  <thead>
                    <tr>
                      <th style={{ ...cs.th, width: '45%' }}>구분</th>
                      <th style={cs.th}>건수</th>
                      <th style={cs.th}>수수료</th>
                    </tr>
                  </thead>
                  <tbody>
                    {ov.map((r: any, i: number) => (
                      <tr key={i}>
                        <td style={cs.tdL}>{r.item}</td>
                        <td style={cs.td}>{fmt(r.count)}</td>
                        <td style={cs.td}>{fmt(r.amount)}</td>
                      </tr>
                    ))}
                    <tr>
                      <td style={cs.footL}>합계</td>
                      <td style={cs.foot}>{fmt(ovTotalCount)}</td>
                      <td style={cs.foot}>{fmt(ovTotalAmount)}</td>
                    </tr>
                  </tbody>
                </table>
              </div>

              {/* 기타 수수료 */}
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>◎ 기타 수수료</div>
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                  <thead>
                    <tr>
                      <th style={{ ...cs.th, width: '45%' }}>구분</th>
                      <th style={cs.th}>건수</th>
                      <th style={cs.th}>수수료</th>
                    </tr>
                  </thead>
                  <tbody>
                    {other.map((r: any, i: number) => (
                      <tr key={i}>
                        <td style={cs.tdL}>{r.item}</td>
                        <td style={cs.td}>{fmt(r.count)}</td>
                        <td style={cs.td}>{fmt(r.amount)}</td>
                      </tr>
                    ))}
                    <tr>
                      <td style={cs.footL}>합계</td>
                      <td style={cs.foot}>{fmt(otherTotalCount)}</td>
                      <td style={cs.foot}>{fmt(otherTotalAmount)}</td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>

            {/* ─── 수수료 총계 (1) ─── */}
            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: 14 }}>
              <tbody>
                <tr>
                  <td style={{ ...cs.th, textAlign: 'center', width: '70%', fontSize: 12 }}>수수료 총계 (1)</td>
                  <td style={{ ...cs.foot, width: '30%', fontSize: 13 }}>{fmt(commissionTotal)}</td>
                </tr>
              </tbody>
            </table>

            {/* ─── ◎ 최종지급액산출 ─── */}
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>◎ 최종지급액산출</div>

            {/* Row 1: 과표 ~ 세후지급공제금액 */}
            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: 0 }}>
              <thead>
                <tr>
                  <th style={cs.th} colSpan={2}>과표</th>
                  <th style={cs.th} colSpan={2}>세금</th>
                  <th style={cs.th} rowSpan={2}>세후지급액<br/><span style={{ fontSize: 9, fontWeight: 400 }}>(6)=(3)-(4)+(5)</span></th>
                  <th style={cs.th} rowSpan={2}>기지급공제<br/>(7)</th>
                  <th style={cs.th} rowSpan={2}>최종세후지급액<br/><span style={{ fontSize: 9, fontWeight: 400 }}>(8)=(6)-(7)</span></th>
                  <th style={cs.th} rowSpan={2}>세후지급공제<br/>금액 (9)</th>
                </tr>
                <tr>
                  <th style={cs.th}>예외과표 (2)</th>
                  <th style={cs.th}>과표합계<br/><span style={{ fontSize: 9, fontWeight: 400 }}>(3)=(1)+(2)</span></th>
                  <th style={cs.th}>원천세 (4)</th>
                  <th style={cs.th}>원천세기공제 (5)</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td style={cs.td}>{fmt(calc.exceptionTaxBase)}</td>
                  <td style={cs.td}>{fmt(calc.taxBaseTotal)}</td>
                  <td style={cs.td}>{fmt(calc.withholdingTax)}</td>
                  <td style={cs.td}>{fmt(calc.withholdingTaxDeduction)}</td>
                  <td style={cs.td}>{fmt(calc.afterTaxPayment)}</td>
                  <td style={cs.td}>{fmt(calc.previousPaymentDeduction)}</td>
                  <td style={{ ...cs.td, fontWeight: 600 }}>{fmt(calc.finalAfterTaxPayment)}</td>
                  <td style={cs.td}>{fmt(calc.afterTaxDeductionAmount)}</td>
                </tr>
              </tbody>
            </table>

            {/* Row 2: 미환수 수수료 + 적립금 + 실지급액 */}
            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: 12 }}>
              <thead>
                <tr>
                  <th style={cs.th} colSpan={3}>미환수 수수료</th>
                  <th style={cs.th} colSpan={3}>적립금</th>
                  <th style={cs.th} rowSpan={2}>
                    실지급액 (12)<br/>
                    <span style={{ fontSize: 9, fontWeight: 400 }}>(12)=(8)+(9)-(10)-(11)</span>
                  </th>
                </tr>
                <tr>
                  <th style={cs.th}>전월금액</th>
                  <th style={cs.th}>당월환수액 (10)</th>
                  <th style={cs.th}>잔액</th>
                  <th style={cs.th}>전월잔액</th>
                  <th style={cs.th}>당월적립 (11)</th>
                  <th style={cs.th}>적립누계</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td style={cs.td}>{fmt(calc.prevMonthUnrecovered)}</td>
                  <td style={cs.td}>{fmt(calc.currentMonthRefund)}</td>
                  <td style={cs.td}>{fmt(calc.unrecoveredBalance)}</td>
                  <td style={cs.td}>{fmt(calc.prevAccumulation)}</td>
                  <td style={cs.td}>{fmt(calc.currentAccumulation)}</td>
                  <td style={cs.td}>{fmt(calc.accumulationTotal)}</td>
                  <td style={{ ...cs.foot, fontSize: 13 }}>{fmt(calc.actualPayment)}</td>
                </tr>
              </tbody>
            </table>

          </div>
          </div>
        </>)}
      </div>
    </div>
  );
}
