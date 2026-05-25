import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, SearchInput, CheckboxFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const HOLD_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '보류', value: '1' },
  { label: '정상', value: '0' },
];

const columns = [
  { key: 'performanceDate', label: '업적일자', width: 70 },
  { key: 'paymentDate', label: '지급일자', width: 85 },
  { key: 'residentNumber', label: '주민번호', width: 120 },
  { key: 'bankCode', label: '은행코드', width: 55 },
  { key: 'bankName', label: '은행명', width: 80 },
  { key: 'accountNumber', label: '계좌번호', width: 140 },
  { key: 'accountHolder', label: '예금주', width: 70 },
  { key: 'preTaxPayment', label: '세전지급액', width: 100, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 80, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 80, align: 'right' as const },
  { key: 'amount', label: '금액', width: 100, align: 'right' as const },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employmentStatus', label: '재직구분', width: 60 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'centerName', label: '센터(팀)', width: 90 },
  { key: 'holdStatus', label: '보류대상', width: 60 },
];

export default function FcAccountTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [holdStatus, setHoldStatus] = useState('');
  const [excludeRetired, setExcludeRetired] = useState(true);
  const [employeeName, setEmployeeName] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');

  const fetchData = () => {
    accountingApi.getFcTransfer({
      storeCode: getStoreCode(orgValues) || undefined,
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      holdStatus: holdStatus || undefined,
      excludeRetired: excludeRetired ? 'Y' : undefined,
      employeeName: employeeName || undefined,
      employeeCode: employeeCode || undefined,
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="지급년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <span className="filter-label">사원코드</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="" />
          <span className="filter-label">사원명</span>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="" />
          <CheckboxFilter label="퇴직자 제외" checked={excludeRetired} onChange={setExcludeRetired} />
          <SelectFilter label="보류여부" value={holdStatus} onChange={setHoldStatus} options={HOLD_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <BasicTable columns={columns} data={data} title="최종 인별 지급 파일" totalCount={totalCount} />
    </div>
  );
}
