import { useNavigate } from 'react-router-dom';

/* ── Static Data ── */
const ORDER_INFO = [
  { label: '주문번호', value: '2026042450034121' },
  { label: '주문일', value: '2025-12-01' },
  { label: '이름', value: '김사라' },
  { label: '휴대폰번호', value: '010-1234-5678' },
  { label: '이메일', value: 'sarakim@megalife.co.kr' },
];

const PAYMENT_INFO = {
  method: '카드 간편결제',
  card: '신한 1234 **** **** ****',
  installment: '일시불',
  approvedAt: '2025-12-01 15:34',
};

const PURCHASED_ITEMS = [
  { id: 1, name: '메가케어 DB', option: '지역 무관 (전국)', qty: 10, price: 120000, iconBg: 'var(--product-megacare)', iconLabel: '메가' },
  { id: 2, name: '차금차금 DB', option: '수도권 (서울/경기)', qty: 420, price: 6300000, iconBg: 'var(--product-charge)', iconLabel: '차금' },
  { id: 3, name: '다큐상조 DB', option: '지역 무관 (전국)', qty: 35, price: 350000, iconBg: 'var(--product-daiku)', iconLabel: '다큐' },
];

const PRICE_SUMMARY = [
  { label: '총 상품 금액', value: '63,120,000원' },
  { label: '할인금액', value: '-30,000원', isDiscount: true },
  { label: '포인트', value: '0P' },
  { label: '쿠폰할인', value: '0원' },
];

function CheckCircleIcon() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none">
      <circle cx="32" cy="32" r="30" fill="var(--product-edu)" />
      <path d="M20 32l8 8 16-16" stroke="var(--text-on-accent)" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export default function PlannerPaymentComplete() {
  const navigate = useNavigate();

  return (
    <div className="fcpay-page">
      <h1 className="fcpay-page-title">결제 완료</h1>

      <div className="fcpay-layout">
        {/* ── Left: Completion Card ── */}
        <div className="fcpay-left">
          <div className="fcpay-complete-card">
            <div className="fcpay-check-icon">
              <CheckCircleIcon />
            </div>
            <h2 className="fcpay-complete-msg">결제가 정상적으로 완료되었습니다.</h2>

            <div className="fcpay-divider" />

            {/* Order info grid */}
            <div className="fcpay-info-grid">
              {ORDER_INFO.map((item) => (
                <div key={item.label} className="fcpay-info-item">
                  <span className="fcpay-info-label">{item.label}</span>
                  <span className="fcpay-info-value">{item.value}</span>
                </div>
              ))}
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">결제 정보</span>
                <div className="fcpay-info-value">
                  <span>{PAYMENT_INFO.method}</span><br />
                  <span>{PAYMENT_INFO.card}</span><br />
                  <span>{PAYMENT_INFO.installment}</span><br />
                  <span style={{ fontSize: 13, color: 'var(--text-muted)' }}>승인일시: {PAYMENT_INFO.approvedAt}</span>
                </div>
              </div>
            </div>

            <div className="fcpay-divider" />

            {/* Action buttons */}
            <div className="fcpay-action-btns">
              <button className="fcpay-btn fcpay-btn--ghost" onClick={() => navigate('/planner/payment-history')}>
                구매내역 보기
              </button>
              <button className="fcpay-btn fcpay-btn--primary" onClick={() => navigate('/planner/db-store')}>
                DB 스토어 가기
              </button>
            </div>
          </div>
        </div>

        {/* ── Right: Payment Info ── */}
        <div className="fcpay-right">
          <div className="fcpay-summary-card">
            <h3 className="fcpay-summary-title">결제 정보</h3>

            {PURCHASED_ITEMS.map((item) => (
              <div key={item.id} className="fcpay-item">
                <div className="fcpay-item-thumb" style={{ background: item.iconBg }}>
                  <span className="fcpay-item-thumb-label">{item.iconLabel}</span>
                </div>
                <div className="fcpay-item-info">
                  <h4 className="fcpay-item-name">{item.name}</h4>
                  <p className="fcpay-item-detail">ㄴ 옵션: {item.option}</p>
                  <p className="fcpay-item-detail">ㄴ 수량 : {item.qty}</p>
                  <span className="fcpay-item-price">{item.price.toLocaleString()} 원</span>
                </div>
              </div>
            ))}

            <div className="fcpay-price-divider" />

            {PRICE_SUMMARY.map((row) => (
              <div key={row.label} className="fcpay-price-row">
                <span className="fcpay-price-label">{row.label}</span>
                <span className={`fcpay-price-value${row.isDiscount ? ' fcpay-price-value--discount' : ''}`}>{row.value}</span>
              </div>
            ))}

            <div className="fcpay-total-row">
              <span className="fcpay-total-label">결제 금액</span>
              <span className="fcpay-total-value">63,120,000 원</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
