import { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';
import type { PlannerPaymentDetail } from '../../types';

/**
 * 결제 완료 화면. PlannerPaymentSuccess 에서 confirm 후 orderId 와 함께 navigate.
 *
 * 상태별 분기:
 * - DONE: "결제가 정상적으로 완료되었습니다" (즉시 결제 — 카드/간편/계좌이체)
 * - WAITING_FOR_DEPOSIT: 가상계좌 입금 안내 (계좌번호/은행/입금기한/입금자명)
 * - 그 외: 처리 중 안내
 */
function CheckCircleIcon() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none">
      <circle cx="32" cy="32" r="30" fill="var(--product-edu)" />
      <path d="M20 32l8 8 16-16" stroke="var(--text-on-accent)" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function ClockIcon() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none">
      <circle cx="32" cy="32" r="30" fill="var(--product-charge)" />
      <path d="M32 16v18l12 8" stroke="var(--text-on-accent)" strokeWidth="4" strokeLinecap="round" />
    </svg>
  );
}

const METHOD_LABELS: Record<string, string> = {
  CARD: '카드 결제',
  EASY_PAY: '간편결제',
  TRANSFER: '계좌이체',
  VIRTUAL_ACCOUNT: '가상계좌',
  MOBILE_PHONE: '휴대폰 결제',
  GIFT_CERTIFICATE: '상품권',
};

const BANK_LABELS: Record<string, string> = {
  '11': '농협', '20': '우리', '23': 'SC제일', '27': '한국씨티', '31': '대구', '32': '부산',
  '34': '광주', '35': '제주', '37': '전북', '39': '경남', '45': '새마을', '48': '신협',
  '50': '저축', '64': '산림', '71': '우체국', '81': '하나', '88': '신한',
  '90': '카카오뱅크', '92': '토스뱅크', '89': '케이뱅크', '04': 'KB국민', '03': '기업', '02': '산업',
};

function bankName(code: string | null | undefined): string {
  if (!code) return '';
  return BANK_LABELS[code] || `은행코드 ${code}`;
}

export default function PlannerPaymentComplete() {
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const orderId = params.get('orderId');
  const [payment, setPayment] = useState<PlannerPaymentDetail | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!orderId) { setError('주문번호가 없습니다.'); setLoading(false); return; }
    plannerApi.payment.getDetail(orderId)
      .then((d) => { setPayment(d); setLoading(false); })
      .catch((err) => { setError(err?.response?.data?.message || '결제 정보를 불러오지 못했습니다.'); setLoading(false); });
  }, [orderId]);

  if (loading) {
    return <div style={{ textAlign: 'center', padding: 80, color: 'var(--text-muted)' }}>결제 정보를 불러오는 중...</div>;
  }
  if (error || !payment) {
    return (
      <div style={{ textAlign: 'center', padding: 80 }}>
        <p style={{ marginBottom: 16, color: 'var(--text-default)' }}>{error || '결제 정보가 없습니다.'}</p>
        <button onClick={() => navigate('/planner/payment-history')}
          style={{ padding: '10px 20px', borderRadius: 8, background: 'var(--accent)', color: 'var(--text-on-accent)', border: 'none', fontWeight: 600, cursor: 'pointer' }}>
          결제 내역으로
        </button>
      </div>
    );
  }

  const isVirtual = payment.status === 'WAITING_FOR_DEPOSIT' && payment.virtualAccount;
  const methodLabel = METHOD_LABELS[payment.method ?? ''] || payment.method || '';

  return (
    <div className="fcpay-page">
      <h1 className="fcpay-page-title">{isVirtual ? '입금 안내' : '결제 완료'}</h1>

      <div className="fcpay-layout">
        <div className="fcpay-left">
          <div className="fcpay-complete-card">
            <div className="fcpay-check-icon">
              {isVirtual ? <ClockIcon /> : <CheckCircleIcon />}
            </div>
            <h2 className="fcpay-complete-msg">
              {isVirtual ? '입금 대기 중입니다.' : '결제가 정상적으로 완료되었습니다.'}
            </h2>

            <div className="fcpay-divider" />

            <div className="fcpay-info-grid">
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">주문번호</span>
                <span className="fcpay-info-value" style={{ fontFamily: 'ui-monospace, monospace', fontSize: 13 }}>{payment.orderId}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">주문명</span>
                <span className="fcpay-info-value">{payment.orderName}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">결제 수단</span>
                <span className="fcpay-info-value">{methodLabel}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">결제 금액</span>
                <span className="fcpay-info-value">{(payment.approvedAmount ?? payment.requestedAmount).toLocaleString()} 원</span>
              </div>
              {isVirtual && payment.virtualAccount && (
                <>
                  <div className="fcpay-info-item">
                    <span className="fcpay-info-label">입금 계좌</span>
                    <div className="fcpay-info-value">
                      <div>{bankName(payment.virtualAccount.bankCode)}</div>
                      <div style={{ fontFamily: 'ui-monospace, monospace', fontSize: 15, fontWeight: 700, marginTop: 4 }}>
                        {payment.virtualAccount.accountNumber}
                      </div>
                      <button
                        onClick={() => navigator.clipboard.writeText(payment.virtualAccount?.accountNumber ?? '')}
                        style={{ marginTop: 6, padding: '4px 10px', borderRadius: 6, background: 'transparent', color: 'var(--accent)', border: '1px solid var(--accent)', fontSize: 12, cursor: 'pointer' }}
                      >
                        계좌번호 복사
                      </button>
                    </div>
                  </div>
                  <div className="fcpay-info-item">
                    <span className="fcpay-info-label">입금자명</span>
                    <span className="fcpay-info-value">{payment.virtualAccount.depositorName}</span>
                  </div>
                  <div className="fcpay-info-item">
                    <span className="fcpay-info-label">입금 기한</span>
                    <span className="fcpay-info-value">{payment.virtualAccount.dueDate}</span>
                  </div>
                </>
              )}
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">{isVirtual ? '요청일시' : '승인일시'}</span>
                <span className="fcpay-info-value">{isVirtual ? payment.requestedAt : (payment.approvedAt || payment.requestedAt)}</span>
              </div>
            </div>

            <div className="fcpay-divider" />

            <div className="fcpay-action-btns">
              <button className="fcpay-btn fcpay-btn--ghost" onClick={() => navigate('/planner/payment-history')}>
                결제 내역 보기
              </button>
              <button className="fcpay-btn fcpay-btn--primary" onClick={() => navigate('/planner/db-store')}>
                DB 스토어 가기
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
