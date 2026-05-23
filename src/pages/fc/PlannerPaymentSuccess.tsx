import { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';
import { PlannerTopBar } from '../../components/fc';
import { LoaderIcon, AlertCircleIcon } from '../../components/shared/icons';

/**
 * 토스 결제 성공 콜백 페이지 (successUrl).
 * 쿼리: ?paymentKey=...&orderId=...&amount=...
 *
 * 흐름: 콜백 검증 → POST /v1/fc/payments/confirm → success면 complete, fail이면 fail 페이지.
 * 가상계좌는 confirm 응답 status=WAITING_FOR_DEPOSIT 이라 Complete에서 입금 안내 노출.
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
        setTimeout(() => {
          navigate(`/planner/payment-fail?code=CONFIRM_FAILED&message=${encodeURIComponent(message)}&orderId=${encodeURIComponent(orderId)}`,
            { replace: true });
        }, 1500);
      });
  }, [params, navigate]);

  return (
    <div className="fcpay-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '환경 설정', onClick: () => navigate('/planner/settings') },
          { label: '포인트 충전', onClick: () => navigate('/planner/point-charge') },
          { label: error ? '결제 처리 실패' : '결제 진행 중' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
        showSearch={false}
      />
      <div className="fcpay-content">
        <div className="fcpay-status-wrap">
          <div className="fcpay-status-card">
            {error ? (
              <>
                <div className="fcpay-status-icon fcpay-status-icon--fail">
                  <AlertCircleIcon size={40} />
                </div>
                <h1 className="fcpay-status-title">결제 처리 중 문제가 발생했어요</h1>
                <p className="fcpay-status-desc">잠시 후 실패 안내 화면으로 이동합니다.</p>
                <div className="fcpay-status-errorbox">
                  <p className="fcpay-status-errorbox-msg">{error}</p>
                </div>
              </>
            ) : (
              <>
                <div className="fcpay-status-icon fcpay-status-icon--loading">
                  <LoaderIcon size={40} />
                </div>
                <h1 className="fcpay-status-title">
                  결제를 처리하고 있어요<span className="fcpay-status-dots" />
                </h1>
                <p className="fcpay-status-desc">
                  결제 승인이 완료될 때까지 잠시만 기다려 주세요.<br />
                  창을 닫거나 새로고침하지 마세요.
                </p>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
