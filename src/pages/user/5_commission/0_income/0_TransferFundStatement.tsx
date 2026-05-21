
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { OrgFilter, MonthFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

function formatAmount(value: number | undefined | null): string {
  if (value == null) return '0';
  return value.toLocaleString();
}

type RowDef = {
  label: string;
  value: number;
  labelRed?: boolean;
};

export default function TransferFundStatement() {
  const [rows, setRows] = useState<RowDef[]>([]);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [excludePayment, setExcludePayment] = useState(false);

  const fetchData = (month?: string) => {
    const targetMonth = month ?? performanceMonth;
    if (!targetMonth) return;

    const apiMonth = targetMonth.replace(/-/g, '');
    const storeCode = getStoreCode(orgValues) || '0000000010';

    commissionApi.getTransferFundSummary({
      performanceMonth: apiMonth,
      storeCode,
    }).then((res) => {
      const raw = res.data as any;
      const content = raw?.content ?? [];
      if (!Array.isArray(content) || content.length === 0) {
        setRows([]);
        return;
      }

      // MegaNet 응답: [{항목명, 항목상세, 금액, 구분}, ...]
      const mapped: RowDef[] = content.map((item: any) => ({
        label: (item['항목상세'] || item['항목명'] || '').trim(),
        value: parseInt(item['금액'] || '0', 10),
        labelRed: (item['항목명'] || '').includes('최종지급액'),
      }));
      setRows(mapped);
    }).catch(() => setRows([]));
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
