import { useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';
import { PlannerTopBar } from '../../components/fc';
import { AlertCircleIcon } from '../../components/shared/icons';

/**
 * 토스 결제 실패 콜백 페이지 (failUrl).
 * 쿼리: ?code=...&message=...&orderId=...
 *
 * 백엔드에 fail 기록 + 사용자에게 코드/메시지 + 재시도/이력 버튼.
 */
export default function PlannerPaymentFail() {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const code = params.get('code') || 'UNKNOWN';
  const message = params.get('message') || '결제가 정상적으로 진행되지 않았습니다.';
  const orderId = params.get('orderId');

  useEffect(() => {
    if (orderId) {
      plannerApi.payment.recordFail(orderId, code, message).catch(() => {});
    }
  }, [orderId, code, message]);

  return (
    <div className="fcpay-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '환경 설정', onClick: () => navigate('/planner/settings') },
          { label: '포인트 충전', onClick: () => navigate('/planner/point-charge') },
          { label: '결제 실패' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
        showSearch={false}
      />
      <div className="fcpay-content">
        <div className="fcpay-status-wrap">
          <div className="fcpay-status-card">
            <div className="fcpay-status-icon fcpay-status-icon--fail">
              <AlertCircleIcon size={40} />
            </div>
            <h1 className="fcpay-status-title">결제에 실패했어요</h1>
            <p className="fcpay-status-desc">
              아래 사유를 확인하고 다시 시도해 주세요.
            </p>
            <div className="fcpay-status-errorbox">
              <p className="fcpay-status-errorbox-msg">{message}</p>
              <p className="fcpay-status-errorbox-code">오류 코드: {code}</p>
            </div>
            <div className="fcpay-status-actions">
              <button
                type="button"
                className="fcpay-status-btn fcpay-status-btn--ghost"
                onClick={() => navigate('/planner/settings', { replace: true, state: { tab: '결제 및 자산 관리' } })}
              >
                결제 내역 보기
              </button>
              <button
                type="button"
                className="fcpay-status-btn fcpay-status-btn--primary"
                onClick={() => navigate('/planner/point-charge', { replace: true })}
              >
                다시 시도
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
