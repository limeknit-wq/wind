import { useEffect, useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import { PlannerTopBar } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { useSubscription } from '../../contexts/SubscriptionContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';

type ChangeType = 'NEW' | 'RENEWAL' | 'PRORATE' | 'CYCLE_UP' | 'DOWNGRADE';
interface ChangePreview {
  changeType: ChangeType;
  payable: boolean;
  hasActive: boolean;
  currentPlan: string | null;
  currentCycle: string | null;
  currentExpiresAt: string | null;
  amount: number;
  newExpiresAt: string | null;
  credit: number;
  fullPrice: number;
  currentPrice: number;
  remainingDays: number;
  totalDays: number;
  note: string | null;
}

type BillingCycle = 'monthly' | 'yearly';
type PlanKey = 'basic' | 'premium';

interface PlanFeature { icon: string; label: string; }
interface Plan {
  key: PlanKey;
  name: string;
  description: string;
  /** 월결제 시 월 단가(원) */
  monthlyPrice: number;
  /** 연결제 시 월 단가(원) — 약 2개월 무료 톤 */
  yearlyPricePerMonth: number;
  featuresPrefix?: string;
  features: PlanFeature[];
  badge?: string;
  highlight?: boolean;
}

const PLANS: Plan[] = [
  {
    key: 'basic',
    name: 'Basic',
    description: '시작하는 1인 FC를 위한 기본 기능',
    monthlyPrice: 10000,
    yearlyPricePerMonth: 10000,
    features: [
      { icon: 'lock_open', label: '설계 요청 · 보험 청구 · 실적 리포트 이용' },
      { icon: 'description', label: 'AI 보험 분석 일반 보고서 월 20건' },
      { icon: 'receipt_long', label: '보험 청구 월 20건' },
    ],
  },
  {
    key: 'premium',
    name: 'Premium',
    description: '활발하게 활동하는 FC를 위한 확장 패키지',
    monthlyPrice: 40000,
    yearlyPricePerMonth: 40000,
    featuresPrefix: 'Basic의 모든 기능 +',
    features: [
      { icon: 'description', label: 'AI 보험 분석 일반 보고서 무제한' },
      { icon: 'workspace_premium', label: 'AI 고급 보고서 무제한' },
      { icon: 'receipt_long', label: '보험 청구 무제한' },
      { icon: 'all_inclusive', label: '모든 기능 무제한 이용' },
    ],
    badge: '가장 인기',
    highlight: true,
  },
];

const fmtKRW = (n: number) => n.toLocaleString('ko-KR');

/** YYYY.MM.DD 포맷. */
function fmtDate(d: Date): string {
  return `${d.getFullYear()}.${String(d.getMonth() + 1).padStart(2, '0')}.${String(d.getDate()).padStart(2, '0')}`;
}

/** 오늘 ~ N개월/년 후의 "전날" 까지 = 1회 일시불로 사는 사용 기간. */
function calcUsageRange(cycle: BillingCycle): { start: string; end: string } {
  const now = new Date();
  const start = fmtDate(now);
  const end = new Date(now);
  if (cycle === 'yearly') end.setFullYear(end.getFullYear() + 1);
  else end.setMonth(end.getMonth() + 1);
  end.setDate(end.getDate() - 1);
  return { start, end: fmtDate(end) };
}

export default function PlannerSubscriptionUpgrade() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const sub = useSubscription();
  const [cycle, setCycle] = useState<BillingCycle>('yearly');
  const [selectedPlan, setSelectedPlan] = useState<PlanKey | null>(null);
  const [widgetReady, setWidgetReady] = useState(false);
  const [payError, setPayError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);
  const customerKey = user?.noEmp ?? ANONYMOUS;

  const selectedPlanInfo = useMemo(
    () => (selectedPlan ? PLANS.find((p) => p.key === selectedPlan) ?? null : null),
    [selectedPlan]
  );

  // 플랜/주기 전환 미리보기 — 선택한 plan+cycle 기준 (신규/갱신/차액/주기변경/다운그레이드)
  const cycleKo = cycle === 'yearly' ? '연결제' : '월결제';
  const [change, setChange] = useState<ChangePreview | null>(null);
  useEffect(() => {
    if (!selectedPlanInfo) { setChange(null); return; }
    let aborted = false;
    plannerApi.subscription.changePreview(selectedPlanInfo.name, cycleKo)
      .then((res) => { if (!aborted) setChange(res.data as unknown as ChangePreview); })
      .catch(() => { if (!aborted) setChange(null); });
    return () => { aborted = true; };
  }, [selectedPlanInfo, cycleKo]);

  const isDowngrade = change?.changeType === 'DOWNGRADE';

  // 결제 금액 — 백엔드 전환 정산액 우선, 로딩 전엔 로컬 정가
  const totalAmount = useMemo(() => {
    if (change && change.payable) return change.amount;
    if (!selectedPlanInfo) return 0;
    return cycle === 'yearly'
      ? selectedPlanInfo.monthlyPrice * 10
      : selectedPlanInfo.monthlyPrice;
  }, [change, selectedPlanInfo, cycle]);

  // 포인트 결제 (다른 결제와 동일 패턴: 부분/전액)
  const [pointBalance, setPointBalance] = useState(0);
  const [pointsToUse, setPointsToUse] = useState(0);
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => setPointBalance((res.data as unknown as { balance?: number })?.balance ?? 0))
      .catch(() => setPointBalance(0));
  }, []);
  const maxUsablePoints = useMemo(() => Math.min(pointBalance, totalAmount), [pointBalance, totalAmount]);
  useEffect(() => {
    if (pointsToUse > maxUsablePoints) setPointsToUse(maxUsablePoints);
  }, [maxUsablePoints, pointsToUse]);
  // 토스로 결제할 현금분 (포인트 차감 후)
  const paymentAmount = useMemo(() => Math.max(0, totalAmount - pointsToUse), [totalAmount, pointsToUse]);
  const isPointOnly = paymentAmount === 0 && pointsToUse > 0;

  const usage = useMemo(() => calcUsageRange(cycle), [cycle]);

  // 토스 위젯 1회 마운트 — 사용자 노출 시점에 결제수단 + 약관 영역 준비
  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    (async () => {
      try {
        const widgets = await mountPaymentWidgets({
          customerKey,
          amount: paymentAmount > 0 ? paymentAmount : 10000,
          paymentMethodSelector: '#fcsubu-payment-method',
          agreementSelector: '#fcsubu-agreement',
        });
        if (cancelled) return;
        widgetsRef.current = widgets;
        setWidgetReady(true);
      } catch (e) {
        if (!cancelled) setPayError(e instanceof Error ? e.message : '결제 모듈 로드 실패');
      }
    })();
    return () => { cancelled = true; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user?.noEmp]);

  // 결제 금액 변경 → 위젯 setAmount 동기화
  useEffect(() => {
    if (!widgetReady || !widgetsRef.current) return;
    if (paymentAmount < 100) return;
    widgetsRef.current.setAmount({ currency: 'KRW', value: paymentAmount }).catch(() => {});
  }, [paymentAmount, widgetReady]);

  const handlePay = async () => {
    setPayError(null);
    if (!selectedPlanInfo) { setPayError('플랜을 선택해주세요.'); return; }
    if (isDowngrade) { setPayError(change?.note ?? '지금은 변경할 수 없는 전환입니다.'); return; }
    // 전환 종류별 주문명. 차액=업그레이드, 주기변경=전환, 그 외=구독
    const baseName =
      change?.changeType === 'PRORATE' ? `${selectedPlanInfo.name} 업그레이드`
      : change?.changeType === 'CYCLE_UP' ? `${cycleKo} ${selectedPlanInfo.name} 전환`
      : `${cycleKo} ${selectedPlanInfo.name} 구독`;

    // 100% 포인트 결제 — 토스 우회
    if (isPointOnly) {
      setSubmitting(true);
      try {
        const res = await plannerApi.payment.payPointOnly({
          purpose: 'SUBSCRIPTION',
          totalPoints: pointsToUse,
          orderName: `${baseName} (포인트 ${pointsToUse.toLocaleString()}P 전액 사용)`.slice(0, 100),
          productSlug: selectedPlanInfo.name,
          regionGroup: cycleKo,
        });
        navigate(`/planner/payment-complete?orderId=${encodeURIComponent(res.data.orderId)}`);
      } catch (e) {
        setPayError(e instanceof Error ? e.message : '결제 요청 실패');
        setSubmitting(false);
      }
      return;
    }

    if (!widgetsRef.current) { setPayError('결제 위젯이 아직 준비되지 않았습니다.'); return; }
    if (paymentAmount < 100) { setPayError('결제 금액이 100원 미만입니다. 포인트 사용 금액을 줄여주세요.'); return; }
    setSubmitting(true);
    try {
      // prepare — plan 은 productSlug, 결제주기는 regionGroup 에 실어 보냄 (백엔드 SUBSCRIPTION 규약)
      const prep = await plannerApi.payment.prepare({
        purpose: 'SUBSCRIPTION',
        amount: paymentAmount,
        orderName: pointsToUse > 0
          ? `${baseName} (포인트 ${pointsToUse.toLocaleString()}P 사용)`.slice(0, 100)
          : baseName,
        pointsToUse: pointsToUse > 0 ? pointsToUse : undefined,
        productSlug: selectedPlanInfo.name, // 'Basic' | 'Premium'
        regionGroup: cycleKo,               // '월결제' | '연결제'
      });
      try {
        await requestPayment(widgetsRef.current, {
          orderId: prep.data.orderId,
          orderName: prep.data.orderName,
          successUrl: `${window.location.origin}/planner/payment-success`,
          failUrl: `${window.location.origin}/planner/payment-fail`,
        });
      } catch (e) {
        // 사용자가 결제창을 닫음 등 — prepare 흔적 정리 (best-effort)
        plannerApi.payment.abandon(prep.data.orderId).catch(() => {});
        throw e;
      }
    } catch (e) {
      setPayError(e instanceof Error ? e.message : '결제를 시작하지 못했습니다.');
    } finally {
      setSubmitting(false);
    }
  };


  return (
    <div className="fcsubu-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '구독 관리', onClick: () => navigate('/planner/subscription') },
          { label: '플랜 업그레이드' },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcsubu-content">
        <div className="fcsubu-layout">
          {/* 좌측 — hero(제목/부제/주기 토글) + 플랜 카드 3개 */}
          <div className="fcsubu-main">
            <div className="fcsubu-hero">
              <h1 className="fcsubu-title">나에게 맞는 플랜을 선택하세요.</h1>
              <p className="fcsubu-subtitle">
                언제든지 해지하실 수 있습니다. 연결제는 결제일 기준 1년간 사용 가능합니다.
              </p>

              <div className="fcsubu-cycle">
                <button
                  type="button"
                  className={`fcsubu-cycle-btn${cycle === 'monthly' ? ' is-active' : ''}`}
                  onClick={() => setCycle('monthly')}
                >
                  월결제
                </button>
                <button
                  type="button"
                  className={`fcsubu-cycle-btn${cycle === 'yearly' ? ' is-active' : ''}`}
                  onClick={() => setCycle('yearly')}
                >
                  연결제
                  <span className="fcsubu-cycle-badge">2개월 무료</span>
                </button>
              </div>
            </div>

            <div className="fcsubu-grid">
            {PLANS.map((p) => {
              // 월결제 모드: 정가 12개월 환산(참고용 연 가격)
              // 연결제 모드: 2개월 무료 → 실 결제액 monthlyPrice × 10, 월 환산 = 그 값 / 12
              const yearlyFull = p.monthlyPrice * 12;
              const yearlyPaid = p.monthlyPrice * 10;
              const monthlyAvg = Math.round(yearlyPaid / 12);
              const isSelected = selectedPlan === p.key;
              return (
                <div
                  key={p.key}
                  className={
                    'fcsubu-card'
                    + (p.highlight ? ' is-highlight' : '')
                    + (isSelected ? ' is-selected' : '')
                  }
                >
                  {p.badge && <span className="fcsubu-card-badge">{p.badge}</span>}
                  <h2 className="fcsubu-card-name">{p.name}</h2>
                  <p className="fcsubu-card-desc">{p.description}</p>

                  <div className="fcsubu-card-price">
                    {cycle === 'monthly' ? (
                      <>
                        <span className="fcsubu-card-price-amount">₩{fmtKRW(p.monthlyPrice)}</span>
                        <span className="fcsubu-card-price-unit">
                          원/월 (연 {fmtKRW(yearlyFull)}원)
                        </span>
                      </>
                    ) : (
                      <>
                        <span className="fcsubu-card-price-amount">₩{fmtKRW(yearlyPaid)}</span>
                        <span className="fcsubu-card-price-unit">
                          원/년 (월 환산 {fmtKRW(monthlyAvg)}원)
                        </span>
                      </>
                    )}
                  </div>

                  {(() => {
                    const isCurrent = sub.subscribed && sub.plan === p.name && sub.billingCycle === cycleKo;
                    const isUpgradeTarget = sub.subscribed && sub.plan === 'Basic' && p.name === 'Premium';
                    return (
                      <button
                        type="button"
                        className={`fcsubu-card-cta fcsubu-card-cta--primary${isSelected ? ' is-selected' : ''}`}
                        onClick={() => { if (!isCurrent) setSelectedPlan(p.key); }}
                        disabled={isCurrent}
                      >
                        {isCurrent ? '현재 이용 중' : isSelected ? '선택됨' : isUpgradeTarget ? '업그레이드' : '선택하기'}
                      </button>
                    );
                  })()}

                  <div className="fcsubu-card-divider" />

                  {p.featuresPrefix && (
                    <div className="fcsubu-card-features-prefix">{p.featuresPrefix}</div>
                  )}
                  <ul className="fcsubu-card-features">
                    {p.features.map((f, i) => (
                      <li key={i} className="fcsubu-card-feature">
                        <span className="material-symbols-rounded fcsubu-feature-icon">{f.icon}</span>
                        <span>{f.label}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              );
            })}
            </div>

            {/* 구독 · 결제 · 취소 규정 */}
            <div className="fcsubu-terms">
              <div className="fcsubu-terms-group">
                <h4 className="fcsubu-terms-title">구독 · 결제 안내</h4>
                <ul className="fcsubu-terms-list">
                  <li>결제 즉시 이용이 시작되며, 월결제는 결제일로부터 1개월, 연결제는 1년간 이용할 수 있습니다.</li>
                  <li>현재 자동 갱신은 제공되지 않습니다. 이용 기간 만료 시 구독이 해제되며, 계속 이용하려면 다시 결제해 주세요.</li>
                  <li>보유 포인트로 결제 금액의 일부 또는 전액을 사용할 수 있습니다.</li>
                </ul>
              </div>
              <div className="fcsubu-terms-group">
                <h4 className="fcsubu-terms-title">플랜 변경</h4>
                <ul className="fcsubu-terms-list">
                  <li>
                    <strong>업그레이드</strong>(Basic → Premium, 같은 결제주기): 남은 기간에 대한 차액만 결제하며 만료일은 그대로 유지됩니다.
                    <span className="fcsubu-terms-eg">예) 월 Basic(10,000원) 이용 중 30일 중 15일 남은 시점에 Premium(40,000원) 전환 → 차액 = (40,000 − 10,000) × 15/30 = <strong>15,000원</strong>만 결제, 만료일 그대로.</span>
                  </li>
                  <li>
                    <strong>결제주기 변경</strong>(월 → 연): 현재 구독의 잔여 가치를 크레딧으로 차감하고 결제일부터 새 1년으로 전환됩니다.
                    <span className="fcsubu-terms-eg">예) 월 Basic(10,000원) 30일 중 15일 남은 시점에 연 Basic(100,000원) 전환 → 잔여 크레딧 = 10,000 × 15/30 = 5,000원, 결제 = 100,000 − 5,000 = <strong>95,000원</strong>, 결제일부터 1년.</span>
                  </li>
                  <li>
                    <strong>다운그레이드</strong>(Premium → Basic, 연 → 월): 즉시 변경되지 않으며, 현재 구독 만료 후 원하는 플랜으로 다시 구독하실 수 있습니다.
                    <span className="fcsubu-terms-eg">예) 연 Premium 이용 중 Basic 으로 낮추려면 → 지금 결제 없이, 현재 구독 만료일에 Basic 으로 다시 구독.</span>
                  </li>
                </ul>
              </div>
              <div className="fcsubu-terms-group">
                <h4 className="fcsubu-terms-title">취소 · 환불</h4>
                <ul className="fcsubu-terms-list">
                  <li>구독 결제는 결제 완료 즉시 기능 이용이 시작되어 결제 취소 및 환불이 불가합니다.</li>
                  <li>단순 변심에 의한 환불은 어려우니, 결제 전 플랜과 결제주기를 확인해 주세요.</li>
                  <li>결제 · 이용 관련 문의는 1:1 문의를 이용해 주세요.</li>
                </ul>
              </div>
            </div>
          </div>

          {/* 우측 — 결제 패널 (sticky) */}
          <aside className="fcsubu-side">
            <div className="fcsubu-side-card">
              <h3 className="fcsubu-side-title">결제 정보</h3>

              {selectedPlanInfo ? (
                <>
                  <div className="fcsubu-side-rows">
                    <div className="fcsubu-side-row">
                      <span>플랜</span>
                      <strong>
                        {change?.changeType === 'PRORATE'
                          ? `${change.currentPlan} → ${selectedPlanInfo.name}`
                          : selectedPlanInfo.name}
                      </strong>
                    </div>
                    <div className="fcsubu-side-row">
                      <span>결제 주기</span>
                      <strong>{cycleKo}</strong>
                    </div>
                    {change?.changeType === 'PRORATE' ? (
                      <>
                        <div className="fcsubu-side-row">
                          <span>만료일</span>
                          <strong>{change.newExpiresAt} 유지</strong>
                        </div>
                        <div className="fcsubu-side-row">
                          <span>업그레이드 차액</span>
                          <strong>{fmtKRW(totalAmount)} 원</strong>
                        </div>
                      </>
                    ) : change?.changeType === 'CYCLE_UP' ? (
                      <>
                        <div className="fcsubu-side-row">
                          <span>새 만료일</span>
                          <strong>{change.newExpiresAt}</strong>
                        </div>
                        <div className="fcsubu-side-row">
                          <span>정가</span>
                          <strong>{fmtKRW(change.fullPrice)} 원</strong>
                        </div>
                        <div className="fcsubu-side-row">
                          <span>잔여 크레딧</span>
                          <strong>− {fmtKRW(change.credit)} 원</strong>
                        </div>
                      </>
                    ) : (
                      <>
                        <div className="fcsubu-side-row">
                          <span>{change?.changeType === 'RENEWAL' ? '연장 후 만료일' : '사용 기간'}</span>
                          <strong>
                            {change?.changeType === 'RENEWAL' && change.newExpiresAt
                              ? change.newExpiresAt
                              : `${usage.start} ~ ${usage.end}`}
                          </strong>
                        </div>
                        <div className="fcsubu-side-row">
                          <span>정가</span>
                          <strong>{fmtKRW(totalAmount)} 원</strong>
                        </div>
                      </>
                    )}
                  </div>
                  {change?.changeType === 'PRORATE' && (
                    <p className="fcsubu-upgrade-note">
                      남은 기간만큼 차액만 결제합니다(만료일 유지).
                      <span className="fcsubu-formula">
                        차액 = ({fmtKRW(change.fullPrice)} − {fmtKRW(change.currentPrice)}) × {change.remainingDays}/{change.totalDays} = {fmtKRW(change.amount)}원
                      </span>
                    </p>
                  )}
                  {change?.changeType === 'CYCLE_UP' && (
                    <p className="fcsubu-upgrade-note">
                      현재 구독의 잔여 가치를 차감하고 오늘부터 새 1년으로 전환됩니다.
                      <span className="fcsubu-formula">
                        잔여 크레딧 = {fmtKRW(change.currentPrice)} × {change.remainingDays}/{change.totalDays} = {fmtKRW(change.credit)}원
                      </span>
                      <span className="fcsubu-formula">
                        결제 = {fmtKRW(change.fullPrice)} − {fmtKRW(change.credit)} = {fmtKRW(change.amount)}원
                      </span>
                    </p>
                  )}
                  {isDowngrade && (
                    <p className="fcsubu-downgrade-note">{change?.note}</p>
                  )}

                  {!isDowngrade && <>
                  {/* 포인트 사용 — DB스토어/교육 결제와 동일 UI (fcdd-point-*) */}
                  <div className="fcdd-field fcsubu-side-pointfield">
                    <label className="fcdd-field-label">
                      포인트 사용
                      <span className="fcdd-point-balance">(보유 {fmtKRW(pointBalance)}P)</span>
                    </label>
                    <div className="fcdd-point-input-row">
                      <input
                        type="text"
                        inputMode="numeric"
                        className="fcdd-point-input"
                        placeholder="0"
                        value={pointsToUse ? pointsToUse.toLocaleString() : ''}
                        onChange={(e) => {
                          const v = parseInt(e.target.value.replace(/[^0-9]/g, ''), 10);
                          const next = Number.isFinite(v) ? v : 0;
                          setPointsToUse(Math.min(next, maxUsablePoints));
                        }}
                        disabled={maxUsablePoints === 0}
                      />
                      <span className="fcdd-point-unit">P</span>
                      <button
                        type="button"
                        className="fcdd-point-max-btn"
                        onClick={() => setPointsToUse(maxUsablePoints)}
                        disabled={maxUsablePoints === 0}
                      >
                        전액 사용
                      </button>
                    </div>
                  </div>

                  <div className="fcsubu-side-total">
                    {pointsToUse > 0 && (
                      <div className="fcsubu-side-total-sub">
                        <span>포인트 사용</span>
                        <span>− {fmtKRW(pointsToUse)} P</span>
                      </div>
                    )}
                    <div className="fcsubu-side-total-main">
                      <span>최종 결제 금액</span>
                      <strong>{fmtKRW(paymentAmount)} 원</strong>
                    </div>
                  </div>
                  </>}
                </>
              ) : (
                <div className="fcsubu-side-empty">
                  왼쪽에서 플랜을 선택해주세요.
                </div>
              )}

              <div className="fcsubu-side-payment" style={{ display: (isPointOnly || isDowngrade) ? 'none' : undefined }}>
                <h4 className="fcsubu-side-payment-title">결제 방법</h4>
                <div id="fcsubu-payment-method" />
                <div id="fcsubu-agreement" />
              </div>
              {isPointOnly && !isDowngrade && (
                <p className="fcsubu-side-point-only-note">100% 포인트 결제 — 토스 결제창을 거치지 않습니다.</p>
              )}

              {payError && <p className="fcsubu-side-error">{payError}</p>}

              <button
                type="button"
                className="fcsubu-side-pay-btn"
                onClick={handlePay}
                disabled={!selectedPlanInfo || submitting || isDowngrade || (!isPointOnly && !widgetReady)}
              >
                {submitting
                  ? '결제 진행 중...'
                  : !selectedPlanInfo
                    ? '플랜 선택 필요'
                    : isDowngrade
                      ? '만료 후 변경 가능'
                      : isPointOnly
                        ? `${pointsToUse.toLocaleString()}P 사용 결제`
                        : `${fmtKRW(paymentAmount)}원 결제하기`}
              </button>
              <p className="fcsubu-side-note">
                토스페이먼츠 자동결제 심사 완료 전까지는 1회성 결제로 진행됩니다.
              </p>
            </div>
          </aside>
        </div>
      </div>
    </div>
  );
}
