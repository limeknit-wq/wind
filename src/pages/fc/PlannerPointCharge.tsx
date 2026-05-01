import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
type ChargeOption = 10000 | 30000 | 50000 | 100000 | 500000 | 'custom';
type PaymentMethod = 'naver' | 'toss' | 'kakao' | 'card' | 'etc';

const CHARGE_OPTIONS: { key: ChargeOption; label: string; amount: number }[] = [
  { key: 10000, label: '10,000P 충전', amount: 10000 },
  { key: 30000, label: '30,000P 충전', amount: 30000 },
  { key: 50000, label: '50,000P 충전', amount: 50000 },
  { key: 100000, label: '100,000P 충전', amount: 100000 },
  { key: 500000, label: '500,000P 충전', amount: 500000 },
];

export default function PlannerPointCharge() {
  const navigate = useNavigate();
  const [selected, setSelected] = useState<ChargeOption>(100000);
  const [customAmount, setCustomAmount] = useState('');
  const [paymentMethod, setPaymentMethod] = useState<PaymentMethod>('kakao');

  const currentBalance = 50000;
  const chargeAmount = selected === 'custom' ? (Number(customAmount) || 0) : (CHARGE_OPTIONS.find((o) => o.key === selected)?.amount ?? 0);

  return (
    <div className="fcpc-page">
      <h1 className="fcpc-page-title">포인트 충전</h1>

      <div className="fcpc-layout">
        {/* ── Left: Options ── */}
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
                  value={customAmount}
                  onChange={(e) => { setCustomAmount(e.target.value.replace(/[^0-9]/g, '')); setSelected('custom'); }}
                  onFocus={() => setSelected('custom')}
                />
                <span className="fcpc-custom-unit">원</span>
              </div>
            </label>
          </div>
        </div>

        {/* ── Right: Summary + Payment ── */}
        <div className="fcpc-right">
          {/* Point summary */}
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

          {/* 결제 수단 */}
          <div className="fcpc-payment-card">
            <h3 className="fcpc-payment-title">결제 수단</h3>
            <div className="fcpc-payment-methods">
              <label className={`fccart-method${paymentMethod === 'naver' ? ' fccart-method--active' : ''}`}>
                <input type="radio" name="pay" checked={paymentMethod === 'naver'} onChange={() => setPaymentMethod('naver')} />
                <span className="fccart-method-radio" />
                <span className="fccart-method-icon fccart-method-icon--naver">pay</span>
                <span className="fccart-method-label">네이버페이</span>
              </label>
              <label className={`fccart-method${paymentMethod === 'toss' ? ' fccart-method--active' : ''}`}>
                <input type="radio" name="pay" checked={paymentMethod === 'toss'} onChange={() => setPaymentMethod('toss')} />
                <span className="fccart-method-radio" />
                <span className="fccart-method-icon fccart-method-icon--toss">T</span>
                <span className="fccart-method-label">토스페이</span>
              </label>
              <label className={`fccart-method${paymentMethod === 'kakao' ? ' fccart-method--active' : ''}`}>
                <input type="radio" name="pay" checked={paymentMethod === 'kakao'} onChange={() => setPaymentMethod('kakao')} />
                <span className="fccart-method-radio" />
                <span className="fccart-method-icon fccart-method-icon--kakao">pay</span>
                <span className="fccart-method-label">카카오페이</span>
              </label>
              <label className={`fccart-method${paymentMethod === 'card' ? ' fccart-method--active' : ''}`}>
                <input type="radio" name="pay" checked={paymentMethod === 'card'} onChange={() => setPaymentMethod('card')} />
                <span className="fccart-method-radio" />
                <div className="fccart-method-text-group">
                  <span className="fccart-method-label">카드 간편 결제</span>
                  <span className="fccart-method-desc">카드 정보를 등록하고 빠르게 결제하기</span>
                </div>
              </label>
              <label className={`fccart-method${paymentMethod === 'etc' ? ' fccart-method--active' : ''}`}>
                <input type="radio" name="pay" checked={paymentMethod === 'etc'} onChange={() => setPaymentMethod('etc')} />
                <span className="fccart-method-radio" />
                <div className="fccart-method-text-group">
                  <span className="fccart-method-label">기타 결제 수단</span>
                  <span className="fccart-method-desc">신용카드 / 법인카드 / 퀵계좌이체 / 가상계좌</span>
                </div>
              </label>
            </div>
          </div>

          <button className="fccart-pay-btn" onClick={() => navigate('/planner/payment-complete')}>
            결제하기
          </button>
          <p className="fccart-agree-text">
            주문 내용과 <span className="fccart-agree-link">결제 유의 사항</span>을 확인하였으며 결제 진행에 동의합니다.
          </p>
        </div>
      </div>
    </div>
  );
}
