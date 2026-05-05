import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../../constants/options';

const HOLD_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '보류', value: '1' },
  { label: '정상', value: '0' },
];

const columns = [
  { key: 'paymentDate', label: '지급일자', width: 80 },
  { key: 'residentNumber', label: '주민번호', width: 120 },
  { key: 'bankCode', label: '은행코드', width: 70 },
  { key: 'bankName', label: '은행명', width: 90 },
  { key: 'accountNumber', label: '계좌번호', width: 140 },
  { key: 'accountHolder', label: '예금주', width: 80 },
  { key: 'preTaxPayment', label: '세전지급액', width: 100, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 90, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 90, align: 'right' as const },
  { key: 'amount', label: '금액', width: 100, align: 'right' as const },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employmentStatus', label: '재직구분', width: 70 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'centerName', label: '센터(팀)', width: 100 },
  { key: 'holdStatus', label: '보류대상', width: 70 },
];

export default function FcAccountTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [holdStatus, setHoldStatus] = useState('');
  const [excludeRetired, setExcludeRetired] = useState(false);
  const [employeeName, setEmployeeName] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getFcTransfer({
      storeCode: getStoreCode(orgValues) || undefined,
      performanceMonth: performanceMonth || undefined,
      holdStatus: holdStatus || undefined,
      excludeRetired: excludeRetired ? 'Y' : undefined,
      employeeName: employeeName || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="지급년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" />
          <CheckboxFilter label="퇴직자 제외" checked={excludeRetired} onChange={setExcludeRetired} />
          <SelectFilter label="보류여부" value={holdStatus} onChange={setHoldStatus} options={HOLD_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC계좌이체" totalCount={totalCount} />
    </div>
  );
}
