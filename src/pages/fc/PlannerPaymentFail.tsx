import { useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';

/**
 * 토스 결제 실패 콜백 페이지 (failUrl).
 * 쿼리: ?code=...&message=...&orderId=...
 *
 * 백엔드에 fail 기록 후 사용자에게 메시지 노출 + 재시도/이전 페이지 버튼.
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
    <div style={{ maxWidth: 480, margin: '80px auto', padding: 24, textAlign: 'center' }}>
      <div style={{ fontSize: 56, marginBottom: 16 }}>⚠️</div>
      <h1 style={{ fontSize: 20, fontWeight: 700, marginBottom: 8 }}>결제 실패</h1>
      <p style={{ color: 'var(--text-muted)', fontSize: 14, marginBottom: 8 }}>{message}</p>
      <p style={{ color: 'var(--text-muted)', fontSize: 12, marginBottom: 24 }}>오류 코드: {code}</p>
      <div style={{ display: 'flex', gap: 8, justifyContent: 'center' }}>
        <button
          onClick={() => navigate('/planner/point-charge', { replace: true })}
          style={{ padding: '10px 20px', borderRadius: 8, background: 'var(--accent)', color: 'var(--text-on-accent)', border: 'none', fontWeight: 600, cursor: 'pointer' }}
        >
          다시 시도
        </button>
        <button
          onClick={() => navigate('/planner/payment-history', { replace: true })}
          style={{ padding: '10px 20px', borderRadius: 8, background: 'transparent', color: 'var(--text-default)', border: '1px solid var(--border-default)', fontWeight: 600, cursor: 'pointer' }}
        >
          결제 내역 보기
        </button>
      </div>
    </div>
  );
}
