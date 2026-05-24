
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';

function formatAmount(value: number | undefined | null): string {
  if (value == null) return '0';
  return value.toLocaleString();
}

type RowDef = { label: string; value: number; labelRed?: boolean };

// 수수료 명세표 컬럼
const specTableColumns = [
  { key: 'insurerType', label: '구분', width: 50 },
  { key: 'insurerName', label: '보험사', width: 100 },
  { key: 'detailType', label: '분류', width: 50 },
  { key: 'count', label: '건수', width: 60, align: 'right' as const },
  { key: 'premium', label: '월보험료', width: 100, align: 'right' as const },
  { key: 'convertedPremium', label: '환산', width: 100, align: 'right' as const },
  { key: 'commission', label: '수수료', width: 100, align: 'right' as const },
];

// 보험사 급여 상세 컬럼
const insurerDetailColumns = [
  { key: 'commissionName', label: '수수료명', width: 130 },
  { key: 'firstCommission', label: '초회지급금액', width: 110, align: 'right' as const },
  { key: 'maintenanceCommission', label: '유지지급금액', width: 110, align: 'right' as const },
  { key: 'total', label: '합계', width: 110, align: 'right' as const },
];

// 수수료 명세 상세 컬럼
const policyDetailColumns = [
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'branchName', label: '지사명', width: 90 },
  { key: 'subBranchName', label: '지점명', width: 90 },
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'contractCode', label: '계약코드', width: 70 },
  { key: 'paymentInstallment', label: '일련번호', width: 60, align: 'right' as const },
  { key: 'status', label: '상태', width: 50 },
  { key: 'monthStartType', label: '납입회차', width: 60 },
  { key: 'detailType', label: '초회구분', width: 60 },
  { key: 'category', label: '조정구분', width: 70 },
  { key: 'recruitEmployee', label: '모집사원', width: 80 },
  { key: 'collectionEmployee', label: '수금사원', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'contractorName', label: '계약자명', width: 70 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'insuranceType', label: '보종', width: 60 },
  { key: 'premium', label: '보험료', width: 85, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 85, align: 'right' as const },
  { key: 'firstCommission', label: '초회수수료', width: 85, align: 'right' as const },
  { key: 'maintenanceCommission', label: '유지수수료', width: 85, align: 'right' as const },
];

export default function TransferFundStatement() {
  // 패널 1: 정산표
  const [rows, setRows] = useState<RowDef[]>([]);
  // 패널 2: 수수료 명세표
  const [specData, setSpecData] = useState<any[]>([]);
  // 패널 3: 보험사 급여 상세
  const [insurerData, setInsurerData] = useState<any[]>([]);
  const [selectedInsurer, setSelectedInsurer] = useState('');
  // 패널 4: 수수료 명세 상세
  const [policyData, setPolicyData] = useState<any[]>([]);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [excludePayment, setExcludePayment] = useState(false);

  const fetchData = (month?: string) => {
    const targetMonth = month ?? performanceMonth;
    if (!targetMonth) return;

    const apiMonth = targetMonth.replace(/-/g, '');
    const storeCode = getStoreCode(orgValues) || '0000000010';

    // 패널 1: 정산표
    commissionApi.getTransferFundSummary({ performanceMonth: apiMonth, storeCode })
      .then((res) => {
        const content = (res.data as any)?.content ?? [];
        if (!Array.isArray(content) || content.length === 0) { setRows([]); return; }
        setRows(content.map((item: any) => ({
          label: (item['항목상세'] || item['항목명'] || '').trim(),
          value: parseInt(item['금액'] || '0', 10),
          labelRed: (item['항목명'] || '').includes('최종지급액'),
        })));
      }).catch(() => setRows([]));

    // 패널 2: 수수료 명세표
    commissionApi.getTransferFundSpecTable({ performanceMonth: apiMonth, storeCode })
      .then((res) => {
        const data = (res.data as any)?.content ?? [];
        // 보험사코드 → 보험사명 변환
        setSpecData(data.map((r: any) => ({
          ...r,
          insurerName: INSURANCE_NAME_MAP[r.partnerCompany] ?? r.partnerCompany ?? '',
        })));
      }).catch(() => setSpecData([]));

    // 패널 3, 4 초기화
    setInsurerData([]);
    setPolicyData([]);
    setSelectedInsurer('');
  };

  const handleSpecRowClick = (row: any) => {
    if (!row.partnerCompany) return;
    const apiMonth = performanceMonth.replace(/-/g, '');
    const storeCode = getStoreCode(orgValues) || '0000000010';
    setSelectedInsurer(row.partnerCompany);

    // 패널 3: 보험사 급여 상세
    commissionApi.getTransferFundInsurerDetail({
      performanceMonth: apiMonth, storeCode, partnerCompany: row.partnerCompany,
    }).then((res) => {
      setInsurerData((res.data as any)?.content ?? []);
    }).catch(() => setInsurerData([]));

    // 패널 4: 수수료 명세 상세
    commissionApi.getTransferFundPolicyDetail({
      performanceMonth: apiMonth, storeCode, partnerCompany: row.partnerCompany,
    }).then((res) => {
      setPolicyData((res.data as any)?.content ?? []);
    }).catch(() => setPolicyData([]));
  };

  const handleSearch = () => fetchData();

  const handleMonthQuick = (offset: number) => {
    const d = new Date();
    d.setMonth(d.getMonth() - offset);
    const month = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
    setPerformanceMonth(month);
    fetchData(month);
  };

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

      {/* 상단: 정산표(좌) + 명세표(우) */}
      <div style={{ display: 'flex', gap: 16, marginTop: 8 }}>
        {/* 패널 1: 수수료 정산 금액 계산 */}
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
                  <tr key={idx} className={idx % 2 === 1 ? 'stripe-row' : ''}>
                    <td className={row.labelRed ? 'right label-red' : 'right'}>{row.label}</td>
                    <td className="right">{formatAmount(row.value)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* 우측: 명세표 + 보험사 급여 상세 */}
        <div style={{ flex: 1, minWidth: 0 }}>
          <DataTable
            columns={specTableColumns}
            data={specData}
            title={`수수료 명세표`}
            totalCount={specData.length}
            onRowClick={handleSpecRowClick}
          />
          {selectedInsurer && (
            <div style={{ marginTop: 12 }}>
              <DataTable
                columns={insurerDetailColumns}
                data={insurerData}
                title={`보험사 급여 상세 (${selectedInsurer})`}
                totalCount={insurerData.length}
              />
            </div>
          )}
        </div>
      </div>

      {/* 하단: 수수료 명세 상세 */}
      {policyData.length > 0 && (
        <div style={{ marginTop: 12 }}>
          <DataTable
            columns={policyDetailColumns}
            data={policyData}
            title={`수수료 명세 상세 (${selectedInsurer})`}
            totalCount={policyData.length}
          />
        </div>
      )}

      <style>{`
        .settlement-table-wrapper { overflow-x: auto; }
        .settlement-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .settlement-table th, .settlement-table td { border: 1px solid var(--border-table); padding: 6px 10px; }
        .settlement-table th { background: var(--bg-table-head); color: var(--text-header); font-weight: 600; text-align: center; }
        .settlement-table td.right { text-align: right; font-variant-numeric: tabular-nums; }
        .settlement-table .stripe-row { background: var(--bg-secondary); }
        .settlement-table td.label-red { color: var(--color-danger); }
      `}</style>
    </div>
  );
}
