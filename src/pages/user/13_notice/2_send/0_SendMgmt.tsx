import { useCallback, useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../../components/shared/FormField';
import { ArrowLeftIcon } from '../../../../components/shared/icons';
import { noticeApi } from '../../../../api/13_notice';
import type { NoticeSend, SendMethod, SendStatusCode, SendStatusUpdate } from '../../../../types/notice';
import { withComma, parseAmount } from '../utils/koreanAmount';
import { templateTypeLabel } from '../utils/templates';
import { maskName } from '../utils/mask';
import '../13_notice.css';

const SEND_STATUS_LABEL: Record<SendStatusCode, string> = {
  ready: '발송준비',
  sent: '발송완료',
  delivered: '수취완료',
  returned: '반송',
  fulfilled: '이행완료',
};

const SEND_METHOD_LABEL: Record<SendMethod, string> = {
  cert: '내용증명 등기',
  normal: '일반 등기',
  email: '전자송달',
};

const STATUS_FILTER_OPTIONS = [
  { label: '- 전체 -', value: '' },
  ...Object.entries(SEND_STATUS_LABEL).map(([value, label]) => ({ label, value })),
];
const STATUS_EDIT_OPTIONS = Object.entries(SEND_STATUS_LABEL).map(([value, label]) => ({ label, value }));
const METHOD_OPTIONS = Object.entries(SEND_METHOD_LABEL).map(([value, label]) => ({ label, value }));
const FULFILL_OPTIONS = [
  { label: '미이행', value: 'N' },
  { label: '이행완료', value: 'Y' },
];

/** 외부 발송이 시작된 상태 — 수신인 개인정보 마스킹 대상 */
const MASK_STATUSES: SendStatusCode[] = ['sent', 'delivered', 'returned', 'fulfilled'];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'title', label: '제목', width: 240, align: 'left' as const },
  { key: '_receiver', label: '수신인', width: 90 },
  { key: '_method', label: '발송방식', width: 110 },
  { key: '_status', label: '발송상태', width: 90, align: 'center' as const },
  { key: 'registeredNumber', label: '등기번호', width: 140 },
  { key: 'sentDate', label: '발송일', width: 100 },
  { key: 'deliveredDate', label: '수취일', width: 100 },
  { key: '_cost', label: '발송비용', width: 100, align: 'right' as const },
];

function toRow(s: NoticeSend, i: number) {
  const masked = MASK_STATUSES.includes(s.sendStatus);
  return {
    ...s,
    _no: i + 1,
    _receiver: masked ? maskName(s.receiverName) : s.receiverName,
    _method: s.sendMethod ? SEND_METHOD_LABEL[s.sendMethod] : '-',
    _status: SEND_STATUS_LABEL[s.sendStatus] || s.sendStatus,
    _cost: s.cost != null ? withComma(s.cost) : '',
  };
}

/* ── 발송 상세/수정 패널 ── */
function SendDetail({ send, onBack, onSaved }: { send: NoticeSend; onBack: () => void; onSaved: () => void }) {
  const [form, setForm] = useState<SendStatusUpdate>({
    sendStatus: send.sendStatus,
    sendMethod: send.sendMethod,
    registeredNumber: send.registeredNumber || '',
    deliveredDate: send.deliveredDate || '',
    fulfilledYn: send.fulfilledYn || 'N',
    cost: send.cost,
    cardName: send.cardName || '',
    cardApprovalNo: send.cardApprovalNo || '',
    memo: '',
  });
  const [saving, setSaving] = useState(false);
  const [costText, setCostText] = useState(send.cost != null ? String(send.cost) : '');

  const set = <K extends keyof SendStatusUpdate>(key: K, value: SendStatusUpdate[K]) =>
    setForm((prev) => ({ ...prev, [key]: value }));

  const handleSave = async () => {
    setSaving(true);
    try {
      await noticeApi.updateSendStatus(send.id, { ...form, cost: parseAmount(costText) || undefined });
      window.alert('발송 정보가 저장되었습니다.');
      onSaved();
    } catch {
      window.alert('저장에 실패했습니다. (서버 연결 확인)');
    } finally {
      setSaving(false);
    }
  };

  return (
    <>
      <div className="page-top-bar">
        <button type="button" className="btn btn-sm btn-outline-secondary" onClick={onBack}>
          <ArrowLeftIcon size={16} /> 목록
        </button>
        <span className="info-text">※ 발송완료 문서는 삭제할 수 없으며 개인정보는 마스킹되어 보관됩니다.</span>
      </div>

      <div className="form-stack mt-1">
        <FormTable
          title="대상 문서"
          fields={[
            [
              { label: '문서번호', value: send.docNumber || '-' },
              { label: '통지 종류', value: send.templateType ? templateTypeLabel(send.templateType) : '-' },
            ],
            [
              { label: '제목', span: 3, value: send.title || '-' },
            ],
          ]}
        />

        <FormTable
          title="발송 상태 수정"
          fields={[
            [
              { label: '발송상태', value: <FormSelect value={form.sendStatus} onChange={(v) => set('sendStatus', v as SendStatusCode)} options={STATUS_EDIT_OPTIONS} width={140} /> },
              { label: '발송방식', value: <FormSelect value={form.sendMethod || ''} onChange={(v) => set('sendMethod', (v || undefined) as SendMethod)} options={[{ label: '- 선택 -', value: '' }, ...METHOD_OPTIONS]} width={140} /> },
            ],
            [
              { label: '등기번호', value: <FormInput value={form.registeredNumber} onChange={(v) => set('registeredNumber', v)} width={160} /> },
              { label: '수취일', value: <FormDate value={form.deliveredDate} onChange={(v) => set('deliveredDate', v)} /> },
            ],
            [
              { label: '이행여부', value: <FormSelect value={form.fulfilledYn || 'N'} onChange={(v) => set('fulfilledYn', v as 'Y' | 'N')} options={FULFILL_OPTIONS} width={120} /> },
            ],
          ]}
        />

        <FormTable
          title="발송비용 / 카드정보"
          fields={[
            [
              { label: '발송비용', value: <FormInput value={costText ? withComma(parseAmount(costText)) : ''} onChange={setCostText} width={140} placeholder="숫자만 입력" /> },
              { label: '결제카드', value: <FormInput value={form.cardName} onChange={(v) => set('cardName', v)} width={160} /> },
            ],
            [
              { label: '카드 승인번호', value: <FormInput value={form.cardApprovalNo} onChange={(v) => set('cardApprovalNo', v)} width={160} /> },
            ],
            [
              { label: '메모', span: 3, value: <FormTextarea value={form.memo} onChange={(v) => set('memo', v)} rows={2} width={400} /> },
            ],
          ]}
        />

        <div>
          <div className="section-title">발송 이력</div>
          {send.history && send.history.length > 0 ? (
            <ul className="notice-history">
              {send.history.map((h) => (
                <li key={h.id} className="notice-history-item">
                  <span className="notice-history-at">{h.at}</span>
                  <span>{h.action}</span>
                  {h.memo && <span className="notice-history-memo">— {h.memo}</span>}
                </li>
              ))}
            </ul>
          ) : (
            <div className="notice-history-empty">발송 이력이 없습니다.</div>
          )}
        </div>

        <div className="page-actions-center">
          <button type="button" className="btn btn-outline-secondary" onClick={onBack}>취소</button>
          <button type="button" className="btn btn-primary" disabled={saving} onClick={handleSave}>저장</button>
        </div>
      </div>
    </>
  );
}

export default function SendMgmt() {
  const [keyword, setKeyword] = useState('');
  const [sendStatus, setSendStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [list, setList] = useState<NoticeSend[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selected, setSelected] = useState<NoticeSend | null>(null);

  const fetchData = useCallback(() => {
    noticeApi.getSendList({
      keyword: keyword || undefined,
      sendStatus: sendStatus || undefined,
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const arr = Array.isArray(result) ? result : (result?.content ?? []);
      setList(Array.isArray(arr) ? arr : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(arr) ? arr.length : 0));
    }).catch(() => {
      setList([]);
      setTotalCount(0);
    });
  }, [keyword, sendStatus, startDate, endDate]);

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div className="page-content">
      {selected ? (
          <SendDetail send={selected} onBack={() => setSelected(null)} onSaved={() => { setSelected(null); fetchData(); }} />
        ) : (
          <>
            <FilterArea onSearch={fetchData} showExcel>
              <FilterRow>
                <SelectFilter label="발송상태" value={sendStatus} onChange={setSendStatus} options={STATUS_FILTER_OPTIONS} />
                <TextFilter label="제목/문서번호" value={keyword} onChange={setKeyword} placeholder="검색어" width={160} />
                <DateRangeFilter label="발송일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
              </FilterRow>
            </FilterArea>

            <div className="mt-1">
              <BasicTable
                columns={columns}
                data={list.map(toRow)}
                title="발송관리"
                totalCount={totalCount}
                onRowClick={(row) => row?.id && setSelected(list.find((s) => s.id === row.id) || null)}
                scrollable
              />
            </div>
          </>
        )}
    </div>
  );
}
