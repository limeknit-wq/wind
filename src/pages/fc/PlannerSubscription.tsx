import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader, PaymentDetailModal } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import { useSubscription } from '../../contexts/SubscriptionContext';
import type { PlannerPaymentListItem } from '../../types/planner';

const TABS = ['구독 정보', '결제 내역'] as const;
type Tab = (typeof TABS)[number];

const STATUS_CHIPS = ['전체', '결제대기', '결제완료', '결제실패'] as const;
type StatusChip = (typeof STATUS_CHIPS)[number];
type PaymentCategory = '결제대기' | '결제완료' | '결제실패';

const PAY_PAGE_SIZE = 8;

/** 백엔드 결제 상태 → 화면 카테고리(대기/완료/실패) 매핑. */
function payCategory(status: string): PaymentCategory {
  if (status === 'DONE') return '결제완료';
  if (status === 'READY' || status === 'IN_PROGRESS' || status === 'WAITING_FOR_DEPOSIT') return '결제대기';
  return '결제실패'; // CANCELED/PARTIAL_CANCELED/ABORTED/EXPIRED/FAILED
}

const fmtNumber = (n: number) => n.toLocaleString('ko-KR');

/** yyyy-MM-dd 만료일까지 남은 일수 (로컬 날짜 기준, 음수면 만료). */
function daysUntil(dateStr: string | null): number | null {
  if (!dateStr) return null;
  const [y, m, d] = dateStr.split('-').map(Number);
  if (!y || !m || !d) return null;
  const exp = new Date(y, m - 1, d);
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  return Math.round((exp.getTime() - today.getTime()) / 86400000);
}

/** 이용 마지막 날 = 만료일 전날 (yyyy-MM-dd). */
function lastUsableDay(dateStr: string | null): string {
  if (!dateStr) return '-';
  const [y, m, d] = dateStr.split('-').map(Number);
  if (!y || !m || !d) return '-';
  const dt = new Date(y, m - 1, d);
  dt.setDate(dt.getDate() - 1);
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${dt.getFullYear()}-${pad(dt.getMonth() + 1)}-${pad(dt.getDate())}`;
}

// 플랜 정가 (백엔드 SUBSCRIPTION_PRICES 와 일치). [월결제, 연결제]
const PLAN_PRICES: Record<string, { monthly: number; yearly: number }> = {
  Basic: { monthly: 10000, yearly: 100000 },
  Premium: { monthly: 40000, yearly: 400000 },
};

const PAY_METHOD_LABELS: Record<string, string> = {
  CARD: '카드',
  EASY_PAY: '간편결제',
  TRANSFER: '계좌이체',
  VIRTUAL_ACCOUNT: '가상계좌',
  MOBILE_PHONE: '휴대폰',
  GIFT_CERTIFICATE: '상품권',
  FOREIGN_EASY_PAY: '해외간편결제',
  UNKNOWN: '기타',
};

export default function PlannerSubscription() {
  const navigate = useNavigate();
  const sub = useSubscription();
  const [activeTab, setActiveTab] = useState<Tab>('구독 정보');
  const [statusChip, setStatusChip] = useState<StatusChip>('전체');
  const [page, setPage] = useState(1);
  const [detailOrderId, setDetailOrderId] = useState<string | null>(null);

  // 구독 관리 진입 시 전역 구독 상태 최신화 (결제 직후 SPA 이동으로 stale 일 수 있어 강제 갱신)
  useEffect(() => {
    sub.refetch();
  }, [sub.refetch]);

  // 구독 결제 내역 (결제 상세 카드용) — 완료된 SUBSCRIPTION 결제만
  const [subPayments, setSubPayments] = useState<PlannerPaymentListItem[]>([]);
  useEffect(() => {
    if (!sub.subscribed) { setSubPayments([]); return; }
    let aborted = false;
    (async () => {
      try {
        const res = await plannerApi.payment.getList({ purpose: 'SUBSCRIPTION', status: 'DONE', size: 100 });
        const list = (res.data as unknown as { content?: PlannerPaymentListItem[] })?.content ?? [];
        if (!aborted) setSubPayments(list);
      } catch {
        if (!aborted) setSubPayments([]);
      }
    })();
    return () => { aborted = true; };
  }, [sub.subscribed]);

  // 현재 플랜 정가 (월/연)
  const planPrice = sub.plan ? PLAN_PRICES[sub.plan] : undefined;
  const isYearly = sub.billingCycle === '연결제';
  const currentAmount = planPrice ? (isYearly ? planPrice.yearly : planPrice.monthly) : null;

  // 결제 상세 — 최근 결제 + 누적 합계
  const paymentSummary = useMemo(() => {
    if (subPayments.length === 0) return null;
    const sorted = [...subPayments].sort((a, b) =>
      (b.approvedAt ?? b.requestedAt).localeCompare(a.approvedAt ?? a.requestedAt));
    const latest = sorted[0];
    const total = subPayments.reduce((s, p) => s + (p.approvedAmount ?? 0), 0);
    return { latest, total, count: subPayments.length };
  }, [subPayments]);

  // 결제 내역 탭 — 구독 관련 결제만 (purpose=SUBSCRIPTION)
  const [allPayments, setAllPayments] = useState<PlannerPaymentListItem[]>([]);
  const [payLoading, setPayLoading] = useState(true);
  useEffect(() => {
    let aborted = false;
    (async () => {
      setPayLoading(true);
      try {
        const res = await plannerApi.payment.getList({ purpose: 'SUBSCRIPTION', size: 200 });
        const list = (res.data as unknown as { content?: PlannerPaymentListItem[] })?.content ?? [];
        if (!aborted) setAllPayments(list);
      } catch {
        if (!aborted) setAllPayments([]);
      } finally {
        if (!aborted) setPayLoading(false);
      }
    })();
    return () => { aborted = true; };
  }, []);

  const payDate = (p: PlannerPaymentListItem) => (p.approvedAt ?? p.requestedAt ?? '').slice(0, 10);

  const filteredPayments = useMemo(() => {
    return allPayments.filter((p) =>
      statusChip === '전체' || payCategory(p.status) === statusChip);
  }, [allPayments, statusChip]);

  const totalPayPages = Math.max(1, Math.ceil(filteredPayments.length / PAY_PAGE_SIZE));
  const safePage = Math.min(page, totalPayPages);
  const pagePayments = filteredPayments.slice((safePage - 1) * PAY_PAGE_SIZE, safePage * PAY_PAGE_SIZE);
  const payPageNumbers = Array.from({ length: totalPayPages }, (_, i) => i + 1);

  return (
    <div className="fcsub-page">
      <PlannerTopBar
        breadcrumb={[{ label: '구독 관리' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcsub-content">
        <PlannerPageHeader
          title="구독 관리"
          subtitle="현재 이용 중인 구독 상품과 결제 정보를 확인하고 관리할 수 있습니다."
          rightAction={
            <button className="fcc-register-btn" onClick={() => navigate('/planner/subscription/upgrade')}>
              플랜 살펴보기
            </button>
          }
        />

        {/* 탭 — 고객관리와 동일한 fcdd-tabs 스타일 (라이트/다크 분기는 fcdd-tab 공통 룰) */}
        <div className="fcdd-tabs fcsub-tabs">
          {TABS.map((t) => (
            <button
              key={t}
              type="button"
              className={`fcdd-tab${activeTab === t ? ' active' : ''}`}
              onClick={() => setActiveTab(t)}
            >
              {t}
            </button>
          ))}
        </div>

        <div className="fcsub-tab-panel">
          {activeTab === '결제 내역' && (
            <div className="fcsub-pay">
              {/* 상단 필터: 상태 chip + 날짜 범위 + CSV */}
              <div className="fcsub-pay-filter">
                <div className="fcsub-pay-chips">
                  {STATUS_CHIPS.map((c) => (
                    <button
                      key={c}
                      type="button"
                      className={`fcst-pay-chip${statusChip === c ? ' fcst-pay-chip--active' : ''}`}
                      onClick={() => { setStatusChip(c); setPage(1); }}
                    >
                      {c}
                    </button>
                  ))}
                </div>
              </div>

              {/* 테이블 */}
              <div className="fcsub-pay-table-wrap">
                <table className="fcsub-pay-table">
                  <thead>
                    <tr>
                      <th>결제일</th>
                      <th>항목</th>
                      <th>결제 수단</th>
                      <th>결제 금액 (원)</th>
                      <th>상태</th>
                    </tr>
                  </thead>
                  <tbody>
                    {payLoading ? (
                      <tr><td colSpan={5} className="fcsub-pay-empty">결제 내역을 불러오는 중…</td></tr>
                    ) : pagePayments.length === 0 ? (
                      <tr><td colSpan={5} className="fcsub-pay-empty">결제 내역이 없습니다.</td></tr>
                    ) : (
                      pagePayments.map((row) => {
                        const cat = payCategory(row.status);
                        const amount = row.approvedAmount ?? row.requestedAmount;
                        return (
                          <tr
                            key={row.id}
                            className="fcsub-pay-row--clickable"
                            onClick={() => setDetailOrderId(row.orderId)}
                          >
                            <td>{payDate(row) || '-'}</td>
                            <td>
                              <div className="fcsub-pay-item-name">{row.orderName}</div>
                            </td>
                            <td>{row.method ? (PAY_METHOD_LABELS[row.method] ?? row.method) : '-'}</td>
                            <td>{fmtNumber(amount ?? 0)}</td>
                            <td>
                              <span className={`fcsub-pay-status fcsub-pay-status--${
                                cat === '결제완료' ? 'done' : cat === '결제실패' ? 'fail' : 'pending'
                              }`}>
                                {cat}
                              </span>
                            </td>
                          </tr>
                        );
                      })
                    )}
                  </tbody>
                </table>
              </div>

              {/* 페이지네이션 */}
              {totalPayPages > 1 && (
                <div className="fcsub-pay-pager">
                  <button type="button" className="fcsub-pay-pager-btn" onClick={() => setPage((p) => Math.max(1, p - 1))} aria-label="이전">‹</button>
                  {payPageNumbers.map((n) => (
                    <button
                      key={n}
                      type="button"
                      className={`fcsub-pay-pager-num${safePage === n ? ' is-active' : ''}`}
                      onClick={() => setPage(n)}
                    >
                      {n}
                    </button>
                  ))}
                  <button type="button" className="fcsub-pay-pager-btn" onClick={() => setPage((p) => Math.min(totalPayPages, p + 1))} aria-label="다음">›</button>
                </div>
              )}
            </div>
          )}

          {activeTab === '구독 정보' && (
            sub.loading ? (
              <div className="fcsub-empty">구독 정보를 불러오는 중…</div>
            ) : !sub.subscribed ? (
              /* 미구독 — 빈 상태 */
              <div className="fcsub-empty-state">
                <h3 className="fcsub-empty-title">이용 중인 구독이 없습니다</h3>
                <p className="fcsub-empty-desc">
                  설계 요청 · 보험 청구 · 실적 리포트는 구독 후 이용할 수 있습니다.<br />
                  나에게 맞는 플랜을 선택해 보세요.
                </p>
                <button
                  type="button"
                  className="fcsub-btn fcsub-btn--primary"
                  onClick={() => navigate('/planner/subscription/upgrade')}
                >
                  플랜 보러가기
                </button>
              </div>
            ) : (
              <div className="fcsub-grid">
                {/* 구독 정보 카드 */}
                <div className="fcsub-card">
                  <h3 className="fcsub-card-title">구독 정보</h3>
                  <div className="fcsub-plan-row">
                    <span className="fcsub-plan-name">{sub.plan} 구독</span>
                    <span className="fcsub-plan-badge">이용중</span>
                  </div>
                  <div className="fcsub-info-list">
                    <div className="fcsub-info-row">
                      <span className="fcsub-info-label">결제 플랜</span>
                      <span className="fcsub-info-value">
                        {sub.billingCycle && sub.plan
                          ? `${sub.billingCycle} ${sub.plan}`
                          : (sub.plan ?? sub.billingCycle ?? '-')}
                      </span>
                    </div>
                    <div className="fcsub-info-row">
                      <span className="fcsub-info-label">결제 금액</span>
                      <span className="fcsub-info-value">
                        {currentAmount != null ? `${fmtNumber(currentAmount)}원` : '-'}
                      </span>
                    </div>
                    <div className="fcsub-info-row">
                      <span className="fcsub-info-label">이용 기간</span>
                      <span className="fcsub-info-value">
                        {sub.startedAt ?? '-'} ~ {lastUsableDay(sub.expiresAt)}
                        {(() => {
                          const left = daysUntil(sub.expiresAt);
                          if (left == null) return null;
                          const label = left <= 0 ? '오늘 만료' : `${left}일 남음`;
                          return (
                            <span className={`fcsub-dday${left <= 10 ? ' fcsub-dday--soon' : ''}`}>
                              ({label})
                            </span>
                          );
                        })()}
                      </span>
                    </div>
                  </div>
                  {sub.plan !== 'Premium' && (
                    <div className="fcsub-actions">
                      <button
                        type="button"
                        className="fcsub-btn fcsub-btn--primary"
                        onClick={() => navigate('/planner/subscription/upgrade')}
                      >
                        플랜 업그레이드
                      </button>
                    </div>
                  )}
                </div>

                {/* 결제 상세 정보 카드 */}
                <div className="fcsub-card">
                  <h3 className="fcsub-card-title">결제 상세 정보</h3>
                  <div className="fcsub-info-list">
                    <div className="fcsub-info-row">
                      <span className="fcsub-info-label">결제 수단</span>
                      <span className="fcsub-info-value">
                        {paymentSummary?.latest.method
                          ? (PAY_METHOD_LABELS[paymentSummary.latest.method] ?? paymentSummary.latest.method)
                          : '-'}
                      </span>
                    </div>
                    <div className="fcsub-info-row">
                      <span className="fcsub-info-label">최근 결제일</span>
                      <span className="fcsub-info-value">{paymentSummary?.latest.approvedAt ?? '-'}</span>
                    </div>
                    <div className="fcsub-info-row">
                      <span className="fcsub-info-label">누적 결제 금액</span>
                      <span className="fcsub-info-value">
                        {paymentSummary
                          ? `${fmtNumber(paymentSummary.total)}원 (${paymentSummary.count}회 결제)`
                          : '-'}
                      </span>
                    </div>
                  </div>
                </div>
              </div>
            )
          )}
        </div>
      </div>

      <PaymentDetailModal
        orderId={detailOrderId}
        open={!!detailOrderId}
        onClose={() => setDetailOrderId(null)}
      />
    </div>
  );
}
