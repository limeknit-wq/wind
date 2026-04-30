import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
interface DbItem {
  id: number;
  name: string;
  option: string;
  iconBg: string;
  iconLabel: string;
  qty: number;
  unitPrice: number;
  discount?: number;
  originalPrice?: number;
}

interface EduItem {
  id: number;
  name: string;
  instructor: string;
  level: string;
  iconBg: string;
  iconLabel: string;
  price: number;
  discount?: number;
  originalPrice?: number;
}

type PaymentMethod = 'point' | 'naver' | 'toss' | 'kakao' | 'card' | 'etc';

/* ── Static Data ── */
const DB_ITEMS: DbItem[] = [
  { id: 1, name: '메가케어 DB', option: '지역 무관 (전국)', iconBg: '#4A90D9', iconLabel: '메가', qty: 10, unitPrice: 15000, discount: 20, originalPrice: 150000 },
  { id: 2, name: '차금차금 DB', option: '수도권 (서울/경기)', iconBg: '#34A853', iconLabel: '차금', qty: 420, unitPrice: 15000 },
  { id: 3, name: '다큐상조 DB', option: '지역 무관 (전국)', iconBg: '#E8913A', iconLabel: '다큐', qty: 35, unitPrice: 10000 },
];

const EDU_ITEMS: EduItem[] = [
  { id: 101, name: '2024년 실손보험 개정 약관 완벽 분석', instructor: '이영업 강사', level: '중급', iconBg: '#6260f6', iconLabel: '실손', price: 77000, discount: 22, originalPrice: 99000 },
  { id: 102, name: '알기 쉬운 자동차 보험 보상 실무', instructor: '최보상 손해사정사', level: '입문', iconBg: '#D94A7A', iconLabel: '자보', price: 145000 },
];

/* ── Icons ── */
function MinusIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="5" y1="12" x2="19" y2="12" /></svg>
  );
}
function PlusIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" /></svg>
  );
}
function CloseIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" /></svg>
  );
}

/* ── Main ── */
export default function PlannerCart() {
  const navigate = useNavigate();
  const [dbItems, setDbItems] = useState(DB_ITEMS);
  const [eduItems, setEduItems] = useState(EDU_ITEMS);
  const [selectedDb, setSelectedDb] = useState<Set<number>>(new Set([1, 2]));
  const [selectedEdu, setSelectedEdu] = useState<Set<number>>(new Set());
  const [paymentMethod, setPaymentMethod] = useState<PaymentMethod>('point');

  /* DB helpers */
  const toggleDb = (id: number) => {
    setSelectedDb((prev) => { const n = new Set(prev); n.has(id) ? n.delete(id) : n.add(id); return n; });
  };
  const toggleAllDb = () => {
    setSelectedDb(selectedDb.size === dbItems.length ? new Set() : new Set(dbItems.map((i) => i.id)));
  };
  const updateDbQty = (id: number, delta: number) => {
    setDbItems((prev) => prev.map((i) => i.id === id ? { ...i, qty: Math.max(1, i.qty + delta) } : i));
  };
  const removeDb = (id: number) => {
    setDbItems((prev) => prev.filter((i) => i.id !== id));
    setSelectedDb((prev) => { const n = new Set(prev); n.delete(id); return n; });
  };
  const deleteSelectedDb = () => {
    setDbItems((prev) => prev.filter((i) => !selectedDb.has(i.id)));
    setSelectedDb(new Set());
  };

  /* Edu helpers */
  const toggleEdu = (id: number) => {
    setSelectedEdu((prev) => { const n = new Set(prev); n.has(id) ? n.delete(id) : n.add(id); return n; });
  };
  const toggleAllEdu = () => {
    setSelectedEdu(selectedEdu.size === eduItems.length ? new Set() : new Set(eduItems.map((i) => i.id)));
  };
  const removeEdu = (id: number) => {
    setEduItems((prev) => prev.filter((i) => i.id !== id));
    setSelectedEdu((prev) => { const n = new Set(prev); n.delete(id); return n; });
  };
  const deleteSelectedEdu = () => {
    setEduItems((prev) => prev.filter((i) => !selectedEdu.has(i.id)));
    setSelectedEdu(new Set());
  };

  /* Price calc */
  const selectedDbItems = dbItems.filter((i) => selectedDb.has(i.id));
  const selectedEduItems = eduItems.filter((i) => selectedEdu.has(i.id));
  const totalCount = selectedDbItems.length + selectedEduItems.length;
  const totalDbPrice = selectedDbItems.reduce((s, i) => s + i.qty * i.unitPrice, 0);
  const totalEduPrice = selectedEduItems.reduce((s, i) => s + i.price, 0);
  const totalOriginal = selectedDbItems.reduce((s, i) => s + (i.originalPrice ?? i.qty * i.unitPrice), 0)
    + selectedEduItems.reduce((s, i) => s + (i.originalPrice ?? i.price), 0);
  const totalPrice = totalDbPrice + totalEduPrice;
  const discountAmount = totalOriginal - totalPrice;

  const dbPrice = (item: DbItem) => item.qty * item.unitPrice;

  return (
    <div className="fccart-page">
      <h1 className="fccart-page-title">장바구니</h1>

      <div className="fccart-layout">
        {/* ── Left: Items ── */}
        <div className="fccart-left">
          {/* DB 스토어 */}
          <div className="fccart-section">
            <div className="fccart-section-header">
              <label className="fccart-check-label">
                <input type="checkbox" className="fccart-checkbox" checked={selectedDb.size === dbItems.length && dbItems.length > 0} onChange={toggleAllDb} />
                <span className="fccart-section-name">DB 스토어</span>
                <span className="fccart-section-count">{selectedDb.size} / {dbItems.length}</span>
              </label>
              <button className="fccart-select-delete" onClick={deleteSelectedDb}>선택삭제</button>
            </div>

            {dbItems.map((item) => (
              <div key={item.id} className="fccart-item">
                <input type="checkbox" className="fccart-checkbox" checked={selectedDb.has(item.id)} onChange={() => toggleDb(item.id)} />
                <div className="fccart-item-thumb" style={{ background: item.iconBg }}>
                  <span className="fccart-item-thumb-label">{item.iconLabel}</span>
                </div>
                <div className="fccart-item-info">
                  <h3 className="fccart-item-name">{item.name}</h3>
                  <p className="fccart-item-option">옵션: {item.option}</p>
                </div>
                <div className="fccart-item-qty">
                  <button className="fccart-qty-btn" onClick={() => updateDbQty(item.id, -1)}><MinusIcon /></button>
                  <span className="fccart-qty-val">{item.qty}</span>
                  <button className="fccart-qty-btn" onClick={() => updateDbQty(item.id, 1)}><PlusIcon /></button>
                </div>
                <div className="fccart-item-price-area">
                  {item.discount && item.originalPrice && (
                    <div className="fccart-price-discount-row">
                      <span className="fccart-discount-pct">{item.discount}%</span>
                      <span className="fccart-original-price">{item.originalPrice.toLocaleString()} 원</span>
                    </div>
                  )}
                  <span className="fccart-final-price">{dbPrice(item).toLocaleString()} 원</span>
                </div>
                <button className="fccart-remove-btn" onClick={() => removeDb(item.id)}><CloseIcon /></button>
              </div>
            ))}
          </div>

          {/* 교육 / 특강 */}
          <div className="fccart-section">
            <div className="fccart-section-header">
              <label className="fccart-check-label">
                <input type="checkbox" className="fccart-checkbox" checked={selectedEdu.size === eduItems.length && eduItems.length > 0} onChange={toggleAllEdu} />
                <span className="fccart-section-name">교육 / 특강</span>
                <span className="fccart-section-count">{selectedEdu.size} / {eduItems.length}</span>
              </label>
              <button className="fccart-select-delete" onClick={deleteSelectedEdu}>선택삭제</button>
            </div>

            {eduItems.map((item) => (
              <div key={item.id} className="fccart-item">
                <input type="checkbox" className="fccart-checkbox" checked={selectedEdu.has(item.id)} onChange={() => toggleEdu(item.id)} />
                <div className="fccart-item-thumb fccart-item-thumb--edu" style={{ background: item.iconBg }}>
                  <span className="fccart-item-thumb-label">{item.iconLabel}</span>
                </div>
                <div className="fccart-item-info">
                  <h3 className="fccart-item-name">{item.name}</h3>
                  <p className="fccart-item-option">{item.instructor} | {item.level}</p>
                </div>
                <div className="fccart-item-price-area">
                  {item.discount && item.originalPrice && (
                    <div className="fccart-price-discount-row">
                      <span className="fccart-discount-pct">{item.discount}%</span>
                      <span className="fccart-original-price">{item.originalPrice.toLocaleString()} 원</span>
                    </div>
                  )}
                  <span className="fccart-final-price">{item.price.toLocaleString()} 원</span>
                </div>
                <button className="fccart-remove-btn" onClick={() => removeEdu(item.id)}><CloseIcon /></button>
              </div>
            ))}
          </div>
        </div>

        {/* ── Right: Summary + Payment ── */}
        <div className="fccart-right">
          {/* 결제 예상 금액 */}
          <div className="fccart-summary-card">
            <h3 className="fccart-summary-title">결제 예상 금액</h3>
            <div className="fccart-summary-rows">
              <div className="fccart-summary-row">
                <span>상품 수량</span><span>{totalCount}개</span>
              </div>
              <div className="fccart-summary-row">
                <span>전체 상품 금액</span><span>{totalOriginal.toLocaleString()}원</span>
              </div>
              {discountAmount > 0 && (
                <div className="fccart-summary-row">
                  <span>할인 금액</span><span className="fccart-discount-amount">-{discountAmount.toLocaleString()}원</span>
                </div>
              )}
            </div>
            <div className="fccart-summary-total-row">
              <span>총 결제 금액</span>
              <span className="fccart-summary-total-price">{totalPrice.toLocaleString()} 원</span>
            </div>
          </div>

          {/* 결제 수단 */}
          <div className="fccart-payment-card">
            <h3 className="fccart-payment-title">결제 수단</h3>
            <div className="fccart-payment-methods">
              <label className={`fccart-method${paymentMethod === 'point' ? ' fccart-method--active' : ''}`}>
                <input type="radio" name="pay" checked={paymentMethod === 'point'} onChange={() => setPaymentMethod('point')} />
                <span className="fccart-method-radio" />
                <span className="fccart-method-label">충전 포인트 사용</span>
              </label>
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
            회원 본인은 주문내용을 확인했으며, <span className="fccart-agree-link">구매조건</span> 및 <span className="fccart-agree-link">개인정보처리방침</span>과 결제에 동의합니다.
          </p>
        </div>
      </div>
    </div>
  );
}
