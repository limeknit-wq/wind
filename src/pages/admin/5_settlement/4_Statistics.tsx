import { useState } from 'react';
import BasicTable from '../../../components/shared/BasicTable';

const columns = [
  { key: 'month', label: '월', width: 80 },
  { key: 'settlementCount', label: '정산건수', width: 100, align: 'right' as const },
  { key: 'totalSettlement', label: '총정산액', width: 120, align: 'right' as const },
  { key: 'dbCommission', label: 'DB수수료', width: 120, align: 'right' as const },
  { key: 'bonus', label: '성과급', width: 120, align: 'right' as const },
  { key: 'pointRefund', label: '포인트환급', width: 120, align: 'right' as const },
  { key: 'etc', label: '기타', width: 100, align: 'right' as const },
];

const dummyData = [
  { month: '2026-01', settlementCount: 52, totalSettlement: '18,500,000', dbCommission: '8,200,000', bonus: '5,100,000', pointRefund: '3,800,000', etc: '1,400,000' },
  { month: '2026-02', settlementCount: 48, totalSettlement: '16,200,000', dbCommission: '7,500,000', bonus: '4,300,000', pointRefund: '3,200,000', etc: '1,200,000' },
  { month: '2026-03', settlementCount: 61, totalSettlement: '22,800,000', dbCommission: '10,100,000', bonus: '6,500,000', pointRefund: '4,500,000', etc: '1,700,000' },
  { month: '2026-04', settlementCount: 55, totalSettlement: '20,100,000', dbCommission: '9,000,000', bonus: '5,800,000', pointRefund: '3,900,000', etc: '1,400,000' },
  { month: '2026-05', settlementCount: 63, totalSettlement: '24,300,000', dbCommission: '11,200,000', bonus: '6,800,000', pointRefund: '4,600,000', etc: '1,700,000' },
  { month: '2026-06', settlementCount: 63, totalSettlement: '23,100,000', dbCommission: '10,500,000', bonus: '6,500,000', pointRefund: '4,400,000', etc: '1,700,000' },
];

export default function Statistics() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);

  return (
    <div className="page-content">
      <div className="stat-bar">
        <div>
          <span className="stat-label">총정산액</span>
          <span className="stat-value">125,000,000</span>
        </div>
        <div>
          <span className="stat-label">총지급건수</span>
          <span className="stat-value">342</span>
        </div>
        <div>
          <span className="stat-label">평균지급액</span>
          <span className="stat-value">365,497</span>
        </div>
        <div>
          <span className="stat-label">미처리건수</span>
          <span className="stat-value">7</span>
        </div>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="정산 통계"
        totalCount={totalCount}
      />
    </div>
  );
}
