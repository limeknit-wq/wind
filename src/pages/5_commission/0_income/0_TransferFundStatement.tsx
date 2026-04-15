
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import { OrgFilter, SelectFilter, RadioFilter, CheckboxFilter , getStoreCode } from '../../../components/shared/FilterField';
import { commissionApi } from '../../../api/5_commission';
import { generateYearMonthOptions, COMMISSION_RATE_TYPE_OPTIONS } from '../../../constants/options';
import type { CommissionPaymentBranchDetail, CommissionSummaryEmployee } from '../../../types';

const DISPLAY_TYPE_OPTIONS = [
  { label: '건별', value: 'individual' },
  { label: '합산', value: 'sum' },
];

const TAB_OPTIONS = [
  { key: 'batch', label: '배치명세' },
  { key: 'monthly', label: '월별 정산 명세서' },
];

/** 배치명세 항목 정의 */
const BATCH_ITEMS: { label: string; key: keyof CommissionPaymentBranchDetail }[] = [
  { label: '원장수수료', key: 'commissionAlt' },
  { label: '전월미환수잔액', key: 'previousMonthUnrecoveredBalance' },
  { label: '업적수수료(자동)', key: 'achievementCommission2' },
  { label: '업적수수료(수동)', key: 'commission3' },
  { label: '유사수당(세금미공제)', key: 'taxDeduction' },
  { label: '유사수당(세금공제)', key: 'taxDeduction2' },
  { label: '현금시책(세금미공제)', key: 'taxDeduction3' },
  { label: '현금시책(세금공제)', key: 'taxDeduction4' },
  { label: '세전기타(자동)', key: 'etc' },
  { label: '세전기타(수동)', key: 'etc2' },
  { label: '수수료계', key: 'commission' },
  { label: '소득세', key: 'incomeTax' },
  { label: '주민세', key: 'residentTax' },
  { label: '차인지급액', key: 'paymentAmount' },
  { label: '세후기타(자동)', key: 'etc3' },
  { label: '세후기타(수동)', key: 'etc4' },
  { label: '세후경비(경리)', key: 'accounting' },
  { label: '적립금', key: 'accumulation' },
  { label: '수수료총액', key: 'commission2' },
  { label: '기지급액', key: 'paymentAmount2' },
  { label: '실지급액', key: 'actualPayment' },
];

/** 월별 정산 명세서 항목 정의 */
const MONTHLY_ITEMS: { label: string; key: keyof CommissionSummaryEmployee }[] = [
  { label: '지급수수료', key: 'paidCommission' },
  { label: '환수수수료', key: 'refundCommission' },
  { label: '기타지급(세전)', key: 'otherPaymentPreTax' },
  { label: '기타공제(세전)', key: 'otherDeductionPreTax' },
  { label: '기타지급세전물품', key: 'otherPaymentPreTaxGoods' },
  { label: '세전지급액', key: 'preTaxPayment' },
  { label: '소득세', key: 'incomeTax' },
  { label: '주민세', key: 'residentTax' },
  { label: '부가세', key: 'vatTax' },
  { label: '세후지급액', key: 'afterTaxPayment' },
  { label: '기타지급(세후)', key: 'otherPaymentAfterTax' },
  { label: '기타공제(세후)', key: 'otherDeductionAfterTax' },
  { label: '지급보류액', key: 'holdPayment' },
  { label: '보류지급액', key: 'heldPayment' },
  { label: '실지급액', key: 'actualPayment' },
  { label: '전월미환수잔액', key: 'previousMonthUnrecoveredBalance' },
  { label: '당월환수금액', key: 'currentMonthRefundAmount' },
  { label: '당월미환수잔액', key: 'currentMonthUnrecoveredBalance' },
];

/** 총합 계산행 인덱스 */
const BATCH_TOTAL_KEYS: (keyof CommissionPaymentBranchDetail)[] = ['commission', 'actualPayment'];
const MONTHLY_TOTAL_KEYS: (keyof CommissionSummaryEmployee)[] = ['preTaxPayment', 'afterTaxPayment', 'actualPayment'];

function formatAmount(value: number | undefined | null): string {
  if (value == null) return '0';
  return value.toLocaleString();
}

export default function TransferFundStatement() {
  const [activeTab, setActiveTab] = useState<'batch' | 'monthly'>('batch');
  const [batchData, setBatchData] = useState<CommissionPaymentBranchDetail[]>([]);
  const [monthlyData, setMonthlyData] = useState<CommissionSummaryEmployee[]>([]);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [gradeType, setGradeType] = useState('');
  const [displayType, setDisplayType] = useState('sum');
  const [excludePayment, setExcludePayment] = useState(false);

  const yearMonthOptions = generateYearMonthOptions();

  const gradeValueMap: Record<string, number | undefined> = {
    '': undefined,
    'all': undefined,
    'commission': undefined,
    'grade3': 3,
    'grade5': 5,
  };

  const fetchData = () => {
    const baseParams: Record<string, any> = {
      storeCode: getStoreCode(orgValues),
      performanceMonth,
      displayType,
    };
    if (orgValues[0]) baseParams.headquartersCode = orgValues[0];
    if (orgValues[1]) baseParams.branchCode = orgValues[1];
    if (orgValues[2]) baseParams.subBranchCode = orgValues[2];
    if (orgValues[3]) baseParams.teamCode = orgValues[3];
    if (gradeValueMap[gradeType] !== undefined) baseParams.commissionGrade = gradeValueMap[gradeType];
    if (excludePayment) baseParams.excludePayment = 'Y';

    if (activeTab === 'batch') {
      commissionApi.getTransferFundBatch(baseParams as any).then((res) => {
        const raw = res.data as any;
        const result = raw?.content ?? raw ?? [];
        setBatchData(Array.isArray(result) ? result : []);
      });
    } else {
      commissionApi.getTransferFundMonthly(baseParams as any).then((res) => {
        const raw = res.data as any;
        const result = raw?.content ?? raw ?? [];
        setMonthlyData(Array.isArray(result) ? result : []);
      });
    }
  };

  useEffect(() => {
    if (performanceMonth) {
      fetchData();
    }
  }, [activeTab]);

  const handleSearch = () => {
    fetchData();
  };

  /** 합산 모드: 프론트에서 집계 (서버가 이미 합산해서 줄 수도 있지만 안전장치) */
  const aggregateItems = <T extends Record<string, any>>(
    data: T[],
    items: { label: string; key: string }[],
  ): Record<string, number> => {
    const result: Record<string, number> = {};
    items.forEach(({ key }) => {
      result[key] = data.reduce((sum, row) => sum + (Number(row[key]) || 0), 0);
    });
    return result;
  };

  const renderSettlementTable = () => {
    if (activeTab === 'batch') {
      const aggregated = aggregateItems(batchData, BATCH_ITEMS);
      return (
        <div className="settlement-table-wrapper">
          <table className="settlement-table">
            <thead>
              <tr>
                <th style={{ width: 40 }}>순번</th>
                <th>항목</th>
                <th style={{ width: 180 }}>금액</th>
              </tr>
            </thead>
            <tbody>
              {BATCH_ITEMS.map((item, idx) => {
                const isTotalRow = BATCH_TOTAL_KEYS.includes(item.key as any);
                return (
                  <tr key={item.key} className={isTotalRow ? 'total-row' : (idx % 2 === 0 ? 'even-row' : '')}>
                    <td className="center">{idx + 1}</td>
                    <td>{item.label}</td>
                    <td className="right">{formatAmount(aggregated[item.key])}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      );
    } else {
      const aggregated = aggregateItems(monthlyData, MONTHLY_ITEMS);
      return (
        <div className="settlement-table-wrapper">
          <table className="settlement-table">
            <thead>
              <tr>
                <th style={{ width: 40 }}>순번</th>
                <th>항목</th>
                <th style={{ width: 180 }}>금액</th>
              </tr>
            </thead>
            <tbody>
              {MONTHLY_ITEMS.map((item, idx) => {
                const isTotalRow = MONTHLY_TOTAL_KEYS.includes(item.key as any);
                return (
                  <tr key={item.key} className={isTotalRow ? 'total-row' : (idx % 2 === 0 ? 'even-row' : '')}>
                    <td className="center">{idx + 1}</td>
                    <td>{item.label}</td>
                    <td className="right">{formatAmount(aggregated[item.key])}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      );
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="급별" value={gradeType} onChange={setGradeType} options={COMMISSION_RATE_TYPE_OPTIONS} />
          <RadioFilter label="조회구분" name="displayType" value={displayType} onChange={setDisplayType} options={DISPLAY_TYPE_OPTIONS} />
          <CheckboxFilter label="지급제외" checked={excludePayment} onChange={setExcludePayment} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        {TAB_OPTIONS.map((tab) => (
          <button
            key={tab.key}
            type="button"
            className={`sub-tab${activeTab === tab.key ? ' active' : ''}`}
            onClick={() => setActiveTab(tab.key as 'batch' | 'monthly')}
          >
            {tab.label}
          </button>
        ))}
      </div>

      <div className="mt-1">
        <div className="page-top-bar">
          <h3>{activeTab === 'batch' ? '정산 금액 계산' : '수수료 정산 금액 계산'}</h3>
        </div>
        {renderSettlementTable()}
      </div>

      <style>{`
        .settlement-table-wrapper {
          overflow-x: auto;
        }
        .settlement-table {
          width: 100%;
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
        .settlement-table td.center {
          text-align: center;
        }
        .settlement-table td.right {
          text-align: right;
          font-variant-numeric: tabular-nums;
        }
        .settlement-table .even-row {
          background: var(--bg-secondary);
        }
        .settlement-table .total-row {
          background: var(--accent-subtle);
          font-weight: 600;
        }
      `}</style>
    </div>
  );
}
