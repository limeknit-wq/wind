
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput, CheckboxFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions, HOLD_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'accyymm', label: '업적일자' },
  { key: 'dtRegist', label: '지급일자' },
  { key: 'noEmp', label: '주민번호' },
  { key: 'cdDept', label: '은행코드' },
  { key: 'bankname', label: '은행명' },
  { key: 'accountnum', label: '계좌번호' },
  { key: 'depositor', label: '예금주' },
  { key: 'transferAmt', label: '세전지급액' },
  { key: 'bonsaholdAmt', label: '소득세' },
  { key: 'payAmount', label: '주민세' },
  { key: 'senderMemo', label: '금액' },
  { key: 'nmKorname', label: '사원명' },
  { key: 'noEmp', label: '사원코드' },
  { key: 'receiveMemo', label: '재적구분' },
  { key: 'cdDept', label: '사업단' },
  { key: 'etcRemark', label: '본부' },
  { key: 'ynSend', label: '지점' },
  { key: 'noRegist', label: '센터(팀)' },
  { key: 'seqno', label: '보류대상' },
];

export default function FcAccountTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [paymentMonth, setPaymentMonth] = useState('');
  const [holdStatus, setHoldStatus] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getTransfers({ accyymm: paymentMonth || undefined }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? []);
      setTotalCount(result.totalElements ?? 0);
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
          <OrgFilter />
          <SelectFilter label="지급년월" value={paymentMonth} onChange={setPaymentMonth} options={yearMonthOptions} />
          <SearchInput placeholder="사원" />
        </FilterRow>
        <FilterRow>
          <CheckboxFilter label="퇴직자 제외" />
          <SelectFilter label="보류여부" value={holdStatus} onChange={setHoldStatus} options={HOLD_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC계좌이체" totalCount={totalCount} />
    </div>
  );
}
