import { useEffect, useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import { MinusIcon, PlusIcon, XIcon } from '../../components/shared/icons';
import { PlannerTopBar } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';
import type { PlannerCartLineItem, PlannerCartShortage } from '../../types';

/**
 * 카트 결제 — 백엔드 FC_장바구니 라인 + root-common 풀 잔여 + 단일 결제 record 묶음.
 * 부족 라인 시 백엔드가 409 + body 에 shortages JSON, 프론트가 라인 수량 자동 조정.
 */
export default function PlannerCart() {
  const navigate = useNavigate();
  const { user } = useAuth();

  const [dbItems, setDbItems] = useState<PlannerCartLineItem[]>([]);
  const [selectedDb, setSelectedDb] = useState<Set<number>>(new Set());
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);

  const [widgetReady, setWidgetReady] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);
  const customerKey = user?.noEmp ?? ANONYMOUS;

  // 카트 로드
  const refreshCart = () => {
    setLoading(true);
    setLoadError(null);
    plannerApi.cart.list()
      .then((res) => {
        // 현재 결제 지원은 DB_PURCHASE 만 — EDU 라인이 들어와도 표시는 하되 결제 흐름에서 제외
        const items = res.data;
        setDbItems(items.filter((i) => i.productType === 'DB_PURCHASE'));
        // 디폴트 전체 선택
        setSelectedDb(new Set(items.filter((i) => i.productType === 'DB_PURCHASE').map((i) => i.id)));
      })
      .catch((e) => setLoadError(e instanceof Error ? e.message : '카트 조회 실패'))
      .finally(() => setLoading(false));
  };
  useEffect(() => { refreshCart(); }, []);

  const toggleDb = (id: number) => {
    setSelectedDb((prev) => {
      const n = new Set(prev);
      if (n.has(id)) n.delete(id); else n.add(id);
      return n;
    });
  };
  const toggleAllDb = () => {
    setSelectedDb(selectedDb.size === dbItems.length ? new Set() : new Set(dbItems.map((i) => i.id)));
  };

  const updateDbQty = async (id: number, delta: number) => {
    const target = dbItems.find((i) => i.id === id);
    if (!target) return;
    const next = Math.max(1, target.quantity + delta);
    if (next === target.quantity) return;
    // 잔여 초과 방지
    if (target.stockAvailable != null && next > target.stockAvailable) {
      alert(`재고가 ${target.stockAvailable}건 남아있어 그 이상 담을 수 없습니다.`);
      return;
    }
    try {
      const res = await plannerApi.cart.updateQuantity(id, { quantity: next });
      setDbItems((prev) => prev.map((i) => i.id === id ? res.data : i));
    } catch (e) {
      alert(e instanceof Error ? e.message : '수량 변경 실패');
    }
  };

  const removeDb = async (id: number) => {
    try {
      await plannerApi.cart.remove(id);
      setDbItems((prev) => prev.filter((i) => i.id !== id));
      setSelectedDb((prev) => { const n = new Set(prev); n.delete(id); return n; });
    } catch (e) {
      alert(e instanceof Error ? e.message : '삭제 실패');
    }
  };

  const deleteSelectedDb = async () => {
    if (selectedDb.size === 0) return;
    if (!window.confirm(`선택된 ${selectedDb.size}개 라인을 삭제할까요?`)) return;
    try {
      await plannerApi.cart.removeMultiple(Array.from(selectedDb));
      setDbItems((prev) => prev.filter((i) => !selectedDb.has(i.id)));
      setSelectedDb(new Set());
    } catch (e) {
      alert(e instanceof Error ? e.message : '선택 삭제 실패');
    }
  };

  // 가격 계산 — DB 라인만 (EDU 는 향후)
  const selectedDbItems = useMemo(() => dbItems.filter((i) => selectedDb.has(i.id)), [dbItems, selectedDb]);
  const totalCount = selectedDbItems.length;
  const totalPrice = selectedDbItems.reduce((s, i) => s + (i.unitPrice ?? 0) * i.quantity, 0);

  // 토스 위젯 마운트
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
    if (selectedDbItems.length === 0) { setError('결제할 라인을 선택하세요.'); return; }
    if (!widgetsRef.current) { setError('결제 위젯이 아직 준비되지 않았습니다.'); return; }
    if (totalPrice < 100) { setError('결제 금액이 100원 미만입니다.'); return; }
    setError(null);
    setSubmitting(true);
    try {
      const orderName = totalCount > 1
        ? `${selectedDbItems[0].productTitle} 외 ${totalCount - 1}건`
        : selectedDbItems[0].productTitle;
      let prep;
      try {
        prep = await plannerApi.payment.prepareCart({
          cartLineIds: Array.from(selectedDb),
          amount: totalPrice,
          orderName,
        });
      } catch (e) {
        // 409 + body 에 shortages JSON 파싱해서 자동 수량 조정
        const msg = e instanceof Error ? e.message : '';
        const m = msg.match(/\[.*\]/);
        if (m) {
          try {
            const shortages: PlannerCartShortage[] = JSON.parse(m[0]);
            // 백엔드가 release 까지 완료한 상태. 카트 다시 조회해서 정확한 잔여 받기.
            refreshCart();
            alert(`재고 부족으로 수량이 자동 조정되었습니다.\n${
              shortages.map((s) => `· ${s.productKey}: 요청 ${s.requested} → 남은 ${s.available}`).join('\n')
            }\n다시 결제해주세요.`);
            setSubmitting(false);
            return;
          } catch { /* fallthrough */ }
        }
        throw e;
      }

      try {
        await requestPayment(widgetsRef.current, {
          orderId: prep.data.orderId,
          orderName: prep.data.orderName,
          successUrl: `${window.location.origin}/planner/payment-success`,
          failUrl: `${window.location.origin}/planner/payment-fail`,
          customerName: user?.name,
        });
      } catch (e) {
        // 결제창 닫음 — best-effort abandon
        plannerApi.payment.abandon(prep.data.orderId).catch(() => {});
        throw e;
      }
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

        {loading && <div style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>불러오는 중...</div>}
        {!loading && loadError && (
          <div style={{ padding: 40, textAlign: 'center', color: 'var(--color-danger)' }}>{loadError}</div>
        )}
        {!loading && !loadError && dbItems.length === 0 && (
          <div style={{ padding: 80, textAlign: 'center', color: 'var(--text-muted)' }}>
            장바구니가 비어있습니다.
            <div style={{ marginTop: 16 }}>
              <button className="fcdd-buy-btn" style={{ maxWidth: 220 }} onClick={() => navigate('/planner/db-store')}>
                DB 스토어 둘러보기
              </button>
            </div>
          </div>
        )}

        {!loading && !loadError && dbItems.length > 0 && (
          <div className="fccart-layout">
            <div className="fccart-left">
              <div className="fccart-section">
                <div className="fccart-section-header">
                  <label className="fccart-check-label">
                    <input type="checkbox" className="fccart-checkbox"
                      checked={selectedDb.size === dbItems.length && dbItems.length > 0}
                      onChange={toggleAllDb} />
                    <span className="fccart-section-name">DB 스토어</span>
                    <span className="fccart-section-count">
                      <span className="fccart-section-count-sel">{selectedDb.size}</span>
                      {' / '}
                      <span className="fccart-section-count-total">{dbItems.length}</span>
                    </span>
                  </label>
                  <button className="fccart-select-delete" onClick={deleteSelectedDb}>선택삭제</button>
                </div>

                {dbItems.map((item) => {
                  const subtotal = (item.unitPrice ?? 0) * item.quantity;
                  const stock = item.stockAvailable;
                  const lowStock = stock != null && stock <= 10;
                  return (
                    <div key={item.id} className="fccart-item">
                      <input type="checkbox" className="fccart-checkbox"
                        checked={selectedDb.has(item.id)}
                        onChange={() => toggleDb(item.id)} />
                      <div className="fccart-item-thumb" style={{ background: 'var(--bg-tertiary)' }}>
                        <span className="fccart-item-thumb-label">{item.productTitle.slice(0, 2)}</span>
                      </div>
                      <div className="fccart-item-info">
                        <h3 className="fccart-item-name">{item.productTitle}</h3>
                        <p className="fccart-item-option">옵션: {item.regionLabel}</p>
                        {stock != null && (
                          <p className="fccart-item-option" style={{ color: lowStock ? 'var(--accent)' : undefined, fontWeight: lowStock ? 600 : undefined }}>
                            재고 {stock.toLocaleString()}건
                          </p>
                        )}
                      </div>
                      <div className="fccart-item-qty">
                        <button className="fccart-qty-btn" onClick={() => updateDbQty(item.id, -1)} disabled={item.quantity <= 1}><MinusIcon /></button>
                        <span className="fccart-qty-val">{item.quantity}</span>
                        <button className="fccart-qty-btn" onClick={() => updateDbQty(item.id, +1)}><PlusIcon /></button>
                      </div>
                      <div className="fccart-item-price-area">
                        <span className="fccart-final-price">{subtotal.toLocaleString()} 원</span>
                      </div>
                      <button className="fccart-remove-btn" onClick={() => removeDb(item.id)}><XIcon /></button>
                    </div>
                  );
                })}
              </div>
            </div>

            <div className="fccart-right">
              <div className="fccart-summary-card">
                <h3 className="fccart-summary-title">결제 예상 금액</h3>
                <div className="fccart-summary-rows">
                  <div className="fccart-summary-row">
                    <span>상품 수량</span><span>{totalCount}개</span>
                  </div>
                  <div className="fccart-summary-row">
                    <span>전체 상품 금액</span><span>{totalPrice.toLocaleString()}원</span>
                  </div>
                </div>
                <div className="fccart-summary-total-row">
                  <span>총 결제 금액</span>
                  <span className="fccart-summary-total-price">{totalPrice.toLocaleString()} 원</span>
                </div>
              </div>

              <div className="fcpc-payment-card">
                <h3 className="fcpc-payment-title">결제 방법</h3>
                <div id="payment-method-widget" />
                <div id="agreement-widget" />
              </div>

              {error && (
                <p style={{ color: 'var(--color-danger)', fontSize: 13, marginTop: 8, whiteSpace: 'pre-line' }}>
                  {error}
                </p>
              )}

              <button
                className="fccart-pay-btn"
                onClick={handleCheckout}
                disabled={!widgetReady || submitting || totalPrice < 100 || totalCount === 0}
                style={{ marginTop: 16 }}
              >
                {submitting ? '결제 진행 중...' : '결제하기'}
              </button>
              <p className="fccart-agree-text">
                회원 본인은 주문내용을 확인했으며, <span className="fccart-agree-link">구매조건</span> 및 <span className="fccart-agree-link">개인정보처리방침</span>과 결제에 동의합니다.
              </p>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
