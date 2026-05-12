import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { autoApi } from '../../../../api/8_auto';

const EXPIRY_MONTH_OPTIONS = [
  { label: '당월', value: '0' },
  { label: '1개월전', value: '1' },
  { label: '2개월전', value: '2' },
  { label: '3개월전', value: '3' },
];

const SEARCH_TYPE_OPTIONS = [
  { label: '피보험자명', value: 'insuredName' },
  { label: '피보험자번호', value: 'insuredNumber' },
  { label: '차량번호', value: 'vehicleNumber' },
];

const columns = [
  { key: 'category', label: '구분', width: 60 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'insuranceEndDate', label: '만기일자', width: 90 },
  { key: 'insuredName', label: '피보험자명', width: 80 },
  { key: 'insuredNumber', label: '피보험자번호', width: 110 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'vehicleModelCode', label: '차명코드', width: 80 },
  { key: 'modelYear', label: '연식', width: 50 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 80 },
  { key: 'paymentMethod', label: '납입방법', width: 70 },
  { key: 'premium', label: '보험료', width: 100, align: 'right' as const },
  { key: 'ageLimitType', label: '연령한정', width: 70 },
  { key: 'driverLimitType', label: '운전자한정', width: 80 },
  { key: 'coverageDetails', label: '담보사항', width: 120 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'mobilePhone', label: '휴대폰', width: 110 },
  { key: 'recruitEmployeeName', label: '모집사원', width: 80 },
  { key: 'collectionEmployeeName', label: '수금사원', width: 80 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
];

export default function ExpiryList() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [expiryMonth, setExpiryMonth] = useState('0');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [searchType, setSearchType] = useState('insuredName');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = () => {
    // Calculate date range based on expiryMonth offset
    const now = new Date();
    const offset = -Number(expiryMonth);
    const targetYear = now.getFullYear();
    const targetMonth = now.getMonth() + offset;
    const start = new Date(targetYear, targetMonth, 1);
    const end = new Date(targetYear, targetMonth + 1, 0);
    const fmt = (d: Date) => {
      const y = d.getFullYear();
      const m = String(d.getMonth() + 1).padStart(2, '0');
      const dd = String(d.getDate()).padStart(2, '0');
      return `${y}-${m}-${dd}`;
    };

    autoApi.getExpiryContracts({
      storeCode: getStoreCode(orgValues) || undefined,
      endDateFrom: fmt(start),
      endDateTo: fmt(end),
      ...(collectionEmployee ? { contractor: collectionEmployee } : {}),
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
          <SelectFilter label="만기차월" value={expiryMonth} onChange={setExpiryMonth} options={EXPIRY_MONTH_OPTIONS} />
          <span className="filter-label">수금사원</span>
          <SearchInput value={collectionEmployee} onChange={setCollectionEmployee} placeholder="" />
          <SelectFilter label="직접입력" value={searchType} onChange={setSearchType} options={SEARCH_TYPE_OPTIONS} />
          <SearchInput value={searchValue} onChange={setSearchValue} placeholder="검색어 입력" />
        </FilterRow>
      </FilterArea>

      <DataTable columns={columns} data={data} title="만기리스트" totalCount={totalCount} />
    </div>
  );
}
