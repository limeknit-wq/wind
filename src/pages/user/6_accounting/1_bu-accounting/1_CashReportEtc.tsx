import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, DateRangeFilter, RadioFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../../constants/options';

const CATEGORY_OPTIONS = ['전체', '입금', '출금'];

const etcColumns = [
  { key: 'colUnnamed', label: '결재년월', width: 80 },
  { key: 'storeCode', label: '점포코드', width: 80 },
  { key: 'dateValue', label: '사용일자', width: 90 },
  { key: 'colUnnamed2', label: '계정과목', width: 80 },
  { key: 'transactionName', label: '거래처명', width: 120 },
  { key: 'amount', label: '사용금액', width: 110, align: 'right' as const },
  { key: 'colUnnamed3', label: '적요', width: 200 },
  { key: 'number', label: '카드번호', width: 120 },
];

const dgsooColumns = [
  { key: 'performanceMonth', label: '업적년월', width: 80 },
  { key: 'storeCode', label: '점포코드', width: 80 },
  { key: 'colUnnamed', label: '이전자금', width: 110, align: 'right' as const },
  { key: 'colUnnamed2', label: '현금시상', width: 110, align: 'right' as const },
  { key: 'colUnnamed3', label: '물품', width: 110, align: 'right' as const },
  { key: 'business', label: '사업소득', width: 110, align: 'right' as const },
  { key: 'businessRate', label: '사업소득비율', width: 90, align: 'right' as const },
  { key: 'colUnnamed4', label: '근로소득', width: 110, align: 'right' as const },
  { key: 'salesManagement', label: '판매관리비', width: 110, align: 'right' as const },
  { key: 'salesManagementRate', label: '판관비비율', width: 90, align: 'right' as const },
  { key: 'profitLoss2', label: '영업외손익', width: 110, align: 'right' as const },
  { key: 'colUnnamed5', label: '당기순이익', width: 110, align: 'right' as const },
];

export default function CashReportEtc() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [category, setCategory] = useState('전체');
  const [activeTab, setActiveTab] = useState<'etc' | 'dgsoo'>('etc');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    if (!baseMonth) return;
    if (activeTab === 'etc') {
      accountingApi.getCashStatementEtc({
        accyymm: baseMonth,
      }).then((res) => {
        const result = res.data as any;
        let items = result.content ?? [];
        if (category === '입금') {
          items = items.filter((item: any) => (item.amount ?? 0) > 0);
        } else if (category === '출금') {
          items = items.filter((item: any) => (item.amount ?? 0) < 0);
        }
        setData(items);
        setTotalCount(items.length);
      });
    } else {
      accountingApi.getCashStatementDGSOO({
        performanceMonth: baseMonth,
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

  const handleTabChange = (tab: 'etc' | 'dgsoo') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SelectFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} options={yearMonthOptions} />
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="구분" value={category} onChange={setCategory} options={CATEGORY_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'etc' ? 'active' : ''}`} onClick={() => handleTabChange('etc')}>PC출금분류</button>
        <button className={`sub-tab ${activeTab === 'dgsoo' ? 'active' : ''}`} onClick={() => handleTabChange('dgsoo')}>결산의견서</button>
      </div>

      <DataTable
        columns={activeTab === 'etc' ? etcColumns : dgsooColumns}
        data={data}
        title={activeTab === 'etc' ? 'PC출금분류' : '결산의견서'}
        totalCount={totalCount}
      />
    </div>
  );
}
