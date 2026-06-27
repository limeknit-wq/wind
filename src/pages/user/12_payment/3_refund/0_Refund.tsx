import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormRadio, FormTextarea } from '../../../../components/shared/FormField';
import { paymentApi } from '../../../../api/12_payment';
import type { Refund as RefundType } from '../../../../types/payment';
import '../payment.css';

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '승인대기', value: '승인대기' },
  { label: '승인', value: '승인' },
  { label: '반려', value: '반려' },
];

const REFUND_TYPE_OPTIONS = ['전액', '부분'];
const REFUND_METHOD_OPTIONS = ['카드취소', '계좌이체', '크레딧'];

const PRODUCT_OPTIONS = [
  { label: '- 선택 -', value: '' },
  { label: '상담지원 기본권', value: '상담지원 기본권' },
  { label: '상담지원 프리미엄권', value: '상담지원 프리미엄권' },
  { label: '단건 상담지원', value: '단건 상담지원' },
];

interface RefundForm {
  productName: string;
  paymentAmount: string;
  refundType: string;
  refundAmount: string;
  refundMethod: string;
  reason: string;
}

const EMPTY_FORM: RefundForm = {
  productName: '',
  paymentAmount: '',
  refundType: '전액',
  refundAmount: '',
  refundMethod: '카드취소',
  reason: '',
};

function addRowNumbers(rows: RefundType[]) {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

export default function Refund() {
  const [data, setData] = useState<RefundType[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [filterStatus, setFilterStatus] = useState('승인대기');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const [form, setForm] = useState<RefundForm>(EMPTY_FORM);


  const fetchData = () => {
    paymentApi
      .getRefunds({
        status: filterStatus || undefined,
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

  const setField = (key: keyof RefundForm, value: string) =>
    setForm((prev) => {
      const next = { ...prev, [key]: value };
      // 전액 선택 시 환불금액을 원결제 금액과 동기화
      if (key === 'refundType' && value === '전액') next.refundAmount = next.paymentAmount;
      if (key === 'paymentAmount' && next.refundType === '전액') next.refundAmount = value;
      return next;
    });

  const handleRequest = () => {
    const body: RefundType = {
      productName: form.productName,
      paymentAmount: Number(form.paymentAmount) || 0,
      refundType: form.refundType,
      refundAmount: Number(form.refundAmount) || 0,
      refundMethod: form.refundMethod,
      reason: form.reason,
      status: '승인대기',
    };
    paymentApi
      .requestRefund(body)
      .then(() => {
        setForm(EMPTY_FORM);
        fetchData();
      })
      .catch(() => {});
  };

  const handleApprove = (row: RefundType, nextStatus: string) => {
    if (row.id == null) return;
    paymentApi
      .approveRefund(row.id, { status: nextStatus })
      .then(() => fetchData())
      .catch(() => {});
  };

  const isFull = form.refundType === '전액';

  const columns = [
    { key: '_no', label: 'NO', width: 50, align: 'center' as const },
    { key: 'requestDate', label: '요청일자', width: 100 },
    { key: 'payerName', label: '신청자', width: 90 },
    { key: 'productName', label: '상품/이용권', width: 180 },
    { key: 'paymentAmount', label: '원결제액(원)', width: 110, align: 'right' as const },
    { key: 'refundType', label: '환불유형', width: 80, align: 'center' as const },
    { key: 'refundAmount', label: '환불액(원)', width: 110, align: 'right' as const },
    { key: 'refundMethod', label: '환불수단', width: 90, align: 'center' as const },
    { key: 'reason', label: '사유', width: 180 },
    { key: 'status', label: '상태', width: 80, align: 'center' as const },
    {
      key: '_action',
      label: '처리',
      width: 150,
      align: 'center' as const,
      render: (_v: any, row: RefundType) =>
        row.status === '승인대기' ? (
          <div className="flex-center gap-4">
            <button type="button" className="btn btn-sm btn-primary" onClick={() => handleApprove(row, '승인')}>승인</button>
            <button type="button" className="btn btn-sm btn-danger" onClick={() => handleApprove(row, '반려')}>반려</button>
          </div>
        ) : (
          <span className="info-text">{row.status}</span>
        ),
    },
  ];

  return (
    <div className="page-content">
      <FormTable
        title="환불요청"
        fields={[
          [
            { label: '상품/이용권', value: <FormSelect value={form.productName} onChange={(v) => setField('productName', v)} options={PRODUCT_OPTIONS} width={200} />, required: true },
            { label: '원결제 금액(원)', value: <FormInput type="number" value={form.paymentAmount} onChange={(v) => setField('paymentAmount', v)} width={140} />, required: true },
          ],
          [
            { label: '환불유형', value: <FormRadio name="refundType" value={form.refundType} onChange={(v) => setField('refundType', v)} options={REFUND_TYPE_OPTIONS} />, required: true },
            { label: '환불금액(원)', value: <FormInput type="number" value={form.refundAmount} onChange={(v) => setField('refundAmount', v)} width={140} disabled={isFull} />, required: true },
          ],
          [
            { label: '환불수단', value: <FormSelect value={form.refundMethod} onChange={(v) => setField('refundMethod', v)} options={REFUND_METHOD_OPTIONS} width={140} />, required: true },
          ],
          [
            { label: '환불사유', value: <FormTextarea value={form.reason} onChange={(v) => setField('reason', v)} rows={3} width={400} />, span: 3, required: true },
          ],
        ]}
      />

      <div className="info-text mt-1">
        ※ 전액 선택 시 환불금액은 원결제 금액과 동일하게 처리됩니다. 카드 결제 건은 카드취소로 PG를 통해 처리됩니다.
      </div>

      <div className="page-actions-center mt-1">
        <button type="button" className="btn btn-primary" onClick={handleRequest}>환불요청</button>
      </div>

      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <DateRangeFilter label="요청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="환불요청 현황"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
