import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput, CheckboxFilter , getStoreCode } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions, EMPLOYEE_STATUS_OPTIONS } from '../../../constants/options';

const SEND_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: 'Y', value: 'Y' },
  { label: 'N', value: 'N' },
];

const columns = [
  { key: 'accyymm', label: '업적년월', width: 80 },
  { key: 'cdDept', label: '사업단코드', width: 80 },
  { key: 'noEmp', label: '사원코드', width: 80 },
  { key: 'nmKorname', label: '사원명', width: 70 },
  { key: 'ynRetire', label: '재적구분', width: 70 },
  { key: 'bankname', label: '은행명', width: 80 },
  { key: 'accountnum', label: '계좌번호', width: 120 },
  { key: 'depositor', label: '예금주', width: 70 },
  { key: 'transferAmt', label: '송금액', width: 100, align: 'right' as const },
  { key: 'bonsaholdAmt', label: '본사보류액', width: 100, align: 'right' as const },
  { key: 'payAmount', label: '지급액', width: 100, align: 'right' as const },
  { key: 'ynSend', label: '이체여부', width: 70 },
  { key: 'cdDept00', label: '사업단', width: 80 },
  { key: 'cdDept05', label: '본부', width: 80 },
  { key: 'cdDept06', label: '지점', width: 80 },
  { key: 'cdDept08', label: '팀', width: 80 },
  { key: 'etcRemark', label: '비고', width: 120 },
];

export default function FcAccountTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [paymentMonth, setPaymentMonth] = useState('');
  const [sendStatus, setSendStatus] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeStatus, setEmployeeStatus] = useState('');
  const [excludeRetired, setExcludeRetired] = useState(false);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getTransfers({
      storeCode: getStoreCode(orgValues),
      accyymm: paymentMonth || undefined,
      cdDept: orgValues[0] || undefined,
      headquartersCode: orgValues[1] || undefined,
      branchCode: orgValues[2] || undefined,
      teamCode: orgValues[3] || undefined,
      nmKorname: employeeName || undefined,
      ynSend: sendStatus || undefined,
    }).then((res) => {
      const result = res.data as any;
      let items = result.content ?? [];
      if (excludeRetired) {
        items = items.filter((item: any) => item.ynRetire !== 'Y');
      }
      if (employeeStatus) {
        items = items.filter((item: any) => item.ynRetire === employeeStatus);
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
          <SelectFilter label="업적년월" value={paymentMonth} onChange={setPaymentMonth} options={yearMonthOptions} />
          <SelectFilter label="재적구분" value={employeeStatus} onChange={setEmployeeStatus} options={EMPLOYEE_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명 검색" />
          <CheckboxFilter label="퇴직자 제외" checked={excludeRetired} onChange={setExcludeRetired} />
          <SelectFilter label="이체여부" value={sendStatus} onChange={setSendStatus} options={SEND_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC계좌이체" totalCount={totalCount} />
    </div>
  );
}
