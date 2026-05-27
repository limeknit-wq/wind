import { useEffect, useState } from 'react';
import type { PlannerPaymentDetail } from '../../types';
import { plannerApi } from '../../api/100_planner';
import FcModal from './FcModal';

interface Props {
  orderId: string | null;
  open: boolean;
  onClose: () => void;
  /** 결제 취소 성공 시 부모 목록 재조회 트리거. */
  onAfterCancel?: () => void;
}

const PURPOSE_KOR: Record<string, string> = {
  POINT_CHARGE: '포인트 충전',
  DB_PURCHASE: 'DB 스토어',
  EDU_PURCHASE: '교육·특강',
};

const METHOD_KOR: Record<string, string> = {
  CARD: '카드 결제',
  EASY_PAY: '간편결제',
  TRANSFER: '계좌이체',
  VIRTUAL_ACCOUNT: '가상계좌',
  MOBILE_PHONE: '휴대폰 결제',
  GIFT_CERTIFICATE: '상품권',
};

const STATUS_KOR: Record<string, { text: string; type: 'completed' | 'pending' | 'failed' }> = {
  READY: { text: '결제중', type: 'pending' },
  IN_PROGRESS: { text: '결제중', type: 'pending' },
  WAITING_FOR_DEPOSIT: { text: '입금대기', type: 'pending' },
  DONE: { text: '결제완료', type: 'completed' },
  CANCELED: { text: '취소', type: 'failed' },
  PARTIAL_CANCELED: { text: '부분취소', type: 'failed' },
  FAILED: { text: '실패', type: 'failed' },
  ABORTED: { text: '중단', type: 'failed' },
  EXPIRED: { text: '만료', type: 'failed' },
};

const BANK_LABELS: Record<string, string> = {
  '11': '농협', '20': '우리', '23': 'SC제일', '27': '한국씨티', '31': '대구', '32': '부산',
  '34': '광주', '35': '제주', '37': '전북', '39': '경남', '45': '새마을', '48': '신협',
  '50': '저축', '64': '산림', '71': '우체국', '81': '하나', '88': '신한',
  '90': '카카오뱅크', '92': '토스뱅크', '89': '케이뱅크', '04': 'KB국민', '03': '기업', '02': '산업',
};

const SLUG_KOR: Record<string, string> = {
  charge: '차금차금 DB',
  megacare: '메가케어 DB',
  daiku: '다큐상조 DB',
  refund: '환급금 DB',
  fingerprint: '지문적성 DB',
};

function formatDt(s: string | null | undefined): string {
  if (!s) return '-';
  const m = s.match(/^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})/);
  return m ? `${m[1]}.${m[2]}.${m[3]} ${m[4]}:${m[5]}` : s;
}

function bankLabel(code: string | null | undefined): string {
  if (!code) return '-';
  return BANK_LABELS[code] ?? `은행코드 ${code}`;
}

export default function PaymentDetailModal({ orderId, open, onClose, onAfterCancel }: Props) {
  const [detail, setDetail] = useState<PlannerPaymentDetail | null>(null);
  const [balance, setBalance] = useState<number | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // 가상계좌 환불계좌 입력 (carded는 카드사 자동 환불이라 form 불필요)
  const [refundBank, setRefundBank] = useState('');
  const [refundAccount, setRefundAccount] = useState('');
  const [refundHolder, setRefundHolder] = useState('');
  const [cancelling, setCancelling] = useState(false);
  const [cancelError, setCancelError] = useState<string | null>(null);

  useEffect(() => {
    if (!open || !orderId) return;
    let cancelled = false;
    setLoading(true);
    setError(null);
    setCancelError(null);
    setDetail(null);
    setBalance(null);
    setRefundBank('');
    setRefundAccount('');
    setRefundHolder('');
    Promise.all([
      plannerApi.payment.getDetail(orderId),
      plannerApi.points.getBalance().catch(() => null),
    ])
      .then(([detailRes, balRes]) => {
        if (cancelled) return;
        setDetail(detailRes.data);
        if (balRes) setBalance(balRes.data.balance ?? 0);
      })
      .catch((e) => {
        if (cancelled) return;
        setError(e instanceof Error ? e.message : '결제 정보 조회 실패');
      })
      .finally(() => { if (!cancelled) setLoading(false); });
    return () => { cancelled = true; };
  }, [open, orderId]);

  const isPointCharge = detail?.purpose === 'POINT_CHARGE';
  const isPurchase = detail?.purpose === 'DB_PURCHASE' || detail?.purpose === 'EDU_PURCHASE';
  const isVirtual = detail?.method === 'VIRTUAL_ACCOUNT';
  // 취소 가능 조건: POINT_CHARGE + paymentKey 존재 + DONE/PARTIAL_CANCELED + 잔여 취소 가능액 > 0
  const cancellable =
    isPointCharge
    && !!detail?.paymentKey
    && (detail?.status === 'DONE' || detail?.status === 'PARTIAL_CANCELED')
    && (detail?.balanceAmount ?? 0) > 0;
  const refundCandidate = detail?.balanceAmount ?? detail?.approvedAmount ?? 0;
  const balanceShort = cancellable && balance !== null && refundCandidate > 0 && balance < refundCandidate;

  const handleCancel = async () => {
    if (!detail || !orderId) return;
    if (isVirtual && (!refundBank.trim() || !refundAccount.trim() || !refundHolder.trim())) {
      setCancelError('가상계좌 결제 취소는 환불받을 계좌 정보가 필요합니다.');
      return;
    }
    setCancelling(true);
    setCancelError(null);
    try {
      const body: Record<string, unknown> = { cancelReason: '사용자 요청' };
      if (isVirtual) {
        body.refundReceiveAccount = {
          bank: refundBank.trim(),
          accountNumber: refundAccount.trim(),
          holderName: refundHolder.trim(),
        };
      }
      const res = await plannerApi.payment.cancel(orderId, body as any);
      setDetail(res.data);
      // 잔액도 다시 반영
      plannerApi.points.getBalance()
        .then((b) => setBalance(b.data.balance ?? 0))
        .catch(() => {});
      onAfterCancel?.();
    } catch (e) {
      const msg = e instanceof Error ? e.message : '결제 취소 실패';
      setCancelError(msg);
    } finally {
      setCancelling(false);
    }
  };

  return (
    <FcModal title="결제 상세" open={open} onClose={onClose} size="lg">
      {loading && <p className="fcpdm-empty">불러오는 중...</p>}
      {!loading && error && <p className="fcpdm-empty fcpdm-empty--err">{error}</p>}
      {!loading && !error && detail && (
        <div className="fcpdm">
          <div className="fcpdm-header">
            <h3 className="fcpdm-order-name">{detail.orderName}</h3>
            <span className={`fcpdm-status fcpdm-status--${STATUS_KOR[detail.status]?.type ?? 'failed'}`}>
              {STATUS_KOR[detail.status]?.text ?? detail.status}
            </span>
          </div>

          <dl className="fcpdm-info">
            <Field label="주문번호" value={detail.orderId} mono />
            <Field label="결제 목적" value={PURPOSE_KOR[detail.purpose ?? ''] ?? '-'} />
            <Field label="결제수단" value={METHOD_KOR[detail.method ?? ''] ?? detail.method ?? '-'} />
            <Field label="요청 금액" value={`${detail.requestedAmount.toLocaleString()} 원`} />
            {detail.pointsToUse != null && detail.pointsToUse > 0 && (
              <Field label="사용 포인트" value={`${detail.pointsToUse.toLocaleString()} P`} />
            )}
            {detail.approvedAmount != null && (
              <Field label="승인 금액" value={`${detail.approvedAmount.toLocaleString()} 원`} />
            )}
            {detail.balanceAmount != null && (detail.status === 'DONE' || detail.status === 'PARTIAL_CANCELED') && (
              <Field label="취소 가능액" value={`${detail.balanceAmount.toLocaleString()} 원`} />
            )}
            {detail.purpose === 'DB_PURCHASE' && (
              <Field
                label="상품 / 수량"
                value={`${SLUG_KOR[detail.productSlug ?? ''] ?? detail.productSlug ?? '-'}${detail.quantity ? ` / ${detail.quantity}건` : ''}`}
              />
            )}
            <Field label="주문일시" value={formatDt(detail.requestedAt)} />
            <Field label="승인일시" value={formatDt(detail.approvedAt)} />
            {detail.failureCode && (
              <Field
                label="실패 사유"
                value={`${detail.failureCode}${detail.failureMessage ? `: ${detail.failureMessage}` : ''}`}
              />
            )}
            {detail.virtualAccount && (
              <>
                <Field label="가상계좌 은행" value={bankLabel(detail.virtualAccount.bankCode)} />
                <Field label="가상계좌 번호" value={detail.virtualAccount.accountNumber ?? '-'} mono />
                <Field label="입금자명" value={detail.virtualAccount.depositorName ?? '-'} />
                <Field label="입금기한" value={formatDt(detail.virtualAccount.dueDate)} />
              </>
            )}
          </dl>

          {/* 액션 영역 */}
          {isPurchase && (
            <div className="fcpdm-notice">
              <span className="material-symbols-rounded">info</span>
              구매 상품(DB·교육)은 환불·취소가 불가합니다.
            </div>
          )}

          {cancellable && (
            <div className="fcpdm-cancel-zone">
              <h4 className="fcpdm-cancel-title">결제 취소</h4>
              {balanceShort ? (
                <p className="fcpdm-cancel-warn">
                  사용한 포인트가 있어 취소할 수 없습니다.
                  <br />
                  보유 <strong>{(balance ?? 0).toLocaleString()} P</strong> / 회수 필요{' '}
                  <strong>{refundCandidate.toLocaleString()} P</strong>
                </p>
              ) : (
                <>
                  {isVirtual && (
                    <div className="fcpdm-refund-form">
                      <label className="fcpdm-field">
                        <span>은행</span>
                        <input
                          value={refundBank}
                          onChange={(e) => setRefundBank(e.target.value)}
                          placeholder="예: 신한, 카카오뱅크"
                          disabled={cancelling}
                        />
                      </label>
                      <label className="fcpdm-field">
                        <span>계좌번호</span>
                        <input
                          value={refundAccount}
                          onChange={(e) => setRefundAccount(e.target.value)}
                          placeholder="환불받을 계좌"
                          inputMode="numeric"
                          disabled={cancelling}
                        />
                      </label>
                      <label className="fcpdm-field">
                        <span>예금주</span>
                        <input
                          value={refundHolder}
                          onChange={(e) => setRefundHolder(e.target.value)}
                          disabled={cancelling}
                        />
                      </label>
                    </div>
                  )}
                  {cancelError && <p className="fcpdm-cancel-warn">{cancelError}</p>}
                  <button
                    type="button"
                    className="fcpdm-cancel-btn"
                    disabled={cancelling}
                    onClick={handleCancel}
                  >
                    {cancelling ? '취소 처리 중...' : '결제 취소'}
                  </button>
                </>
              )}
            </div>
          )}
        </div>
      )}
    </FcModal>
  );
}

function Field({ label, value, mono }: { label: string; value: string; mono?: boolean }) {
  return (
    <div className="fcpdm-row">
      <dt>{label}</dt>
      <dd className={mono ? 'fcpdm-mono' : undefined}>{value}</dd>
    </div>
  );
}
