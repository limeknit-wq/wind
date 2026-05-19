import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { autoApi } from '../../../../api/8_auto';

const AUTO_INSURER_OPTIONS = [
  { label: '전체', value: '' },
  { label: 'DB손보', value: 'ISR201' },
  { label: '롯데손보', value: 'ISR203' },
  { label: '메리츠화재', value: 'ISR204' },
  { label: '현대해상', value: 'ISR205' },
  { label: 'KB손보', value: 'ISR206' },
  { label: '한화손보', value: 'ISR207' },
  { label: '삼성화재', value: 'ISR210' },
  { label: '흥국화재', value: 'ISR211' },
  { label: 'MG손보', value: 'ISR213' },
  { label: '하나손보', value: 'ISR215' },
];

const DATE_TYPE_OPTIONS = [
  { label: '계약일자', value: '' },
  { label: '보험시작일자', value: 'insuranceStartDate' },
  { label: '보험종료일자', value: 'insuranceEndDate' },
];

const FC_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '수금사원', value: 'collection' },
  { label: '설계사원', value: 'design' },
];

const SEARCH_TYPE_OPTIONS = [
  { label: '증권번호', value: 'policyNumber' },
  { label: '피보험자번호', value: 'insuredNumber' },
  { label: '피보험자명', value: 'insuredName' },
  { label: '차량번호', value: 'vehicleNumber' },
  { label: '계약자명', value: 'contractor' },
];

const columns = [
  { key: 'category', label: '구분', width: 60 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'insuranceStartDate', label: '보험시작일자', width: 100 },
  { key: 'insuranceEndDate', label: '보험종료일자', width: 100 },
  { key: 'insuranceTypeName', label: '보험종목', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 90 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 80 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'insuredNumber', label: '피보험자번호', width: 110 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'firstPremium', label: '초회보험료', width: 100, align: 'right' as const },
  { key: 'finalPremium', label: '최종보험료', width: 100, align: 'right' as const },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'designEmployeeCode', label: '설계사원코드', width: 90 },
  { key: 'designEmployeeName', label: '설계사원명', width: 80 },
  { key: 'etcMatter', label: '비고', width: 120 },
];

export default function AutoContractStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [dateType, setDateType] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [fcType, setFcType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [searchType, setSearchType] = useState('policyNumber');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = () => {
    autoApi.getContractViews({
      storeCode: getStoreCode(orgValues) || undefined,
      dateType: dateType || undefined,
      contractDateFrom: startDate?.replace(/-/g, '') || undefined,
      contractDateTo: endDate?.replace(/-/g, '') || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      employeeType: fcType || undefined,
      ...(searchValue ? { [searchType]: searchValue } : {}),
    }).then((res) => {
      const result = res.data as any;
      const items = Array.isArray(result) ? result : (result.content ?? []);
      setData(items);
      setTotalCount(Array.isArray(result) ? result.length : (result.totalElements ?? items.length));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="조회일자" value={dateType} onChange={setDateType} options={DATE_TYPE_OPTIONS} />
          <DateRangeFilter
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <SelectFilter label="설계사(FC)" value={fcType} onChange={setFcType} options={FC_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" value={insurerCode} onChange={setInsurerCode} options={AUTO_INSURER_OPTIONS} />
          <SelectFilter label="직접입력" value={searchType} onChange={setSearchType} options={SEARCH_TYPE_OPTIONS} />
          <SearchInput value={searchValue} onChange={setSearchValue} placeholder="검색어 입력" />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="계약현황"
        totalCount={totalCount}
        footerData={useMemo(() => {
          if (data.length === 0) return undefined;
          const finalPremiumSum = data.reduce((sum, row) => sum + (row.finalPremium || 0), 0);
          return {
            category: '건수',
            contractDate: data.length,
            finalPremium: finalPremiumSum,
          };
        }, [data])}
      />
    </div>
  );
}
