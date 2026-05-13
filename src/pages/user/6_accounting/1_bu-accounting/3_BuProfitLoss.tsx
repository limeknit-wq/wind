import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, MonthFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const BU_OPTIONS = [
  { label: '메가라이프', value: '메가라이프' },
];

const profitLossColumns = [
  { key: 'businessUnitName', label: '사업단', width: 100 },
  {
    key: 'commission', label: '수수료',
    children: [
      { key: 'attributionMonth', label: '귀속월', width: 80, align: 'right' as const },
      { key: 'commissionTotal', label: '합계', width: 100, align: 'right' as const },
      { key: 'transferFund', label: '이전자금', width: 100, align: 'right' as const },
      { key: 'cashIncentive', label: '현금시상', width: 100, align: 'right' as const },
      { key: 'goods', label: '물품', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'businessIncome', label: '사업소득',
    children: [
      { key: 'businessIncomeAmount', label: '사업소득', width: 100, align: 'right' as const },
      { key: 'businessIncomeRate', label: '비율(%)', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'laborIncome', label: '근로소득',
    children: [
      { key: 'laborIncomeAmount', label: '근로소득', width: 100, align: 'right' as const },
      { key: 'laborIncomeRate', label: '비율(%)', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'sellingExpense', label: '판매관리비',
    children: [
      { key: 'sellingExpenseAmount', label: '판매관리비', width: 100, align: 'right' as const },
      { key: 'sellingExpenseRate', label: '비율(%)', width: 70, align: 'right' as const },
    ],
  },
  { key: 'nonOperatingProfitLoss', label: '영업외손익', width: 100, align: 'right' as const },
  { key: 'netIncome', label: '당기순이익', width: 100, align: 'right' as const },
];

export default function BuProfitLoss() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState('메가라이프');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [netIncomeMonth, setNetIncomeMonth] = useState('');

  const fetchData = () => {
    accountingApi.getProfitLoss({
      businessUnit: businessUnit || undefined,
      startDate: startDate?.replace(/-/g, '') || undefined,
      endDate: endDate?.replace(/-/g, '') || undefined,
      netIncomeMonth: netIncomeMonth?.replace(/-/g, '') || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
    });
  };

  const handleQuickDate = (type: string) => {
    const now = new Date();
    const fmt = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
    if (type === '당일') { setStartDate(fmt(now)); setEndDate(fmt(now)); }
    else if (type === '당월') { setStartDate(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`); setEndDate(fmt(now)); }
    else if (type === '전월') { const d = new Date(now.getFullYear(), now.getMonth() - 1, 1); setStartDate(fmt(d)); setEndDate(fmt(new Date(now.getFullYear(), now.getMonth(), 0))); }
    else if (type === '전전월') { const d = new Date(now.getFullYear(), now.getMonth() - 2, 1); setStartDate(fmt(d)); setEndDate(fmt(new Date(now.getFullYear(), now.getMonth() - 1, 0))); }
    else if (type === '전체') { setStartDate(''); setEndDate(''); }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <SelectFilter label="사업단" value={businessUnit} onChange={setBusinessUnit} options={BU_OPTIONS} />
          <DateRangeFilter label="업적년월" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전체')}>전체</button>
          <MonthFilter label="당기순익집계" value={netIncomeMonth} onChange={setNetIncomeMonth} />
        </FilterRow>
      </FilterArea>

      <DataTable columns={profitLossColumns} data={data} title="손익관리" totalCount={totalCount} />
    </div>
  );
}
