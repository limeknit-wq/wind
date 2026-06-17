import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, MonthFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { useBuOptions } from '../../../../store/storeStore';
import { MEGALIFE_ONLY, MEGALIFE_ORG_CODE } from '../../../../store/orgStore';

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
  const buOptions = useBuOptions();
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState(MEGALIFE_ONLY ? MEGALIFE_ORG_CODE : '');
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

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <SelectFilter label="사업단" value={businessUnit} onChange={setBusinessUnit} options={buOptions} disabled={MEGALIFE_ONLY} />
          <DateRangeFilter label="업적년월" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <MonthFilter label="당기순익집계" value={netIncomeMonth} onChange={setNetIncomeMonth} />
        </FilterRow>
      </FilterArea>

      <BasicTable columns={profitLossColumns} data={data} title="손익관리" totalCount={totalCount} />
    </div>
  );
}
