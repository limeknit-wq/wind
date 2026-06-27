import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, DateRangeFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect } from '../../../../components/shared/FormField';
import { paymentApi } from '../../../../api/12_payment';
import type { PaymentRequest as PaymentRequestType, PaymentModel } from '../../../../types/payment';
import '../payment.css';

const MODEL_TABS: { key: PaymentModel; label: string }[] = [
  { key: 'ROOT_SEND', label: 'ROOT 결제전송' },
  { key: 'PAY_LINK', label: '결제링크 발송' },
  { key: 'BRANCH_HQ', label: '지사↔본사 결제요청' },
];

const MODEL_LABEL: Record<string, string> = {
  ROOT_SEND: 'ROOT 결제전송',
  PAY_LINK: '결제링크 발송',
  BRANCH_HQ: '지사↔본사 결제요청',
};

const listColumns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'requestDate', label: '요청일자', width: 100 },
  { key: '_model', label: '결제모델', width: 140 },
  { key: '_direction', label: '구분', width: 60, align: 'center' as const },
  { key: 'productName', label: '상품/이용권', width: 180 },
  { key: 'amount', label: '금액(원)', width: 110, align: 'right' as const },
  { key: 'payerName', label: '대상자', width: 90 },
  { key: 'counterpartOrg', label: '상대조직', width: 110 },
  { key: 'status', label: '상태', width: 90, align: 'center' as const },
];

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '요청', value: '요청' },
  { label: '발송완료', value: '발송완료' },
  { label: '결제완료', value: '결제완료' },
  { label: '만료', value: '만료' },
  { label: '취소', value: '취소' },
];

const PRODUCT_OPTIONS = [
  { label: '- 선택 -', value: '' },
  { label: '상담지원 기본권', value: '상담지원 기본권' },
  { label: '상담지원 프리미엄권', value: '상담지원 프리미엄권' },
  { label: '단건 상담지원', value: '단건 상담지원' },
];

function addDisplay(rows: PaymentRequestType[]) {
  return rows.map((r, i) => ({
    ...r,
    _no: i + 1,
    _model: MODEL_LABEL[r.model] ?? r.model,
    _direction: r.direction === 'SEND' ? '송신' : '수신',
  }));
}

interface RequestForm {
  productName: string;
  amount: string;
  payerName: string;
  payerContact: string;
  counterpartOrg: string;
}

const EMPTY_FORM: RequestForm = {
  productName: '',
  amount: '',
  payerName: '',
  payerContact: '',
  counterpartOrg: '',
};

export default function PaymentRequest() {
  const [activeModel, setActiveModel] = useState<PaymentModel>('ROOT_SEND');
  const [data, setData] = useState<PaymentRequestType[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const [filterStatus, setFilterStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [keyword, setKeyword] = useState('');

  const [form, setForm] = useState<RequestForm>(EMPTY_FORM);

  const fetchData = () => {
    paymentApi
      .getRequests({
        model: activeModel,
        status: filterStatus || undefined,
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
  }, [activeModel]);

  const setField = (key: keyof RequestForm, value: string) =>
    setForm((prev) => ({ ...prev, [key]: value }));

  const buildBody = (): PaymentRequestType => ({
    model: activeModel,
    direction: 'SEND',
    productName: form.productName,
    amount: Number(form.amount) || 0,
    payerName: form.payerName,
    payerContact: form.payerContact || undefined,
    counterpartOrg: activeModel === 'BRANCH_HQ' ? form.counterpartOrg : undefined,
    status: '요청',
  });

  const handleSubmit = () => {
    const action =
      activeModel === 'PAY_LINK'
        ? paymentApi.sendLink(buildBody())
        : paymentApi.createRequest(buildBody());
    action
      .then(() => {
        setForm(EMPTY_FORM);
        fetchData();
      })
      .catch(() => {});
  };

  const isLink = activeModel === 'PAY_LINK';
  const isBranchHq = activeModel === 'BRANCH_HQ';

  const submitLabel = isLink ? '결제링크 발송' : isBranchHq ? '결제요청 전송' : 'ROOT 결제전송';

  /* 모델별 안내 문구 */
  const modelGuide: Record<PaymentModel, string> = {
    ROOT_SEND: '결제 요청을 ROOT로 전송하면 대상 설계사가 ROOT 화면에서 결제를 완료합니다. 본 화면에서 직접 카드 결제를 진행하지 않습니다.',
    PAY_LINK: '결제링크를 휴대폰·이메일로 발송하면 대상자가 링크에서 직접 결제합니다. 카드정보는 PG가 처리하며 시스템에는 승인결과만 저장됩니다.',
    BRANCH_HQ: '지사와 본사 간 결제요청을 송수신합니다. 수신 측은 결제확인함에서 처리 결과를 확인합니다.',
  };

  return (
    <div className="page-content">
      <div className="sub-tabs pay-model-tabs">
        {MODEL_TABS.map((tab) => {
          const tabBtn = (
            <button
              key={tab.key}
              type="button"
              className={`sub-tab${activeModel === tab.key ? ' active' : ''}`}
              onClick={() => setActiveModel(tab.key)}
            >
              {tab.label}
            </button>
          );
          return tabBtn;
        })}
      </div>

      <FormTable
        title={MODEL_LABEL[activeModel]}
        fields={[
          [
            { label: '상품/이용권', value: <FormSelect value={form.productName} onChange={(v) => setField('productName', v)} options={PRODUCT_OPTIONS} width={200} />, required: true },
            { label: '금액(원)', value: <FormInput type="number" value={form.amount} onChange={(v) => setField('amount', v)} width={140} />, required: true },
          ],
          [
            { label: isBranchHq ? '대상 담당자' : '대상 설계사', value: <FormInput value={form.payerName} onChange={(v) => setField('payerName', v)} width={140} />, required: true },
            {
              label: isLink ? '발송 연락처' : isBranchHq ? '상대 조직' : '대상 연락처',
              value: isBranchHq
                ? <FormInput value={form.counterpartOrg} onChange={(v) => setField('counterpartOrg', v)} width={200} />
                : <FormInput value={form.payerContact} onChange={(v) => setField('payerContact', v)} placeholder={isLink ? '휴대폰/이메일' : ''} width={200} />,
              required: isLink,
            },
          ],
        ]}
      />

      <div className="pay-notice">
        <div className="pay-notice-title">필수 고지</div>
        <ul>
          <li>{modelGuide[activeModel]}</li>
          <li>상담 성사·계약 체결·수수료 발생을 보장하지 않습니다.</li>
          <li>카드정보는 결제대행사(PG)가 처리하며, 시스템에는 승인 결과만 저장됩니다.</li>
        </ul>
      </div>

      <div className="page-actions-center mt-1">
        <button type="button" className="btn btn-primary" onClick={handleSubmit}>{submitLabel}</button>
      </div>

      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <DateRangeFilter label="요청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_OPTIONS} />
          <TextFilter label="검색" value={keyword} onChange={setKeyword} placeholder="대상자/상품" />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={listColumns}
        data={addDisplay(data)}
        title="송수신 내역"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
