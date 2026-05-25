
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  MonthFilter,
  RadioFilter,
  getStoreCode,
  OrgFilter,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

/* ── 증번별 지급수수료 그리드 (txt 기준 35개 컬럼) ── */
const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 65 },
  { key: 'positionName', label: '직책명', width: 60 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 75 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'productInsuranceType', label: '상품보종', width: 65 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'contractor', label: '계약자', width: 70 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'installment', label: '납입회차', width: 55 },
  { key: 'lastPaymentMonth', label: '최종납입월도', width: 80 },
  { key: 'lastPaymentDate', label: '최종납입일자', width: 80 },
  { key: 'contractStatus', label: '계약상태', width: 65 },
  { key: 'contractDetailStatus', label: '계약상세상태', width: 80 },
  { key: 'paidPremium', label: '납입보험료', width: 85 },
  { key: 'convertedPremium', label: '환산보험료', width: 85 },
  { key: 'settlementConvertedPremium', label: '정산환산', width: 70 },
  { key: 'recruitCommission', label: '모집수수료', width: 80 },
  { key: 'managementCommission', label: '계약관리수수료', width: 90 },
  { key: 'refundCommission', label: '환수수수료', width: 80 },
  { key: 'revivalCommission', label: '부활수수료', width: 80 },
  { key: 'headquartersLeaderCommission', label: '본부장수수료', width: 85 },
  { key: 'branchLeaderCommission', label: '지점장수수료', width: 85 },
  { key: 'teamLeaderCommission', label: '팀장수수료', width: 80 },
  { key: 'headquartersLeaderRefund', label: '본부장환수수수료', width: 95 },
  { key: 'branchLeaderRefund', label: '지점장환수수수료', width: 95 },
  { key: 'teamLeaderRefund', label: '팀장환수수수료', width: 90 },
  { key: 'headquartersLeaderRevival', label: '본부장부활수수료', width: 95 },
  { key: 'branchLeaderRevival', label: '지점장부활수수료', width: 95 },
  { key: 'teamLeaderRevival', label: '팀장부활수수료', width: 90 },
  { key: 'totalCommission', label: '수수료합계', width: 85 },
  { key: 'headquartersName', label: '본부명', width: 85 },
  { key: 'subBranchName', label: '지점명', width: 85 },
  { key: 'centerName', label: '센터(팀)명', width: 85 },
];

export default function ByPolicy() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [viewType, setViewType] = useState('증번');

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') setPerformanceMonth(fmt(d));
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setPerformanceMonth(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setPerformanceMonth(fmt(d)); }
  };

  const fetchData = () => {
    commissionApi.getPaymentByPolicy({
      paymentMonth: performanceMonth?.replace(/-/g, '') || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data as any;
      const items = result?.content ?? result ?? [];
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '지급수수료_증번별')}
        onExcelDownload={() => exportToExcel(data, columns, '지급수수료_증번별')}
      >
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <RadioFilter
            label="구분"
            value={viewType}
            onChange={setViewType}
            options={[
              { label: '증번', value: '증번' },
              { label: '상세', value: '상세' },
            ]}
          />
        </FilterRow>
      </FilterArea>

      <div className="page-top-bar">
        <div style={{ display: 'flex', gap: 0 }}>
          <button type="button" className={`btn btn-tab ${true ? 'active' : ''}`}>증번별 지급수수료</button>
          <button type="button" className="btn btn-tab">자동차/일반 수입수수료</button>
        </div>
        <span className="record-count">[총 {totalCount} 건]</span>
      </div>

      <BasicTable
        columns={columns}
        data={data}
        totalCount={totalCount}
        pageSize={10000}
      />
    </div>
  );
}
