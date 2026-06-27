import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { MonthFilter } from '../../../../components/shared/FilterField';
import { paymentApi } from '../../../../api/12_payment';
import type { PaymentStats as PaymentStatsType, PaymentStatsMonthly } from '../../../../types/payment';
import '../payment.css';

const columns = [
  { key: 'month', label: '월', width: 100, align: 'center' as const },
  { key: 'paymentCount', label: '결제건수', width: 100, align: 'right' as const },
  { key: 'paymentAmount', label: '결제금액(원)', width: 140, align: 'right' as const },
  { key: 'refundCount', label: '환불건수', width: 100, align: 'right' as const },
  { key: 'refundAmount', label: '환불금액(원)', width: 140, align: 'right' as const },
  { key: 'netAmount', label: '순매출(원)', width: 140, align: 'right' as const },
];

const EMPTY_STATS: PaymentStatsType = {
  summary: { totalPaymentAmount: 0, totalPaymentCount: 0, totalRefundAmount: 0, totalRefundCount: 0 },
  monthly: [],
};

export default function PaymentStats() {
  const [stats, setStats] = useState<PaymentStatsType>(EMPTY_STATS);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');


  const fetchData = () => {
    paymentApi
      .getStats({
        startMonth: startMonth ? startMonth.replace(/-/g, '') : undefined,
        endMonth: endMonth ? endMonth.replace(/-/g, '') : undefined,
      })
      .then((res) => {
        const s = res.data as PaymentStatsType;
        setStats({
          summary: s?.summary ?? EMPTY_STATS.summary,
          monthly: Array.isArray(s?.monthly) ? s.monthly : [],
        });
      })
      .catch(() => setStats(EMPTY_STATS));
  };

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const { summary } = stats;
  const netAmount = summary.totalPaymentAmount - summary.totalRefundAmount;

  const footerData: Record<string, any> = stats.monthly.length > 0
    ? {
        month: '합계',
        paymentCount: stats.monthly.reduce((s, d: PaymentStatsMonthly) => s + (d.paymentCount || 0), 0),
        paymentAmount: stats.monthly.reduce((s, d: PaymentStatsMonthly) => s + (d.paymentAmount || 0), 0),
        refundCount: stats.monthly.reduce((s, d: PaymentStatsMonthly) => s + (d.refundCount || 0), 0),
        refundAmount: stats.monthly.reduce((s, d: PaymentStatsMonthly) => s + (d.refundAmount || 0), 0),
        netAmount: stats.monthly.reduce((s, d: PaymentStatsMonthly) => s + (d.netAmount || 0), 0),
      }
    : {};

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <MonthFilter label="시작월" value={startMonth} onChange={setStartMonth} />
          <MonthFilter label="종료월" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
      </FilterArea>

      <div className="stat-bar">
        <div>
          <span className="stat-label">총 결제금액</span>
          <span className="stat-value">{summary.totalPaymentAmount.toLocaleString()}</span>
        </div>
        <div>
          <span className="stat-label">총 결제건수</span>
          <span className="stat-value">{summary.totalPaymentCount.toLocaleString()}</span>
        </div>
        <div>
          <span className="stat-label">총 환불금액</span>
          <span className="stat-value">{summary.totalRefundAmount.toLocaleString()}</span>
        </div>
        <div>
          <span className="stat-label">총 환불건수</span>
          <span className="stat-value">{summary.totalRefundCount.toLocaleString()}</span>
        </div>
        <div>
          <span className="stat-label">순매출</span>
          <span className="stat-value">{netAmount.toLocaleString()}</span>
        </div>
      </div>

      <BasicTable
        columns={columns}
        data={stats.monthly}
        title="월별 결제/환불 통계"
        totalCount={stats.monthly.length}
        footerData={stats.monthly.length > 0 ? footerData : undefined}
        scrollable
      />
    </div>
  );
}
