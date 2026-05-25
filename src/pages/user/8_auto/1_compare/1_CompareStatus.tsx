import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { autoApi } from '../../../../api/8_auto';

const INSURANCE_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '책임', value: '책임' },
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
  { key: 'collectionEmployeeCode', label: '담당FC코드', width: 80 },
  { key: 'collectionEmployeeName', label: '담당FC명', width: 70 },
  { key: 'designEmployeeCode', label: '설계자코드', width: 80 },
  { key: 'designEmployeeName', label: '설계자명', width: 70 },
  { key: 'insuredName', label: '피보험자', width: 70 },
  { key: 'insuredNumber', label: '피보험자번호', width: 100 },
  { key: 'vehicleNumber', label: '차량번호', width: 90 },
  { key: 'insuranceStartDate', label: '보험시작일자', width: 90 },
  { key: 'insuranceEndDate', label: '보험종료일자', width: 90 },
  { key: 'category', label: '보험종목', width: 70 },
  { key: 'code', label: '차명코드', width: 70 },
  { key: 'colUnnamed7', label: '연식', width: 45 },
  { key: 'vehicleName', label: '차량명', width: 90 },
  { key: 'vehicleValue', label: '차량가액(만원)', width: 95, align: 'right' as const },
  { key: 'colUnnamed8', label: '부속품가액(만원)', width: 105, align: 'right' as const },
  { key: 'total', label: '차량합계(만원)', width: 95, align: 'right' as const },
  { key: 'colUnnamed10', label: '구입형태', width: 70 },
  { key: 'col1Number', label: '지정1인번호', width: 90 },
  { key: 'col1Name', label: '지정1인명', width: 70 },
  { key: 'number2', label: '최저운전자번호', width: 100 },
  { key: 'name', label: '최저운전자명', width: 80 },
  { key: 'number3', label: '배우자번호', width: 90 },
  { key: 'name2', label: '배우자명', width: 70 },
  { key: 'status', label: '설계상태', width: 70 },
  { key: 'etc', label: '메모', width: 100 },
  { key: 'colUnnamed19', label: '연령한정', width: 70 },
  { key: 'colUnnamed20', label: '운전자한정', width: 80 },
  { key: 'personalInjury2', label: '대인2', width: 70 },
  { key: 'propertyDamage', label: '대물보상', width: 70 },
  { key: 'ownInjury', label: '자손/자상', width: 70 },
  { key: 'uninsured', label: '무보험차', width: 70 },
  { key: 'ownVehicle', label: '자차손해', width: 70 },
  { key: 'colUnnamed21', label: '물적할증', width: 70 },
  { key: 'colUnnamed22', label: '긴급출동', width: 70 },
  { key: 'colUnnamed23', label: '마일리지할인', width: 85 },
  { key: 'colUnnamed24', label: '연간주행거리', width: 85 },
  { key: 'colUnnamed26', label: '분납', width: 50 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 70 },
];

export default function CompareStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [fcCode, setFcCode] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [searchType, setSearchType] = useState('insuredNumber');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = () => {
    autoApi.getCompareList({
      storeCode: getStoreCode(orgValues) || undefined,
      dateFrom: startDate ? startDate.replace(/\./g, '').replace(/-/g, '') : undefined,
      dateTo: endDate ? endDate.replace(/\./g, '').replace(/-/g, '') : undefined,
      vehicleNumber: searchType === 'vehicleNumber' && searchValue ? searchValue : undefined,
      insuredName: searchType === 'insuredName' && searchValue ? searchValue : undefined,
      collectionEmployeeCode: fcCode || undefined,
      insuranceType: insuranceType || undefined,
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

      <BasicTable columns={columns} data={data} title="비교견적 현황" totalCount={totalCount} />
    </div>
  );
}
