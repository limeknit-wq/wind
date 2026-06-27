import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, DateRangeFilter, TextFilter } from '../../../../components/shared/FilterField';
import { paymentApi } from '../../../../api/12_payment';
import type { PaymentConfirm as PaymentConfirmType } from '../../../../types/payment';
import '../payment.css';

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '입금대기', value: '입금대기' },
  { label: '입금확인', value: '입금확인' },
  { label: '지급완료', value: '지급완료' },
];

const METHOD_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '카드', value: '카드' },
  { label: '계좌이체', value: '계좌이체' },
  { label: '가상계좌', value: '가상계좌' },
  { label: '크레딧', value: '크레딧' },
];

function addRowNumbers(rows: PaymentConfirmType[]) {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

export default function PaymentConfirm() {
  const [data, setData] = useState<PaymentConfirmType[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [filterStatus, setFilterStatus] = useState('');
  const [filterMethod, setFilterMethod] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [keyword, setKeyword] = useState('');


  const fetchData = () => {
    paymentApi
      .getConfirmList({
        status: filterStatus || undefined,
        method: filterMethod || undefined,
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
        keyword: keyword || undefined,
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

  const handleProcess = (row: PaymentConfirmType, nextStatus: string) => {
    if (row.id == null) return;
    paymentApi
      .confirmPayment(row.id, { status: nextStatus })
      .then(() => fetchData())
      .catch(() => {});
  };

  const columns = [
    { key: '_no', label: 'NO', width: 50, align: 'center' as const },
    { key: 'paymentDate', label: '결제일자', width: 100 },
    { key: 'payerName', label: '결제자', width: 90 },
    { key: 'payerOrg', label: '소속', width: 120 },
    { key: 'productName', label: '상품/이용권', width: 180 },
    { key: 'amount', label: '금액(원)', width: 110, align: 'right' as const },
    { key: 'method', label: '결제수단', width: 90, align: 'center' as const },
    { key: 'approvalNo', label: 'PG승인번호', width: 130 },
    { key: 'status', label: '상태', width: 90, align: 'center' as const },
    {
      key: '_action',
      label: '처리',
      width: 150,
      align: 'center' as const,
      render: (_v: any, row: PaymentConfirmType) => (
        <div className="flex-center">
          {row.status === '입금대기' && (
            <button type="button" className="btn btn-sm btn-primary" onClick={() => handleProcess(row, '입금확인')}>입금확인</button>
          )}
          {row.status === '입금확인' && (
            <button type="button" className="btn btn-sm btn-primary" onClick={() => handleProcess(row, '지급완료')}>지급처리</button>
          )}
          {row.status === '지급완료' && <span className="info-text">완료</span>}
        </div>
      ),
    },
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <DateRangeFilter label="결제일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_OPTIONS} />
          <SelectFilter label="결제수단" value={filterMethod} onChange={setFilterMethod} options={METHOD_OPTIONS} />
          <TextFilter label="검색" value={keyword} onChange={setKeyword} placeholder="결제자/상품" />
        </FilterRow>
      </FilterArea>

      <div className="pay-notice">
        <div className="pay-notice-title">처리 안내</div>
        <ul>
          <li>입금이 확인된 건은 입금확인 후 지급처리하며, 카드정보는 저장하지 않고 PG 승인번호만 보관합니다.</li>
          <li>결제 완료가 상담 성사·계약·수수료를 보장하지 않습니다.</li>
        </ul>
      </div>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="결제확인함"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
