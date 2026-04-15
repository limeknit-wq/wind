import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput, DateRangeFilter , getStoreCode } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const SEIZURE_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '압류', value: '압류' },
  { label: '해제', value: '해제' },
];

const SEIZURE_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '보류', value: '보류' },
  { label: '압류', value: '압류' },
  { label: '가압류', value: '가압류' },
];

const columns = [
  { key: 'caseNumber', label: '사건번호', width: 120 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '성명', width: 80 },
  { key: 'baseMonth', label: '기준월', width: 80 },
  { key: 'seizureType', label: '압류구분', width: 80 },
  { key: 'seizureStatus', label: '압류상태', width: 70 },
  { key: 'receptionDate', label: '접수일자', width: 90 },
  { key: 'releaseDate', label: '해제일자', width: 90 },
  { key: 'claimAmount', label: '청구금액', width: 110, align: 'right' as const },
  { key: 'monthlyFixedTargetAmount', label: '월고정대상금', width: 110, align: 'right' as const },
  { key: 'currentMonthDeductPayment', label: '당월공제', width: 110, align: 'right' as const },
  { key: 'seizureCumulative', label: '압류누계', width: 110, align: 'right' as const },
  { key: 'seizureBalance', label: '압류잔액', width: 110, align: 'right' as const },
];

export default function HoldPerson() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [seizureStatus, setSeizureStatus] = useState('');
  const [seizureType, setSeizureType] = useState('');
  const [employeeSearch, setEmployeeSearch] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getHoldPersons({
      storeCode: getStoreCode(orgValues),
      baseMonth: performanceMonth || undefined,
      employeeCode: employeeSearch || undefined,
      seizureStatus: seizureStatus || undefined,
      seizureType: seizureType || undefined,
    }).then((res) => {
      const result = res.data as any;
      let items = result.content ?? [];
      if (startDate || endDate) {
        items = items.filter((item: any) => {
          const recDate = item.receptionDate || '';
          if (startDate && recDate < startDate.replace(/-/g, '')) return false;
          if (endDate && recDate > endDate.replace(/-/g, '')) return false;
          return true;
        });
      }
      setData(items);
      setTotalCount(items.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="기준년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="압류구분" value={seizureType} onChange={setSeizureType} options={SEIZURE_TYPE_OPTIONS} />
          <SelectFilter label="압류상태" value={seizureStatus} onChange={setSeizureStatus} options={SEIZURE_STATUS_OPTIONS} />
          <SearchInput value={employeeSearch} onChange={setEmployeeSearch} placeholder="사원코드 검색" />
          <DateRangeFilter label="접수기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보류자관리" totalCount={totalCount} />
    </div>
  );
}
