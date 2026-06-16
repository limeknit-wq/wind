import { useEffect, useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import { MinusIcon, PlusIcon, XIcon } from '../../components/shared/icons';
import { PlannerTopBar } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { usePlannerCart } from '../../contexts/PlannerCartContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';
import type { PlannerCartLineItem, PlannerCartShortage } from '../../types';

/** DB 상품 슬러그 → 로고 이미지 경로 (DB 상세에 사용되는 동일 로고). */
const SLUG_LOGO: Record<string, string> = {
  charge:      '/dbstore/logo_cha.png',
  megacare:    '/dbstore/logo_megacare.png',
  daiku:       '/dbstore/logo_docu.png',
  refund:      '/dbstore/logo_re.png',
  fingerprint: '/dbstore/logo_print.png',
};

/**
 * 카트 결제 — 백엔드 FC_장바구니 라인 + root-common 풀 잔여 + 단일 결제 record 묶음.
 * 부족 라인 시 백엔드가 409 + body 에 shortages JSON, 프론트가 라인 수량 자동 조정.
 */
export default function PlannerCart() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const cartCtx = usePlannerCart();

  const [dbItems, setDbItems] = useState<PlannerCartLineItem[]>([]);
  const [eduItems, setEduItems] = useState<PlannerCartLineItem[]>([]);
  const [selectedDb, setSelectedDb] = useState<Set<number>>(new Set());
  const [selectedEdu, setSelectedEdu] = useState<Set<number>>(new Set());
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);

  const [widgetReady, setWidgetReady] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pointBalance, setPointBalance] = useState<number>(0);
  const [pointsToUse, setPointsToUse] = useState<number>(0);
  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);
  const customerKey = user?.noEmp ?? ANONYMOUS;

  // 카트 로드
  const refreshCart = () => {
    setLoading(true);
    setLoadError(null);
    plannerApi.cart.list()
      .then((res) => {
        const items = res.data;
        const dbs = items.filter((i) => i.productType === 'DB_PURCHASE');
        const edus = items.filter((i) => i.productType === 'EDU_PURCHASE');
        setDbItems(dbs);
        setEduItems(edus);
        // 디폴트 전체 선택
        setSelectedDb(new Set(dbs.map((i) => i.id)));
        setSelectedEdu(new Set(edus.map((i) => i.id)));
        // 글로벌 카트 카운트도 동기화 (TopBar 뱃지)
        void cartCtx?.refresh();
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
      void cartCtx?.refresh();
    } catch (e) {
      alert(e instanceof Error ? e.message : '수량 변경 실패');
    }
  };

  const removeDb = async (id: number) => {
    try {
      await plannerApi.cart.remove(id);
      setDbItems((prev) => prev.filter((i) => i.id !== id));
      setSelectedDb((prev) => { const n = new Set(prev); n.delete(id); return n; });
      void cartCtx?.refresh();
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
      void cartCtx?.refresh();
    } catch (e) {
      alert(e instanceof Error ? e.message : '선택 삭제 실패');
    }
  };

  // EDU 라인 helpers
  const toggleEdu = (id: number) => {
    setSelectedEdu((prev) => { const n = new Set(prev); if (n.has(id)) n.delete(id); else n.add(id); return n; });
  };
  const toggleAllEdu = () => {
    setSelectedEdu(selectedEdu.size === eduItems.length ? new Set() : new Set(eduItems.map((i) => i.id)));
  };
  const removeEdu = async (id: number) => {
    try {
      await plannerApi.cart.remove(id);
      setEduItems((prev) => prev.filter((i) => i.id !== id));
      setSelectedEdu((prev) => { const n = new Set(prev); n.delete(id); return n; });
      void cartCtx?.refresh();
    } catch (e) { alert(e instanceof Error ? e.message : '삭제 실패'); }
  };
  const deleteSelectedEdu = async () => {
    if (selectedEdu.size === 0) return;
    if (!window.confirm(`선택된 ${selectedEdu.size}개 라인을 삭제할까요?`)) return;
    try {
      await plannerApi.cart.removeMultiple(Array.from(selectedEdu));
      setEduItems((prev) => prev.filter((i) => !selectedEdu.has(i.id)));
      setSelectedEdu(new Set());
      void cartCtx?.refresh();
    } catch (e) { alert(e instanceof Error ? e.message : '선택 삭제 실패'); }
  };

  // 가격 계산 — DB + EDU 합산
  const selectedDbItems = useMemo(() => dbItems.filter((i) => selectedDb.has(i.id)), [dbItems, selectedDb]);
  const selectedEduItems = useMemo(() => eduItems.filter((i) => selectedEdu.has(i.id)), [eduItems, selectedEdu]);
  const totalCount = selectedDbItems.length + selectedEduItems.length;
  const totalPrice = selectedDbItems.reduce((s, i) => s + (i.unitPrice ?? 0) * i.quantity, 0)
                   + selectedEduItems.reduce((s, i) => s + (i.unitPrice ?? 0), 0);
  const cartEmpty = dbItems.length === 0 && eduItems.length === 0;

  // 포인트 사용 계산 — 단건 상세(PlannerDbProductDetail)와 동일 패턴
  const maxUsablePoints = useMemo(() => Math.min(pointBalance, totalPrice), [pointBalance, totalPrice]);
  const paymentAmount = useMemo(() => Math.max(0, totalPrice - pointsToUse), [totalPrice, pointsToUse]);
  const tossTooSmall = paymentAmount > 0 && paymentAmount < 100;
  const isPointOnly = paymentAmount === 0 && pointsToUse > 0;

  // 포인트 잔액 조회 (마운트 1회)
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => setPointBalance(res.data.balance ?? 0))
      .catch(() => setPointBalance(0));
  }, []);

  // 선택 변경 시 입력값 자동 보정 (한도 초과 → 자동 캡)
  useEffect(() => {
    if (pointsToUse > maxUsablePoints) setPointsToUse(maxUsablePoints);
  }, [maxUsablePoints, pointsToUse]);

  // 토스 위젯 마운트 — 카트가 비어있으면 위젯 div 자체가 DOM에 없으므로 skip.
  // 라인이 처음 들어온 시점에 1회 mount (SDK가 같은 customerKey면 캐시 재사용).
  useEffect(() => {
    if (!user) return;
    if (cartEmpty) return;
    let cancelled = false;
    (async () => {
      try {
        const widgets = await mountPaymentWidgets({
          customerKey,
          amount: paymentAmount >= 100 ? paymentAmount : totalPrice > 0 ? totalPrice : 100,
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
  }, [user?.noEmp, cartEmpty]);

  // 결제 금액 변경 시 토스 위젯 동기화 — paymentAmount(포인트 차감 후) 기준
  useEffect(() => {
    if (!widgetReady || !widgetsRef.current) return;
    if (paymentAmount < 100) return;
    widgetsRef.current.setAmount({ currency: 'KRW', value: paymentAmount }).catch(() => {});
  }, [paymentAmount, widgetReady]);

  /** 409 응답 body 의 shortages/eduDuplicates 안내 + refreshCart. 분기 두 곳에서 공유. */
  const handleCartConflict = (rawMessage: string): boolean => {
    const m = rawMessage.match(/\{.*\}/);
    if (!m) return false;
    try {
      const body = JSON.parse(m[0]) as { shortages?: PlannerCartShortage[]; alreadyOwnedEducationKeys?: string[] };
      refreshCart();
      const parts: string[] = [];
      if (body.shortages && body.shortages.length > 0) {
        parts.push('재고 부족:\n' + body.shortages.map((s) =>
          `· ${s.productKey}: 요청 ${s.requested} → 남은 ${s.available}`).join('\n'));
      }
      if (body.alreadyOwnedEducationKeys && body.alreadyOwnedEducationKeys.length > 0) {
        parts.push('이미 구매한 강의:\n' + body.alreadyOwnedEducationKeys.map((k) => `· 강의 #${k}`).join('\n'));
      }
      if (parts.length > 0) {
        alert(parts.join('\n\n') + '\n\n카트를 확인 후 다시 결제해주세요.');
        return true;
      }
    } catch { /* fallthrough */ }
    return false;
  };

  const handleCheckout = async () => {
    const allSelected = [...selectedDbItems, ...selectedEduItems];
    if (allSelected.length === 0) { setError('결제할 라인을 선택하세요.'); return; }
    if (totalCount === 0) return;
    setError(null);

    const orderName = totalCount > 1
      ? `${allSelected[0].productTitle} 외 ${totalCount - 1}건`
      : allSelected[0].productTitle;
    const cartLineIds = [...Array.from(selectedDb), ...Array.from(selectedEdu)];

    // 100% 포인트 결제 — 토스 우회 별도 흐름
    if (isPointOnly) {
      setSubmitting(true);
      try {
        const res = await plannerApi.payment.payCartPointOnly({
          cartLineIds,
          totalPoints: pointsToUse,
          orderName: `${orderName} (포인트 ${pointsToUse.toLocaleString()}P 전액 사용)`.slice(0, 100),
        });
        navigate(`/planner/payment-complete?orderId=${encodeURIComponent(res.data.orderId)}`);
      } catch (e) {
        const message = e instanceof Error ? e.message : '결제 요청 실패';
        if (!handleCartConflict(message)) setError(message);
        setSubmitting(false);
      }
      return;
    }

    // 일반 토스 결제
    if (!widgetsRef.current) { setError('결제 위젯이 아직 준비되지 않았습니다.'); return; }
    if (paymentAmount < 100) {
      setError('결제 금액이 100원 미만입니다. 포인트 사용 금액을 줄여주세요.');
      return;
    }
    setSubmitting(true);
    try {
      let prep;
      try {
        prep = await plannerApi.payment.prepareCart({
          cartLineIds,
          amount: paymentAmount,
          orderName: pointsToUse > 0
            ? `${orderName} (포인트 ${pointsToUse.toLocaleString()}P 사용)`.slice(0, 100)
            : orderName,
          pointsToUse: pointsToUse > 0 ? pointsToUse : undefined,
        });
      } catch (e) {
        const msg = e instanceof Error ? e.message : '';
        if (handleCartConflict(msg)) { setSubmitting(false); return; }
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
        {!loading && !loadError && cartEmpty && (
          <div style={{ padding: 80, textAlign: 'center', color: 'var(--text-muted)' }}>
            장바구니가 비어있습니다.
            <div style={{ marginTop: 16 }}>
              <button className="fcdd-buy-btn" style={{ maxWidth: 220 }} onClick={() => navigate('/planner/db-store')}>
                DB 스토어 둘러보기
              </button>
            </div>
          </div>
        )}

        {!loading && !loadError && !cartEmpty && (
          <div className="fccart-layout">
            <div className="fccart-left">
              {dbItems.length > 0 && (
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
                  const logo = SLUG_LOGO[item.productKey];
                  return (
                    <div key={item.id} className="fccart-item">
                      <input type="checkbox" className="fccart-checkbox"
                        checked={selectedDb.has(item.id)}
                        onChange={() => toggleDb(item.id)} />
                      <div className="fccart-item-thumb" style={{ background: 'var(--bg-tertiary)' }}>
                        {logo
                          ? <img src={logo} alt={item.productTitle} className="fccart-item-thumb-img" />
                          : <span className="fccart-item-thumb-label">{item.productTitle.slice(0, 2)}</span>}
                      </div>
                      <div className="fccart-item-info">
                        <h3 className="fccart-item-name">{item.productTitle}</h3>
                        <p className="fccart-item-option">옵션: {item.regionLabel}</p>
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
              )}

              {eduItems.length > 0 && (
              <div className="fccart-section" style={{ marginTop: 20 }}>
                <div className="fccart-section-header">
                  <label className="fccart-check-label">
                    <input type="checkbox" className="fccart-checkbox"
                      checked={selectedEdu.size === eduItems.length && eduItems.length > 0}
                      onChange={toggleAllEdu} />
                    <span className="fccart-section-name">교육·강의</span>
                    <span className="fccart-section-count">
                      <span className="fccart-section-count-sel">{selectedEdu.size}</span>
                      {' / '}
                      <span className="fccart-section-count-total">{eduItems.length}</span>
                    </span>
                  </label>
                  <button className="fccart-select-delete" onClick={deleteSelectedEdu}>선택삭제</button>
                </div>

                {eduItems.map((item) => {
                  const price = item.unitPrice ?? 0;
                  const accessLabel = item.accessDays == null
                    ? '수강 무제한'
                    : `${item.accessDays}일 수강 가능`;
                  return (
                    <div key={item.id} className="fccart-item">
                      <input type="checkbox" className="fccart-checkbox"
                        checked={selectedEdu.has(item.id)}
                        onChange={() => toggleEdu(item.id)} />
                      <div className="fccart-item-thumb fccart-item-thumb--edu">
                        {item.thumbnailUrl
                          ? <img src={item.thumbnailUrl} alt={item.productTitle} className="fccart-item-thumb-img" />
                          : <span className="fccart-item-thumb-label">강의</span>}
                      </div>
                      <div className="fccart-item-info">
                        <h3 className="fccart-item-name">{item.productTitle}</h3>
                        <p className="fccart-item-option">{accessLabel}</p>
                      </div>
                      <div className="fccart-item-price-area">
                        <span className="fccart-final-price">{price.toLocaleString()} 원</span>
                      </div>
                      <button className="fccart-remove-btn" onClick={() => removeEdu(item.id)}><XIcon /></button>
                    </div>
                  );
                })}
              </div>
              )}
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
                  {pointsToUse > 0 && (
                    <div className="fccart-summary-row fccart-summary-row--point-applied">
                      <span>포인트 사용</span>
                      <span>− {pointsToUse.toLocaleString()}P</span>
                    </div>
                  )}
                </div>

                <div className="fccart-point-section">
                  <label className="fccart-point-label">
                    포인트 사용
                    <span className="fccart-point-balance">(보유 {pointBalance.toLocaleString()}P)</span>
                  </label>
                  <div className="fccart-point-input-row">
                    <input
                      type="text"
                      inputMode="numeric"
                      className="fccart-point-input"
                      placeholder="0"
                      value={pointsToUse ? pointsToUse.toLocaleString() : ''}
                      onChange={(e) => {
                        const v = parseInt(e.target.value.replace(/[^0-9]/g, ''), 10);
                        const next = Number.isFinite(v) ? v : 0;
                        setPointsToUse(Math.min(next, maxUsablePoints));
                      }}
                      disabled={maxUsablePoints === 0}
                    />
                    <span className="fccart-point-unit">P</span>
                    <button
                      type="button"
                      className="fccart-point-max-btn"
                      onClick={() => setPointsToUse(maxUsablePoints)}
                      disabled={maxUsablePoints === 0}
                    >
                      전액 사용
                    </button>
                  </div>
                </div>

                <div className="fccart-summary-total-row">
                  <span>총 결제 금액</span>
                  <span className="fccart-summary-total-price">{paymentAmount.toLocaleString()} 원</span>
                </div>
                {tossTooSmall && (
                  <p className="fccart-min-note">* 토스 결제 최소 금액은 100원입니다. 포인트 사용 금액을 줄여주세요.</p>
                )}
                {isPointOnly && (
                  <p className="fccart-point-only-note">100% 포인트 결제 — 토스 결제창을 거치지 않습니다.</p>
                )}
              </div>

              {!isPointOnly && (
                <div className="fcpc-payment-card">
                  <h3 className="fcpc-payment-title">결제 방법</h3>
                  <div id="payment-method-widget" />
                  <div id="agreement-widget" />
                </div>
              )}

              {error && (
                <p style={{ color: 'var(--color-danger)', fontSize: 13, marginTop: 8, whiteSpace: 'pre-line' }}>
                  {error}
                </p>
              )}

              <button
                className="fccart-pay-btn"
                onClick={handleCheckout}
                disabled={submitting || totalCount === 0 || (!isPointOnly && (!widgetReady || paymentAmount < 100))}
                style={{ marginTop: 16 }}
              >
                {submitting ? '결제 진행 중...' : isPointOnly ? `${pointsToUse.toLocaleString()}P 사용 결제` : '결제하기'}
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
