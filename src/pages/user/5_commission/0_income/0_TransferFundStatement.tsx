
import { useState, useRef, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, CheckboxFilter } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';

function formatAmount(value: number | undefined | null): string {
  if (value == null) return '0';
  return value.toLocaleString();
}

type RowDef = { label: string; value: number; labelRed?: boolean; itemName?: string };

// 수수료 명세표 컬럼 (스크린샷: 구분, 보험사, 분류, 건수, 월보험료, 환산, 수수료)
const specTableColumns = [
  { key: 'insurerType', label: '구분', width: 50 },
  { key: 'insurerName', label: '보험사', width: 100 },
  { key: 'detailType', label: '분류', width: 50 },
  { key: 'count', label: '건수', width: 60, align: 'right' as const },
  { key: 'premium', label: '월보험료', width: 100, align: 'right' as const },
  { key: 'convertedPremium', label: '환산', width: 100, align: 'right' as const },
  { key: 'commission', label: '수수료', width: 100, align: 'right' as const },
];

// 보험사 급여 상세 컬럼 (txt: 수수료명, 초회지급액, 유지지급액, 합계)
const insurerDetailColumns = [
  { key: 'commissionName', label: '수수료명', width: 150 },
  { key: 'firstCommission', label: '초회지급액', width: 120, align: 'right' as const },
  { key: 'maintenanceCommission', label: '유지지급액', width: 120, align: 'right' as const },
  { key: 'total', label: '합계', width: 120, align: 'right' as const },
];

// 수수료 명세 상세(증권별) 컬럼 — txt 기준 44컬럼
// Pay_증권번호별수수료 기본 + Pay_{보험사명} 동적 수수료 컬럼
const policyDetailColumns = [
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'branchName', label: '지사명', width: 90 },
  { key: 'subBranchName', label: '지점명', width: 90 },
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 110 },
  { key: 'contractCode', label: '계약코드', width: 70 },
  { key: 'paymentInstallment', label: '일련번호', width: 60 },
  { key: 'status', label: '상태', width: 50 },
  { key: 'monthStartType', label: '납입회차', width: 60 },
  { key: 'detailType', label: '초회구분', width: 60 },
  { key: 'organizationName', label: '조직명', width: 90 },
  { key: 'recruitEmployee', label: '모집사원', width: 80 },
  { key: 'collectionEmployee', label: '수금사원', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 80 },
  { key: 'contractorName', label: '계약자명', width: 70 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'productName', label: '상품명', width: 100 },
  { key: 'insuranceType', label: '보종', width: 50 },
  { key: 'premium', label: '보험료', width: 90, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 90, align: 'right' as const },
  { key: '효율성적', label: '효율성적', width: 80, align: 'right' as const },
  { key: 'DGAP', label: 'DGAP', width: 70, align: 'right' as const },
  { key: 'lastPaymentDate', label: '최종납입일', width: 80 },
  { key: '고객설계', label: '고객설계', width: 80, align: 'right' as const },
  { key: '장기제휴가산', label: '장기제휴가산', width: 90, align: 'right' as const },
  { key: '고객서비스', label: '고객서비스', width: 80, align: 'right' as const },
  { key: '고객서비스재지급', label: '고객서비스재지급', width: 100, align: 'right' as const },
  { key: '성과', label: '성과', width: 70, align: 'right' as const },
  { key: '퀄리티', label: '퀄리티', width: 70, align: 'right' as const },
  { key: '오버라이딩', label: '오버라이딩', width: 90, align: 'right' as const },
  { key: '로얄오피스', label: '로얄오피스', width: 90, align: 'right' as const },
  { key: 'OA', label: 'OA', width: 70, align: 'right' as const },
  { key: '환수', label: '환수', width: 70, align: 'right' as const },
  { key: '선지급수당환수', label: '선지급수당환수', width: 100, align: 'right' as const },
  { key: '합계', label: '합계', width: 90, align: 'right' as const },
  { key: '지급용_운영커미션', label: '지급용_운영커미션', width: 110, align: 'right' as const },
  { key: '고성과우대', label: '고성과우대', width: 80, align: 'right' as const },
  { key: '유지성과수수료', label: '유지성과수수료', width: 100, align: 'right' as const },
  { key: '파트너GA수수료', label: '파트너GA수수료', width: 100, align: 'right' as const },
  { key: 'category', label: '구분', width: 60 },
  { key: 'detailCategory', label: '상세구분', width: 70 },
  { key: 'ledgerTableName', label: '원장테이블명', width: 100 },
  { key: 'remarks', label: '비고', width: 100 },
  { key: 'registrar', label: '등록자', width: 80 },
  { key: 'systemDate', label: '시스템일자', width: 100 },
];

// 예외처리 항목 상세 컬럼 — 기본 (② 분담금 반영/미반영, ⑦⑧⑨⑪ 세후지급액/기지급정산금/최종세후지급액/최종지급액)
const exceptionDetailColumns = [
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'paymentDeductionItem', label: '지급_공제항목', width: 150 },
  { key: 'paymentAmount', label: '지급액', width: 100, align: 'right' as const },
  { key: 'deductionAmount', label: '공제액', width: 100, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'branchName', label: '지사명', width: 80 },
  { key: 'subBranchName', label: '지점명', width: 80 },
];

// ⑥ (기)공제 세액 항목 상세 컬럼 — txt: 지급액(과표), 세액 공제액
const exceptionTaxDetailColumns = [
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'paymentDeductionItem', label: '지급_공제항목', width: 150 },
  { key: 'paymentAmount', label: '지급액(과표)', width: 100, align: 'right' as const },
  { key: 'deductionAmount', label: '세액 공제액', width: 100, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'branchName', label: '지사명', width: 80 },
  { key: 'subBranchName', label: '지점명', width: 80 },
];

// ⑩ 세후공제액 항목 상세 컬럼 — txt: (빈컬럼), 세후공제액, no 증권번호
const exceptionAfterTaxColumns = [
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'paymentDeductionItem', label: '지급_공제항목', width: 150 },
  { key: '_blank', label: '', width: 100 },
  { key: 'deductionAmount', label: '세후공제액', width: 100, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'branchName', label: '지사명', width: 80 },
  { key: 'subBranchName', label: '지점명', width: 80 },
];

// 클릭 가능한 예외처리 항목 행들 (idx → itemName 매핑)
const EXCEPTION_ITEM_MAP: Record<number, string> = {
  1: '분담금반영',
  2: '분담금반영_지급',
  3: '분담금반영_공제',
  4: '분담금미반영',
  5: '분담금미반영_지급',
  6: '분담금미반영_공제',
  9: '기공제_소득세_주민세',
  11: '기지급정산금',
  13: '세후공제액',
};

// 계산행 (클릭 무시)
const CALC_ROWS = new Set([7, 8, 10, 12, 14]);

export default function TransferFundStatement() {
  const [toastVisible, setToastVisible] = useState(false);
  const toastTimer = useRef<ReturnType<typeof setTimeout>>();
  const copyCell = (text: string) => {
    if (!text) return;
    navigator.clipboard.writeText(text);
    clearTimeout(toastTimer.current);
    setToastVisible(true);
    toastTimer.current = setTimeout(() => setToastVisible(false), 1500);
  };

  // 정산표
  const [rows, setRows] = useState<RowDef[]>([]);
  // 명세표 (백그라운드 로드)
  const [specData, setSpecData] = useState<any[]>([]);
  const [specLoading, setSpecLoading] = useState(false);

  // 드릴다운 상태
  const [selectedRowIdx, setSelectedRowIdx] = useState<number | null>(null);
  const [selectedInsurer, setSelectedInsurer] = useState<string | null>(null);
  const [selectedInsurerName, setSelectedInsurerName] = useState('');
  const [insurerDetail, setInsurerDetail] = useState<any[]>([]);
  const [policyDetail, setPolicyDetail] = useState<any[]>([]);
  const [exceptionDetail, setExceptionDetail] = useState<any[]>([]);
  const [detailLoading, setDetailLoading] = useState(false);
  const [selectedRowLabel, setSelectedRowLabel] = useState('');

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState(() => {
    const d = new Date();
    d.setMonth(d.getMonth() - 1);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
  });
  const [excludePayment, setExcludePayment] = useState(false);

  const buildOrgParams = () => {
    const params: { headquartersCode?: string; branchCode?: string; subBranchCode?: string } = {};
    if (orgValues[0]) params.headquartersCode = orgValues[0];
    if (orgValues[1]) params.branchCode = orgValues[1];
    if (orgValues[2]) params.subBranchCode = orgValues[2];
    return params;
  };

  const getApiMonth = () => performanceMonth.replace(/-/g, '');

  const applyExcludePayment = (rows: RowDef[]): RowDef[] => {
    const r = rows.map(r => ({ ...r }));
    const r1 = r[0].value;
    for (let i = 1; i <= 6; i++) r[i].value = 0;
    r[7].value = r1;
    const incomeTax = Math.floor(r1 * 3 / 1000) * 10;
    const residentTax = Math.floor(r1 * 3 / 10000) * 10;
    r[8].value = incomeTax + residentTax;
    r[9].value = 0;
    r[10].value = r[7].value - r[8].value + r[9].value;
    r[11].value = 0;
    r[12].value = r[10].value - r[11].value;
    r[13].value = 0;
    r[14].value = r[12].value - r[13].value;
    return r;
  };

  const resetDrilldown = () => {
    setSelectedRowIdx(null);
    setSelectedRowLabel('');
    setSelectedInsurer(null);
    setSelectedInsurerName('');
    setInsurerDetail([]);
    setPolicyDetail([]);
    setExceptionDetail([]);
  };

  const fetchData = (month?: string) => {
    const targetMonth = month ?? performanceMonth;
    if (!targetMonth) return;
    const apiMonth = targetMonth.replace(/-/g, '');
    const orgParams = buildOrgParams();
    resetDrilldown();

    // 정산표
    commissionApi.getTransferFundSummary({ performanceMonth: apiMonth, ...orgParams })
      .then((res) => {
        const content = (res.data as any)?.content ?? [];
        if (!Array.isArray(content) || content.length === 0) { setRows([]); return; }
        let mapped = content.map((item: any) => ({
          label: (item['항목상세'] || item['항목명'] || '').trim(),
          value: parseInt(item['금액'] || '0', 10),
          labelRed: (item['항목명'] || '').includes('최종지급액'),
          itemName: item['항목명'] || '',
        }));
        if (excludePayment && mapped.length === 15) {
          mapped = applyExcludePayment(mapped);
        }
        setRows(mapped);
      }).catch(() => setRows([]));

    // 명세표 프리로드
    setSpecLoading(true);
    setSpecData([]);
    commissionApi.getTransferFundSpecTable({ performanceMonth: apiMonth, ...orgParams })
      .then((res) => {
        const data = (res.data as any)?.content ?? [];
        setSpecData(data.map((r: any) => ({
          ...r,
          insurerName: INSURANCE_NAME_MAP[r.partnerCompany] ?? r.partnerCompany ?? '',
        })));
      })
      .catch(() => setSpecData([]))
      .finally(() => setSpecLoading(false));
  };

  // 정산표 행 클릭
  const handleSettlementRowClick = (idx: number) => {
    if (CALC_ROWS.has(idx)) return;
    if (idx === 0) {
      setSelectedRowIdx(0);
      setSelectedRowLabel('수입수수료');
      setSelectedInsurer(null);
      setSelectedInsurerName('');
      setInsurerDetail([]);
      setPolicyDetail([]);
      setExceptionDetail([]);
    } else if (EXCEPTION_ITEM_MAP[idx]) {
      const itemName = EXCEPTION_ITEM_MAP[idx];
      setSelectedRowIdx(idx);
      setSelectedRowLabel(rows[idx]?.label || itemName);
      setSelectedInsurer(null);
      setInsurerDetail([]);
      setPolicyDetail([]);
      setDetailLoading(true);
      commissionApi.getTransferFundExceptionDetail({
        performanceMonth: getApiMonth(),
        ...buildOrgParams(),
        itemName,
      }).then((res) => {
        setExceptionDetail((res.data as any)?.content ?? []);
      }).catch(() => setExceptionDetail([]))
        .finally(() => setDetailLoading(false));
    }
  };

  // 명세표 행 클릭 → 보험사 상세 + 증권별 상세
  const handleSpecRowClick = (row: any) => {
    const pc = row.partnerCompany;
    if (!pc) return;
    const fmType = row.detailType as string | undefined; // 유지 or 초회
    setSelectedInsurer(pc);
    setSelectedInsurerName(INSURANCE_NAME_MAP[pc] ?? pc);
    setDetailLoading(true);
    const apiMonth = getApiMonth();
    const orgParams = buildOrgParams();
    Promise.all([
      commissionApi.getTransferFundInsurerDetail({ performanceMonth: apiMonth, ...orgParams, partnerCompany: pc }),
      commissionApi.getTransferFundPolicyDetail({ performanceMonth: apiMonth, ...orgParams, partnerCompany: pc, firstMaintType: fmType }),
    ]).then(([insurerRes, policyRes]) => {
      setInsurerDetail((insurerRes.data as any)?.content ?? []);
      setPolicyDetail((policyRes.data as any)?.content ?? []);
    }).catch(() => {
      setInsurerDetail([]);
      setPolicyDetail([]);
    }).finally(() => setDetailLoading(false));
  };

  const handleSearch = () => fetchData();
  const handleMonthQuick = (offset: number) => {
    const d = new Date();
    d.setMonth(d.getMonth() - offset);
    const month = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
    setPerformanceMonth(month);
    fetchData(month);
  };

  const isClickableRow = (idx: number) => idx === 0 || !!EXCEPTION_ITEM_MAP[idx];

  // 예외처리 항목별 컬럼 선택 (⑥: 세액, ⑩: 세후공제액, 기본: 나머지)
  const getExceptionColumns = () => {
    if (selectedRowIdx === 9) return exceptionTaxDetailColumns;        // ⑥ (기)공제 세액
    if (selectedRowIdx === 13) return exceptionAfterTaxColumns;        // ⑩ 세후공제액
    return exceptionDetailColumns;                                      // 기본
  };

  // ── 하단 합계 행 계산 ──
  const specFooter = useMemo(() => {
    if (!specData.length) return undefined;
    return {
      insurerType: '', insurerName: '합계', detailType: '',
      count: specData.reduce((s, r) => s + (Number(r.count) || 0), 0),
      premium: specData.reduce((s, r) => s + (Number(r.premium) || 0), 0),
      convertedPremium: specData.reduce((s, r) => s + (Number(r.convertedPremium) || 0), 0),
      commission: specData.reduce((s, r) => s + (Number(r.commission) || 0), 0),
    };
  }, [specData]);

  const insurerFooter = useMemo(() => {
    if (!insurerDetail.length) return undefined;
    return {
      commissionName: '합계',
      firstCommission: insurerDetail.reduce((s, r) => s + (Number(r.firstCommission) || 0), 0),
      maintenanceCommission: insurerDetail.reduce((s, r) => s + (Number(r.maintenanceCommission) || 0), 0),
      total: insurerDetail.reduce((s, r) => s + (Number(r.total) || 0), 0),
    };
  }, [insurerDetail]);

  const policyFooter = useMemo(() => {
    if (!policyDetail.length) return undefined;
    const numKeys = policyDetailColumns.filter(c => c.align === 'right').map(c => c.key);
    // 납입회차(monthStartType)도 합산 대상
    const sumKeys = [...numKeys, 'monthStartType', 'paymentInstallment'];
    const footer: Record<string, any> = { employeeName: '합계' };
    for (const key of new Set(sumKeys)) {
      footer[key] = policyDetail.reduce((s, r) => s + (Number(r[key]) || 0), 0);
    }
    return footer;
  }, [policyDetail]);

  const exceptionFooter = useMemo(() => {
    if (!exceptionDetail.length) return undefined;
    const cols = getExceptionColumns();
    const footer: Record<string, any> = { employeeName: '합계' };
    for (const col of cols) {
      if (col.align === 'right') {
        footer[col.key] = exceptionDetail.reduce((s, r) => s + (Number(r[col.key]) || 0), 0);
      }
    }
    return footer;
  }, [exceptionDetail, selectedRowIdx]);

  // ① 클릭 상태인지
  const showSpecMode = selectedRowIdx === 0;
  // 예외처리 클릭 상태인지
  const showExceptionMode = selectedRowIdx !== null && EXCEPTION_ITEM_MAP[selectedRowIdx] !== undefined;

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showExcel showCsv
        onCsvDownload={() => exportToCsv(rows.map(r => ({ label: r.label, value: r.value })), [{ key: 'label', label: '항목명' }, { key: 'value', label: '금액' }], '이전자금명세서')}
        onExcelDownload={() => exportToExcel(rows.map(r => ({ label: r.label, value: r.value })), [{ key: 'label', label: '항목명' }, { key: 'value', label: '금액' }], '이전자금명세서')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={4} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick(0)}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick(1)}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick(2)}>전전월</button>
          <CheckboxFilter label="지급제외" checked={excludePayment} onChange={setExcludePayment} />
        </FilterRow>
      </FilterArea>

      {/* 상단: 정산표(좌) + 명세표/보험사상세(우) */}
      <div style={{ display: 'flex', gap: 16, marginTop: 8 }}>
        {/* 좌: 수수료 정산 금액 계산 */}
        <div style={{ flex: '0 0 500px' }}>
          <div className="page-top-bar"><h3>수수료 정산 금액 계산</h3></div>
          <div className="settlement-table-wrapper">
            <table className="settlement-table">
              <thead>
                <tr>
                  <th>항목명&nbsp;&nbsp;(클릭=&gt;상세)</th>
                  <th style={{ width: 200 }}>금액</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((row, idx) => (
                  <tr
                    key={idx}
                    className={
                      (idx % 2 === 1 ? 'stripe-row ' : '') +
                      (selectedRowIdx === idx ? 'selected-row ' : '') +
                      (isClickableRow(idx) ? 'clickable-row' : '')
                    }
                    onClick={() => isClickableRow(idx) && handleSettlementRowClick(idx)}
                  >
                    <td className={row.labelRed ? 'right label-red' : 'right'} onDoubleClick={() => copyCell(row.label)}>{row.label}</td>
                    <td className="right" onDoubleClick={() => copyCell(formatAmount(row.value))}>{formatAmount(row.value)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* 우: ① 클릭 → 명세표 + 보험사 급여 상세 / ②~⑩ 클릭 → 예외처리 상세 */}
        {showSpecMode && (
          <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
            {specLoading ? (
              <div className="spec-loading-area">
                <div className="page-top-bar"><h3>수수료 명세표</h3></div>
                <div className="spec-spinner-wrap">
                  <div className="spec-spinner" />
                  <span>조회 중...</span>
                </div>
              </div>
            ) : (
              <BasicTable
                columns={specTableColumns}
                data={specData}
                title="수수료 명세표"
                totalCount={specData.length}
                height={300}
                onRowClick={handleSpecRowClick}
                footerData={specFooter}
              />
            )}
            {selectedInsurer && (
              detailLoading ? (
                <div className="spec-loading-area">
                  <div className="spec-spinner-wrap">
                    <div className="spec-spinner" />
                    <span>상세 조회 중...</span>
                  </div>
                </div>
              ) : (
                <BasicTable
                  columns={insurerDetailColumns}
                  data={insurerDetail}
                  title={`보험사 급여 상세 [총 ${insurerDetail.length} 건]`}
                  totalCount={insurerDetail.length}
                  height={250}
                  footerData={insurerFooter}
                />
              )
            )}
          </div>
        )}

        {showExceptionMode && (
          <div style={{ flex: 1, minWidth: 0 }}>
            {detailLoading ? (
              <div className="spec-loading-area">
                <div className="page-top-bar"><h3>{selectedRowLabel} 상세</h3></div>
                <div className="spec-spinner-wrap">
                  <div className="spec-spinner" />
                  <span>조회 중...</span>
                </div>
              </div>
            ) : (
              <BasicTable
                columns={getExceptionColumns()}
                data={exceptionDetail}
                title={`항목별 상세 [총 ${exceptionDetail.length} 건]`}
                totalCount={exceptionDetail.length}
                height={500}
                footerData={exceptionFooter}
              />
            )}
          </div>
        )}
      </div>

      {/* 하단: 수수료 명세 상세 (전체 폭, 보험사 선택 시에만) */}
      {showSpecMode && selectedInsurer && !detailLoading && (
        <div style={{ marginTop: 12 }}>
          <BasicTable
            columns={policyDetailColumns}
            data={policyDetail}
            title={`수수료 명세 상세 [총 ${policyDetail.length} 건]`}
            totalCount={policyDetail.length}
            height={350}
            footerData={policyFooter}
          />
        </div>
      )}

      <style>{`
        .settlement-table-wrapper { overflow-x: auto; }
        .settlement-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .settlement-table th, .settlement-table td { border: 1px solid var(--border-table); padding: 6px 10px; }
        .settlement-table th { background: var(--bg-table-head); color: var(--text-primary); font-weight: 600; text-align: center; }
        .settlement-table td.right { text-align: right; font-variant-numeric: tabular-nums; }
        .settlement-table .stripe-row { background: var(--bg-secondary); }
        .settlement-table td.label-red { color: var(--color-danger); }
        .settlement-table .clickable-row { cursor: pointer; }
        .settlement-table .clickable-row:hover { background: var(--bg-hover, #f0f4ff); }
        .settlement-table .selected-row { background: var(--bg-selected, #dbeafe) !important; }
        .spec-loading-area { border: 1px solid var(--border-table); border-radius: 4px; }
        .spec-spinner-wrap {
          display: flex; align-items: center; justify-content: center; gap: 10px;
          padding: 32px 0; color: var(--text-secondary); font-size: 13px;
        }
        .spec-spinner {
          width: 20px; height: 20px;
          border: 3px solid #e5e7eb; border-top-color: var(--accent);
          border-radius: 50%;
          animation: spec-spin 0.8s linear infinite;
        }
        @keyframes spec-spin { to { transform: rotate(360deg); } }
      `}</style>
      {toastVisible && (
        <div style={{
          position: 'fixed', bottom: 32, left: '50%', transform: 'translateX(-50%)',
          background: '#323232', color: '#fff', padding: '8px 20px',
          borderRadius: 6, fontSize: 13, zIndex: 9999, pointerEvents: 'none',
        }}>
          복사되었습니다
        </div>
      )}
    </div>
  );
}
