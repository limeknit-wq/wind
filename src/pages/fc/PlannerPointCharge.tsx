import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';
import { PlannerTopBar } from '../../components/fc';

/* ── Types ── */
type ChargeOption = 10000 | 30000 | 50000 | 100000 | 500000 | 'custom';

const CHARGE_OPTIONS: { key: ChargeOption; label: string; amount: number }[] = [
  { key: 10000, label: '10,000P 충전', amount: 10000 },
  { key: 30000, label: '30,000P 충전', amount: 30000 },
  { key: 50000, label: '50,000P 충전', amount: 50000 },
  { key: 100000, label: '100,000P 충전', amount: 100000 },
  { key: 500000, label: '500,000P 충전', amount: 500000 },
];

export default function PlannerPointCharge() {
  const navigate = useNavigate();
  const { user } = useAuth();

  const [selected, setSelected] = useState<ChargeOption>(100000);
  const [customAmount, setCustomAmount] = useState('');
  const [currentBalance, setCurrentBalance] = useState<number>(0);
  const [widgetReady, setWidgetReady] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);

  const chargeAmount = selected === 'custom'
    ? (Number(customAmount) || 0)
    : (CHARGE_OPTIONS.find((o) => o.key === selected)?.amount ?? 0);

  const customerKey = user?.noEmp ?? ANONYMOUS;

  // 잔액 조회
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => setCurrentBalance(res.data.balance ?? 0))
      .catch(() => setCurrentBalance(0));
  }, []);

  // 위젯 마운트 (user 로딩 완료 후 1회)
  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    (async () => {
      try {
        const widgets = await mountPaymentWidgets({
          customerKey,
          amount: chargeAmount > 0 ? chargeAmount : 10000,
          paymentMethodSelector: '#payment-method-widget',
          agreementSelector: '#agreement-widget',
        });
        if (cancelled) return;
        widgetsRef.current = widgets;
        setWidgetReady(true);
      } catch (e) {
        const message = e instanceof Error ? e.message : '결제 모듈 로드 실패';
        if (!cancelled) setError(message);
      }
    })();
    return () => { cancelled = true; };
    // user 로딩 후 customerKey 고정 → 1회만 마운트
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user?.noEmp]);

  // 금액 변경 시 위젯 갱신
  useEffect(() => {
    if (!widgetReady || !widgetsRef.current) return;
    if (chargeAmount < 100) return; // 토스 최소 금액 100원 — 0 또는 미만이면 무시
    widgetsRef.current.setAmount({ currency: 'KRW', value: chargeAmount }).catch(() => {});
  }, [chargeAmount, widgetReady]);

  const handleSubmit = async () => {
    if (!widgetsRef.current) {
      setError('결제 위젯이 아직 준비되지 않았습니다.');
      return;
    }
    if (chargeAmount < 10000) {
      setError('충전 금액은 10,000원 이상이어야 합니다.');
      return;
    }
    setError(null);
    setSubmitting(true);
    try {
      const orderName = `포인트 ${chargeAmount.toLocaleString()}원 충전`;
      const prep = await plannerApi.payment.prepare({
        purpose: 'POINT_CHARGE',
        amount: chargeAmount,
        orderName,
      });
      await requestPayment(widgetsRef.current, {
        orderId: prep.data.orderId,
        orderName: prep.data.orderName,
        successUrl: `${window.location.origin}/planner/payment-success`,
        failUrl: `${window.location.origin}/planner/payment-fail`,
        customerName: user?.name,
      });
    } catch (e) {
      const message = e instanceof Error ? e.message : '결제 요청 실패';
      setError(message);
      setSubmitting(false);
    }
  };

  return (
    <div className="fcpc-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '환경 설정', onClick: () => navigate('/planner/settings') },
          { label: '포인트 충전' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcpc-content">
      <h1 className="fcpc-page-title">포인트 충전</h1>

      <div className="fcpc-layout">
        {/* ── Left: 충전 금액 옵션 ── */}
        <div className="fcpc-left">
          <div className="fcpc-options-card">
            {CHARGE_OPTIONS.map((opt) => (
              <label key={opt.key} className={`fcpc-option${selected === opt.key ? ' fcpc-option--active' : ''}`}>
                <input type="radio" name="charge" checked={selected === opt.key} onChange={() => { setSelected(opt.key); setCustomAmount(''); }} />
                <span className="fcpc-option-radio" />
                <span className="fcpc-option-label">{opt.label}</span>
                <span className="fcpc-option-price">{opt.amount.toLocaleString()} 원</span>
              </label>
            ))}
            <label className={`fcpc-option${selected === 'custom' ? ' fcpc-option--active' : ''}`}>
              <input type="radio" name="charge" checked={selected === 'custom'} onChange={() => setSelected('custom')} />
              <span className="fcpc-option-radio" />
              <span className="fcpc-option-label">직접 입력</span>
              <div className="fcpc-custom-input-wrap">
                <input
                  type="text"
                  className="fcpc-custom-input"
                  placeholder="10,000원 이상 입력"
                  value={customAmount ? Number(customAmount).toLocaleString() : ''}
                  onChange={(e) => { setCustomAmount(e.target.value.replace(/[^0-9]/g, '')); setSelected('custom'); }}
                  onFocus={() => setSelected('custom')}
                  onBlur={() => {
                    if (selected === 'custom' && (Number(customAmount) || 0) < 10000) {
                      setCustomAmount('10000');
                    }
                  }}
                />
                <span className="fcpc-custom-unit">원</span>
              </div>
            </label>
          </div>
        </div>

        {/* ── Right: 결제 요약 + 토스 위젯 ── */}
        <div className="fcpc-right">
          <div className="fcpc-summary-card">
            <div className="fcpc-summary-row">
              <span>충전 전</span>
              <span>{currentBalance.toLocaleString()} P</span>
            </div>
            <div className="fcpc-summary-row">
              <span>충전 예정</span>
              <span className="fcpc-summary-charge">+ {chargeAmount.toLocaleString()} P</span>
            </div>
            <div className="fcpc-summary-total">
              <span>결제 금액</span>
              <span className="fcpc-summary-total-price">{chargeAmount.toLocaleString()} 원</span>
            </div>
          </div>

          {/* 토스 결제위젯 — 결제수단 + 약관 */}
          <div className="fcpc-payment-card">
            <h3 className="fcpc-payment-title">결제 방법</h3>
            <div id="payment-method-widget" />
            <div id="agreement-widget" />
          </div>

          {error && (
            <p style={{ color: 'var(--text-danger, #e57373)', fontSize: 13, marginTop: 8 }}>
              {error}
            </p>
          )}

          <button
            className="fccart-pay-btn fcpc-test-btn"
            onClick={() => navigate(`/planner/payment-complete?test=1&amount=${chargeAmount}`)}
            disabled={chargeAmount < 10000}
            style={{ marginTop: 16 }}
          >
            테스트 결제하기
          </button>

          <button
            className="fccart-pay-btn"
            onClick={handleSubmit}
            disabled={!widgetReady || submitting || chargeAmount < 10000}
          >
            {submitting ? '결제 진행 중...' : '결제하기'}
          </button>

          <button
            type="button"
            onClick={() => navigate('/planner/settings', { state: { tab: '결제 및 자산 관리' } })}
            style={{
              marginTop: 12,
              padding: '8px 0',
              width: '100%',
              background: 'transparent',
              border: 'none',
              color: 'var(--text-muted)',
              fontSize: 13,
              cursor: 'pointer',
            }}
          >
            결제 내역 보기 →
          </button>
        </div>
      </div>
      </div>
    </div>
  );
}
