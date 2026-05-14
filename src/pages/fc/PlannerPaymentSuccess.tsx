import { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';

/**
 * 토스 결제 성공 콜백 페이지 (successUrl).
 *
 * 쿼리: ?paymentKey=...&orderId=...&amount=...
 *
 * 흐름:
 * 1) 쿼리 파라미터 검증
 * 2) POST /api/v1/fc/payments/confirm — 백엔드가 토스 confirm 호출 + 포인트 적립
 * 3) 성공 → /planner/payment-complete?orderId=... 로 redirect
 *    실패 → /planner/payment-fail?code=...&message=... 로 redirect
 *
 * 가상계좌의 경우 confirm 응답 status=WAITING_FOR_DEPOSIT 이라
 * Complete 화면에서 가상계좌 안내가 노출됨.
 */
export default function PlannerPaymentSuccess() {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const paymentKey = params.get('paymentKey');
    const orderId = params.get('orderId');
    const amountStr = params.get('amount');
    if (!paymentKey || !orderId || !amountStr) {
      navigate(`/planner/payment-fail?code=INVALID_CALLBACK&message=${encodeURIComponent('결제 콜백 파라미터가 누락되었습니다.')}`,
        { replace: true });
      return;
    }
    const amount = Number(amountStr);
    if (!Number.isFinite(amount) || amount <= 0) {
      navigate(`/planner/payment-fail?code=INVALID_AMOUNT&message=${encodeURIComponent('결제 금액이 올바르지 않습니다.')}`,
        { replace: true });
      return;
    }

    plannerApi.payment.confirm({ paymentKey, orderId, amount })
      .then(() => {
        navigate(`/planner/payment-complete?orderId=${encodeURIComponent(orderId)}`, { replace: true });
      })
      .catch((err) => {
        const message = err?.response?.data?.message || err?.message || '결제 승인에 실패했습니다.';
        setError(message);
        // 잠시 후 fail 페이지로
        setTimeout(() => {
          navigate(`/planner/payment-fail?code=CONFIRM_FAILED&message=${encodeURIComponent(message)}&orderId=${encodeURIComponent(orderId)}`,
            { replace: true });
        }, 1500);
      });
  }, [params, navigate]);

  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '60vh', flexDirection: 'column', gap: 16 }}>
      <div style={{ fontSize: 18, color: 'var(--text-default)' }}>
        {error ? '결제 처리 실패' : '결제를 처리 중입니다...'}
      </div>
      {error && (
        <div style={{ fontSize: 14, color: 'var(--text-muted)' }}>{error}</div>
      )}
    </div>
  );
}
