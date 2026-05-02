
import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, DateRangeFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../../constants/options';

const profitLossColumns = [
  { key: 'branchCode', label: '사업단', width: 80 },
  { key: 'subBranchCode', label: '지점', width: 80 },
  { key: 'colUnnamed3', label: '수입합계', width: 120, align: 'right' as const },
  { key: 'fpCommission', label: 'FP수수료', width: 110, align: 'right' as const },
  { key: 'fpCommission2', label: 'FP수수료2', width: 110, align: 'right' as const },
  { key: 'fpAuto', label: 'FP자동차', width: 110, align: 'right' as const },
  { key: 'payment', label: '지출합계', width: 120, align: 'right' as const },
  { key: 'afterTaxPayment', label: '세후지급', width: 110, align: 'right' as const },
  { key: 'colUnnamed4', label: '손익', width: 110, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

const commissionColumns = [
  { key: 'branchCode', label: '사업단', width: 80 },
  { key: 'subBranchCode', label: '지점', width: 80 },
  { key: 'colUnnamed3', label: '수수료합계', width: 120, align: 'right' as const },
  { key: 'fpCommission', label: 'FP수수료', width: 110, align: 'right' as const },
  { key: 'fpAuto', label: 'FP자동차', width: 110, align: 'right' as const },
  { key: 'etc1', label: '기타1', width: 100, align: 'right' as const },
  { key: 'etc2', label: '기타2', width: 100, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function BuProfitLoss() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [activeTab, setActiveTab] = useState<'profitLoss' | 'commission'>('profitLoss');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    if (!baseMonth) return;
    if (activeTab === 'profitLoss') {
      accountingApi.getProfitLoss({
      storeCode: getStoreCode(orgValues),
        performanceMonth: baseMonth,
        branchCode: orgValues[0] || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(items.length);
      });
    } else {
      accountingApi.getProfitLossCommission({
      storeCode: getStoreCode(orgValues),
        performanceMonth: baseMonth,
        branchCode: orgValues[0] || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(items.length);
      });
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  const handleTabChange = (tab: 'profitLoss' | 'commission') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} options={yearMonthOptions} />
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'profitLoss' ? 'active' : ''}`} onClick={() => handleTabChange('profitLoss')}>세전이익율</button>
        <button className={`sub-tab ${activeTab === 'commission' ? 'active' : ''}`} onClick={() => handleTabChange('commission')}>실적(건당비용)</button>
      </div>

      <DataTable
        columns={activeTab === 'profitLoss' ? profitLossColumns : commissionColumns}
        data={data}
        title={activeTab === 'profitLoss' ? '세전이익율' : '실적(건당비용)'}
        totalCount={totalCount}
      />
    </div>
  );
}
