import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { autoApi } from '../../../../api/8_auto';

const INSURANCE_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '개인용', value: '개인용' },
  { label: '업무용개인', value: '업무용개인' },
  { label: '업무용법인', value: '업무용법인' },
];

const SEARCH_TYPE_OPTIONS = [
  { label: '피보험자번호', value: 'insuredNumber' },
  { label: '피보험자명', value: 'insuredName' },
  { label: '차량번호', value: 'vehicleNumber' },
];

const columns = [
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'estimateDate', label: '견적일자', width: 90 },
  { key: 'insuranceType', label: '보험종목', width: 80 },
  { key: 'insuranceStartDate', label: '보험시작일자', width: 100 },
  { key: 'insuranceEndDate', label: '보험종료일자', width: 100 },
  { key: 'insuredName', label: '피보험자명', width: 80 },
  { key: 'insuredNumber', label: '피보험자번호', width: 110 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'fcCode', label: '담당FC코드', width: 90 },
  { key: 'fcName', label: '담당FC명', width: 80 },
  { key: 'designerCode', label: '설계자코드', width: 90 },
  { key: 'designerName', label: '설계자명', width: 80 },
];

export default function CompareRegister() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [fcCode, setFcCode] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [searchType, setSearchType] = useState('insuredNumber');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = () => {
    autoApi.getCompareList({
      storeCode: getStoreCode(orgValues) || undefined,
      vehicleNumber: searchType === 'vehicleNumber' && searchValue ? searchValue : undefined,
      insuredName: searchType === 'insuredName' && searchValue ? searchValue : undefined,
      collectionEmployeeCode: fcCode || undefined,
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
          <DateRangeFilter
            label="조회일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <span className="filter-label">담당FC</span>
          <SearchInput value={fcCode} onChange={setFcCode} placeholder="" />
          <SelectFilter label="보험종목" value={insuranceType} onChange={setInsuranceType} options={INSURANCE_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="직접입력" value={searchType} onChange={setSearchType} options={SEARCH_TYPE_OPTIONS} />
          <SearchInput value={searchValue} onChange={setSearchValue} placeholder="검색어 입력" />
        </FilterRow>
      </FilterArea>

      <DataTable columns={columns} data={data} title="비교견적 등록" totalCount={totalCount} />
    </div>
  );
}
