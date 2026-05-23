import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import { MinusIcon, PlusIcon, XIcon } from '../../components/shared/icons';
import { PlannerTopBar } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';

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

/* ── Static Data ── */
const DB_ITEMS: DbItem[] = [
  { id: 1, name: '메가케어 DB', option: '지역 무관 (전국)', iconBg: 'var(--product-megacare)', iconLabel: '메가', qty: 10, unitPrice: 15000, discount: 20, originalPrice: 150000 },
  { id: 2, name: '차금차금 DB', option: '수도권 (서울/경기)', iconBg: 'var(--product-charge)', iconLabel: '차금', qty: 420, unitPrice: 15000 },
  { id: 3, name: '다큐상조 DB', option: '지역 무관 (전국)', iconBg: 'var(--product-daiku)', iconLabel: '다큐', qty: 35, unitPrice: 10000 },
];

const EDU_ITEMS: EduItem[] = [
  { id: 101, name: '2024년 실손보험 개정 약관 완벽 분석', instructor: '이영업 강사', level: '중급', iconBg: 'var(--product-edu)', iconLabel: '실손', price: 77000, discount: 22, originalPrice: 99000 },
  { id: 102, name: '알기 쉬운 자동차 보험 보상 실무', instructor: '최보상 손해사정사', level: '입문', iconBg: 'var(--product-auto)', iconLabel: '자보', price: 145000 },
];

/* ── Main ── */
export default function PlannerCart() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const [dbItems, setDbItems] = useState(DB_ITEMS);
  const [eduItems, setEduItems] = useState(EDU_ITEMS);
  const [selectedDb, setSelectedDb] = useState<Set<number>>(new Set([1, 2]));
  const [selectedEdu, setSelectedEdu] = useState<Set<number>>(new Set());
  const [widgetReady, setWidgetReady] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);
  const customerKey = user?.noEmp ?? ANONYMOUS;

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

  /* Toss 결제위젯 마운트 */
  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    (async () => {
      try {
        const widgets = await mountPaymentWidgets({
          customerKey,
          amount: totalPrice > 0 ? totalPrice : 100,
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
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user?.noEmp]);

  useEffect(() => {
    if (!widgetReady || !widgetsRef.current) return;
    if (totalPrice < 100) return;
    widgetsRef.current.setAmount({ currency: 'KRW', value: totalPrice }).catch(() => {});
  }, [totalPrice, widgetReady]);

  const handleCheckout = async () => {
    if (!widgetsRef.current) {
      setError('결제 위젯이 아직 준비되지 않았습니다.');
      return;
    }
    if (totalPrice < 100) {
      setError('결제할 상품이 없습니다.');
      return;
    }
    setError(null);
    setSubmitting(true);
    try {
      const orderName = totalCount > 1
        ? `${selectedDbItems[0]?.name ?? selectedEduItems[0]?.name} 외 ${totalCount - 1}건`
        : (selectedDbItems[0]?.name ?? selectedEduItems[0]?.name ?? '장바구니 결제');
      const prep = await plannerApi.payment.prepare({
        purpose: 'POINT_CHARGE',
        amount: totalPrice,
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
    <div className="fccart-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '환경 설정', onClick: () => navigate('/planner/settings') },
          { label: '장바구니' },
        ]}
        cartCount={totalCount}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fccart-content">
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
                <span className="fccart-section-count">
                  <span className="fccart-section-count-sel">{selectedDb.size}</span>
                  {' / '}
                  <span className="fccart-section-count-total">{dbItems.length}</span>
                </span>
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
                <button className="fccart-remove-btn" onClick={() => removeDb(item.id)}><XIcon /></button>
              </div>
            ))}
          </div>

          {/* 교육 / 특강 */}
          <div className="fccart-section">
            <div className="fccart-section-header">
              <label className="fccart-check-label">
                <input type="checkbox" className="fccart-checkbox" checked={selectedEdu.size === eduItems.length && eduItems.length > 0} onChange={toggleAllEdu} />
                <span className="fccart-section-name">교육 / 특강</span>
                <span className="fccart-section-count">
                  <span className="fccart-section-count-sel">{selectedEdu.size}</span>
                  {' / '}
                  <span className="fccart-section-count-total">{eduItems.length}</span>
                </span>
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
                <button className="fccart-remove-btn" onClick={() => removeEdu(item.id)}><XIcon /></button>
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
            className="fccart-pay-btn"
            onClick={handleCheckout}
            disabled={!widgetReady || submitting || totalPrice < 100}
            style={{ marginTop: 16 }}
          >
            {submitting ? '결제 진행 중...' : '결제하기'}
          </button>
          <p className="fccart-agree-text">
            회원 본인은 주문내용을 확인했으며, <span className="fccart-agree-link">구매조건</span> 및 <span className="fccart-agree-link">개인정보처리방침</span>과 결제에 동의합니다.
          </p>
        </div>
      </div>
      </div>
    </div>
  );
}
