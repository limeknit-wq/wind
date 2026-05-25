import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, RadioFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { autoApi } from '../../../../api/8_auto';

const EXPIRY_MONTH_OPTIONS = [
  { label: '당월', value: '0' },
  { label: '1개월전', value: '1' },
  { label: '2개월전', value: '2' },
  { label: '3개월전', value: '3' },
];

const SEARCH_TYPE_OPTIONS = [
  { label: '직접입력', value: '' },
  { label: '증권번호', value: 'policyNumber' },
  { label: '피보험자번호', value: 'insuredNumber' },
  { label: '피보험자명', value: 'insuredName' },
  { label: '차량번호', value: 'vehicleNumber' },
];

// MegaNet 코드 테이블 (masterCode=00025, 00017, 00018)
const PAYMENT_METHOD_MAP: Record<string, string> = {
  '0': '일시납', '1': '2회분납', '2': '연속2회납', '3': '연속3회납',
  '4': '연속4회납', '5': '연속5회납', '6': '연속6회납', '9': '연속10회납',
};
const AGE_LIMIT_MAP: Record<string, string> = {
  '10': '전연령', '21': '만21세이상', '22': '만22세이상', '24': '만24세이상',
  '26': '만26세이상', '28': '만28세이상', '30': '만30세이상', '35': '만35세이상',
  '43': '만43세이상', '48': '만48세이상',
};
const DRIVER_LIMIT_MAP: Record<string, string> = {
  '10': '1인한정', '11': '1인+1인', '12': '1인+자녀', '13': '지정1인',
  '14': '자녀한정', '20': '부부한정', '21': '부부+1인', '22': '부부+자녀',
  '30': '가족한정', '31': '가족+1인', '40': '가족+형제자매',
  '90': '임직원한정', '99': '누구나운전',
};

const columns = [
  { key: 'category', label: '구분', width: 60 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'insuranceEndDate', label: '만기일자', width: 90 },
  { key: 'insuredName', label: '피보험자명', width: 80 },
  { key: 'insuredNumber', label: '피보험자번호', width: 110 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'vehicleCode', label: '차명코드', width: 80 },
  { key: 'modelYear', label: '연식', width: 50 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 80 },
  { key: 'paymentMethodName', label: '납입방법', width: 70 },
  { key: 'finalPremium', label: '보험료', width: 100, align: 'right' as const },
  { key: 'ageLimitName', label: '연령한정', width: 70 },
  { key: 'driverLimitName', label: '운전자한정', width: 80 },
  { key: 'coverageDetails', label: '담보사항', width: 120 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractorHP', label: '휴대폰', width: 110 },
  { key: 'designEmployeeName', label: '모집사원', width: 80 },
  { key: 'collectionEmployeeName', label: '수금사원', width: 80 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
];

/** 담보사항 문자열 생성 (개별 담보 코드 → 해당 항목 표시) */
function buildCoverageDetails(row: any): string {
  const parts: string[] = [];
  if (row.personalInjury2 && row.personalInjury2 !== '0') parts.push('"대인2"');
  if (row.propertyDamage && row.propertyDamage !== '0') parts.push('"대물"');
  if (row.ownInjury && row.ownInjury !== '0') parts.push('"자손"');
  if (row.uninsured && row.uninsured !== '0') parts.push('"무보험"');
  if (row.propertySurcharge && row.propertySurcharge !== '0') parts.push('"물적"');
  return parts.join(' ');
}

export default function ExpiryList() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [expiryMonth, setExpiryMonth] = useState('0');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [searchType, setSearchType] = useState('');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = () => {
    // 만기차월: 0=당월, 1=1개월후, 2=2개월후, 3=3개월후 만기 도래 계약
    const now = new Date();
    const monthOffset = Number(expiryMonth);
    const target = new Date(now.getFullYear(), now.getMonth() + monthOffset, 1);
    const endOfMonth = new Date(target.getFullYear(), target.getMonth() + 1, 0);
    const fmt = (d: Date) => {
      const y = d.getFullYear();
      const m = String(d.getMonth() + 1).padStart(2, '0');
      const dd = String(d.getDate()).padStart(2, '0');
      return `${y}${m}${dd}`;
    };

    // /view 엔드포인트 재활용: dateType=insuranceEndDate → 보험종료일자 범위 필터
    autoApi.getContractViews({
      storeCode: getStoreCode(orgValues) || undefined,
      dateType: 'insuranceEndDate',
      contractDateFrom: fmt(target),
      contractDateTo: fmt(endOfMonth),
      ...(collectionEmployee ? { contractor: collectionEmployee } : {}),
      ...(searchType && searchValue ? { [searchType === 'insuredName' ? 'insured' : searchType === 'vehicleNumber' ? 'vehicleNumber' : searchType]: searchValue } : {}),
    }).then((res) => {
      const result = res.data as any;
      const items = (Array.isArray(result) ? result : (result.content ?? [])).map((row: any) => ({
        ...row,
        paymentMethodName: PAYMENT_METHOD_MAP[String(row.paymentMethod)] ?? row.paymentMethod,
        ageLimitName: AGE_LIMIT_MAP[String(row.ageLimit)] ?? row.ageLimit ?? '',
        driverLimitName: DRIVER_LIMIT_MAP[String(row.driverLimit)] ?? row.driverLimit ?? '',
        coverageDetails: buildCoverageDetails(row),
      }));
      setData(items);
      setTotalCount(Array.isArray(result) ? items.length : (result.totalElements ?? items.length));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="만기차월" value={expiryMonth} onChange={setExpiryMonth} options={EXPIRY_MONTH_OPTIONS} />
          <span className="filter-label">수금사원</span>
          <SearchInput value={collectionEmployee} onChange={setCollectionEmployee} placeholder="" />
          <SelectFilter label="직접입력" value={searchType} onChange={setSearchType} options={SEARCH_TYPE_OPTIONS} />
          <SearchInput value={searchValue} onChange={setSearchValue} placeholder="검색어 입력" />
        </FilterRow>
      </FilterArea>

      <BasicTable columns={columns} data={data} title="만기리스트" totalCount={totalCount} />
    </div>
  );
}
