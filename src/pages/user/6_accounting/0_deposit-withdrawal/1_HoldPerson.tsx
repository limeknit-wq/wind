import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, SearchInput, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const HOLD_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '수수료보류', value: '수수료보류' },
  { label: '시책보류', value: '시책보류' },
];

const columns = [
  { key: 'holdNumber', label: '보류번호', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'holdType', label: '보류구분', width: 80 },
  { key: 'holdStartDate', label: '보류시작일', width: 90 },
  { key: 'holdEndDate', label: '보류종료일', width: 90 },
  { key: 'holdYn', label: '보류여부', width: 70 },
  { key: 'holdReason', label: '보류사유', width: 200 },
];

export default function HoldPerson() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('');
  const [employeeSearch, setEmployeeSearch] = useState('');
  const [holdType, setHoldType] = useState('');

  const fetchData = () => {
    accountingApi.getHoldPersons({
      storeCode: getStoreCode(orgValues) || undefined,
      baseMonth: baseMonth?.replace(/-/g, '') || undefined,
      employeeCode: employeeSearch || undefined,
      holdType: holdType || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeSearch} onChange={setEmployeeSearch} placeholder="" />
          <SelectFilter label="보류구분" value={holdType} onChange={setHoldType} options={HOLD_TYPE_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <DataTable columns={columns} data={data} title="보류자 내역" totalCount={totalCount} />
    </div>
  );
}
