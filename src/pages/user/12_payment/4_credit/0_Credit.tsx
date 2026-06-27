import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect } from '../../../../components/shared/FormField';
import { paymentApi } from '../../../../api/12_payment';
import type { Credit as CreditType } from '../../../../types/payment';
import '../payment.css';

const TYPE_FILTER_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '충전', value: '충전' },
  { label: '차감', value: '차감' },
  { label: '만료', value: '만료' },
];

const CHARGE_TYPE_OPTIONS = ['충전', '차감'];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'date', label: '일자', width: 110 },
  { key: 'type', label: '구분', width: 80, align: 'center' as const },
  { key: 'amount', label: '변동금액(원)', width: 120, align: 'right' as const },
  { key: 'balance', label: '잔액(원)', width: 120, align: 'right' as const },
  { key: 'expireDate', label: '유효기간', width: 110 },
  { key: 'description', label: '내용', width: 220 },
];

function addRowNumbers(rows: CreditType[]) {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

function formatWon(n: number) {
  return n.toLocaleString() + '원';
}

export default function Credit() {
  const [data, setData] = useState<CreditType[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [filterType, setFilterType] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const [chargeType, setChargeType] = useState('충전');
  const [chargeAmount, setChargeAmount] = useState('');
  const [chargeDesc, setChargeDesc] = useState('');


  const fetchData = () => {
    paymentApi
      .getCredits({
        type: filterType || undefined,
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      })
      .then((res) => {
        const list = Array.isArray(res.data) ? res.data : [];
        setData(list);
        setTotalCount(list.length);
      })
      .catch(() => {
        setData([]);
        setTotalCount(0);
      });
  };

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 현재 잔액: 가장 최근 내역의 balance (목록은 최신순 가정, 비면 0)
  const currentBalance = data.length > 0 ? data[0].balance : 0;
  const totalCharged = data.filter((d) => d.type === '충전').reduce((s, d) => s + Math.abs(d.amount), 0);
  const totalUsed = data.filter((d) => d.type === '차감').reduce((s, d) => s + Math.abs(d.amount), 0);

  const handleCharge = () => {
    const amount = Number(chargeAmount) || 0;
    if (amount <= 0) return;
    paymentApi
      .chargeCredit({ type: chargeType, amount, description: chargeDesc || undefined })
      .then(() => {
        setChargeAmount('');
        setChargeDesc('');
        fetchData();
      })
      .catch(() => {});
  };

  return (
    <div className="page-content">
      <div className="pay-balance-card">
        <div className="pay-balance-item">
          <span className="pay-balance-label">현재 크레딧 잔액</span>
          <span className="pay-balance-value accent">{formatWon(currentBalance)}</span>
        </div>
        <div className="pay-balance-item">
          <span className="pay-balance-label">누적 충전</span>
          <span className="pay-balance-value">{formatWon(totalCharged)}</span>
        </div>
        <div className="pay-balance-item">
          <span className="pay-balance-label">누적 사용</span>
          <span className="pay-balance-value">{formatWon(totalUsed)}</span>
        </div>
      </div>

      <div className="mt-2">
        <FormTable
          title="크레딧 충전/차감"
          fields={[
            [
              { label: '구분', value: <FormSelect value={chargeType} onChange={setChargeType} options={CHARGE_TYPE_OPTIONS} width={120} />, required: true },
              { label: '금액(원)', value: <FormInput type="number" value={chargeAmount} onChange={setChargeAmount} width={160} />, required: true },
            ],
            [
              { label: '내용', value: <FormInput value={chargeDesc} onChange={setChargeDesc} width={400} />, span: 3 },
            ],
          ]}
        />
      </div>

      <div className="info-text mt-1">
        ※ 크레딧은 유효기간이 지나면 자동 만료되며, 만료 크레딧은 환불되지 않습니다.
      </div>

      <div className="page-actions-center mt-1">
        <button type="button" className="btn btn-primary" onClick={handleCharge}>처리</button>
      </div>

      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="구분" value={filterType} onChange={setFilterType} options={TYPE_FILTER_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="크레딧 내역"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
