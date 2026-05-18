
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { OrgFilter, MonthFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import type { CommissionSummaryEmployee } from '../../../../types';

function formatAmount(value: number | undefined | null): string {
  if (value == null) return '0';
  return value.toLocaleString();
}


export default function TransferFundStatement() {
  const [data, setData] = useState<CommissionSummaryEmployee | null>(null);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [excludePayment, setExcludePayment] = useState(false);

  const fetchData = (month?: string) => {
    const targetMonth = month ?? performanceMonth;
    if (!targetMonth) return;

    // MonthFilter는 YYYY-MM, API는 YYYYMM
    const apiMonth = targetMonth.replace(/-/g, '');

    const params: Record<string, any> = {
      storeCode: getStoreCode(orgValues),
      performanceMonth: apiMonth,
      displayType: 'sum',
    };
    if (orgValues[0]) params.headquartersCode = orgValues[0];
    if (orgValues[1]) params.branchCode = orgValues[1];
    if (orgValues[2]) params.subBranchCode = orgValues[2];
    if (orgValues[3]) params.teamCode = orgValues[3];
    if (excludePayment) params.excludePayment = 'Y';

    commissionApi.getTransferFundMonthly(params as any).then((res) => {
      const raw = res.data as any;
      const result = raw?.content ?? raw ?? [];
      const list = Array.isArray(result) ? result : [];
      setData(list.length > 0 ? list[0] : null);
    });
  };

  const handleSearch = () => fetchData();

  const handleMonthQuick = (offset: number) => {
    const d = new Date();
    d.setMonth(d.getMonth() - offset);
    const month = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
    setPerformanceMonth(month);
    fetchData(month);
  };

  // ── 데이터 필드 헬퍼 ──
  const v = (key: keyof CommissionSummaryEmployee): number =>
    (data?.[key] as number) ?? 0;

  // ① 수입수수료
  const r1 = v('paidCommission');
  // ② 분담금 반영 (공제 = 환수수수료)
  const r2_pay = 0;
  const r2_ded = v('refundCommission');
  const r2 = r2_pay - r2_ded;
  // ③ 분담금 미반영
  const r3_pay = v('otherPaymentPreTax') + v('otherPaymentPreTaxGoods');
  const r3_ded = v('otherDeductionPreTax');
  const r3 = r3_pay - r3_ded;
  // ④ 과표액 합계
  const r4 = v('preTaxPayment');
  // ⑤ 세액
  const r5 = v('incomeTax') + v('residentTax') + v('vatTax');
  // ⑥ (기)공제 세액
  const r6 = 0;
  // ⑦ 세후지급액
  const r7 = v('afterTaxPayment');
  // ⑧ (기)지급정산금 = 지급보류액
  const r8 = v('holdPayment');
  // ⑨ 최종세후지급액
  const r9 = r7 - r8;
  // ⑩ 세후공제액
  const r10 = v('otherDeductionAfterTax');
  // ⑪ 최종지급액
  const r11 = v('actualPayment');

  type RowDef = {
    label: string;
    value: number;
    labelRed?: boolean;
  };

  const rows: RowDef[] = [
    { label: '\u2460 수입수수료', value: r1 },
    { label: '\u2461 분담금 반영', value: r2 },
    { label: '지급', value: r2_pay },
    { label: '공제', value: r2_ded },
    { label: '\u2462 분담금 미반영', value: r3 },
    { label: '지급', value: r3_pay },
    { label: '공제', value: r3_ded },
    { label: '(\u2460+\u2461+\u2462)\u2463 과표액 합계', value: r4 },
    { label: '\u2464 세액', value: r5 },
    { label: '\u2465 (기)공제 세액', value: r6 },
    { label: '(\u2463-\u2464+\u2465)\u2466 세후지급액', value: r7 },
    { label: '\u2467 (기)지급정산금', value: r8 },
    { label: '(\u2466-\u2467)\u2468 최종세후지급액', value: r9 },
    { label: '\u2469 세후공제액', value: r10 },
    { label: '(\u2468-\u2469)\u246A 최종지급액', value: r11, labelRed: true },
  ];

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showExcel
        showCsv
        onCsvDownload={() => exportToCsv(rows.map(r => ({ label: r.label, value: r.value })), [{ key: 'label', label: '항목명' }, { key: 'value', label: '금액' }], '이전자금명세서')}
        onExcelDownload={() => exportToExcel(rows.map(r => ({ label: r.label, value: r.value })), [{ key: 'label', label: '항목명' }, { key: 'value', label: '금액' }], '이전자금명세서')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={4} />
        </FilterRow>
        <FilterRow>
          <MonthFilter
            label="업적년월"
            value={performanceMonth}
            onChange={setPerformanceMonth}
          />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick(0)}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick(1)}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick(2)}>전전월</button>
          <CheckboxFilter label="지급제외" checked={excludePayment} onChange={setExcludePayment} />
        </FilterRow>
      </FilterArea>

      <div className="mt-1">
        <div className="page-top-bar">
          <h3>수수료 정산 금액 계산</h3>
        </div>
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

      <style>{`
        .settlement-table-wrapper {
          overflow-x: auto;
        }
        .settlement-table {
          width: 100%;
          max-width: 700px;
          border-collapse: collapse;
          font-size: 13px;
        }
        .settlement-table th,
        .settlement-table td {
          border: 1px solid var(--border-table);
          padding: 6px 10px;
        }
        .settlement-table th {
          background: var(--bg-table-head);
          color: var(--text-header);
          font-weight: 600;
          text-align: center;
        }
        .settlement-table td.right {
          text-align: right;
          font-variant-numeric: tabular-nums;
        }
        .settlement-table .stripe-row {
          background: var(--bg-secondary);
        }
        .settlement-table td.label-red {
          color: var(--color-danger);
        }
      `}</style>
    </div>
  );
}
