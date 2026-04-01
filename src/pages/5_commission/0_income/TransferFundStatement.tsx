
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, CheckboxFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'seqno', label: '순번' },
  { key: 'accyymm', label: '업적년월' },
  { key: 'cdDept', label: '부서코드' },
  { key: 'noEmp', label: '사원번호' },
  { key: 'nmKorname', label: '사원명' },
  { key: 'accountnum', label: '계좌번호' },
  { key: 'bankname', label: '은행명' },
  { key: 'depositor', label: '예금주' },
  { key: 'transferAmt', label: '이체금액' },
  { key: 'bonsaholdAmt', label: '본사보류액' },
  { key: 'payAmount', label: '지급금액' },
  { key: 'senderMemo', label: '보내는메모' },
  { key: 'receiveMemo', label: '받는메모' },
  { key: 'ynSend', label: '전송여부' },
  { key: 'etcRemark', label: '비고' },
];

export default function TransferFundStatement() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getTransfers({ paymentMonth: performanceMonth }).then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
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
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
          <CheckboxFilter label="지급제외" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="이전자금명세서" totalCount={totalCount} />
    </div>
  );
}
