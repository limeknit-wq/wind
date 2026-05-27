import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PaymentDetailModal } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerPointLedgerItem, PlannerPointLedgerType } from '../../types';

type LedgerFilter = '전체' | '충전' | '사용' | '환불';

const FILTERS: LedgerFilter[] = ['전체', '충전', '사용', '환불'];
const PAGE_SIZE = 20;

function filterToType(f: LedgerFilter): PlannerPointLedgerType | undefined {
  switch (f) {
    case '충전': return 'CHARGE';
    case '사용': return 'USE';
    case '환불': return 'REFUND';
    default: return undefined;
  }
}

function typeKor(t: PlannerPointLedgerType): string {
  switch (t) {
    case 'CHARGE': return '충전';
    case 'USE': return '사용';
    case 'REFUND': return '환불';
    case 'EXPIRE': return '만료';
    case 'ADJUST': return '조정';
    default: return String(t);
  }
}

/** 부호 표시 — 양수는 +, 음수는 -(이미 붙어있음). */
function formatSignedAmount(n: number): string {
  return n > 0 ? `+${n.toLocaleString()}` : n.toLocaleString();
}

/** "2026-05-27 18:43:42" → "2026.05.27 18:43". */
function formatLedgerDate(raw: string): string {
  const m = raw.match(/^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})/);
  if (!m) return raw;
  return `${m[1]}.${m[2]}.${m[3]} ${m[4]}:${m[5]}`;
}

/**
 * 사용자 표시용 메모 — 백엔드 메모의 끝에 붙는 "(주문번호)" 같은 추적 식별자는 제거.
 * 백엔드 원본은 감사 로그용으로 그대로 보존됨.
 * 예: "상품 결제 포인트 사용 (fc-20260527184342-GbRnPgLyYd)" → "상품 결제 포인트 사용"
 */
function displayMemo(raw: string | null): string {
  if (!raw) return '-';
  return raw.replace(/\s*\([^()]*\)\s*$/, '').trim() || raw;
}

export default function PlannerPointHistory() {
  const navigate = useNavigate();
  const [balance, setBalance] = useState<number>(0);
  const [filter, setFilter] = useState<LedgerFilter>('전체');
  const [items, setItems] = useState<PlannerPointLedgerItem[]>([]);
  const [page, setPage] = useState<number>(0);
  const [totalPages, setTotalPages] = useState<number>(1);
  const [loading, setLoading] = useState<boolean>(false);
  const [error, setError] = useState<string | null>(null);
  const [detailOrderId, setDetailOrderId] = useState<string | null>(null);
  const [reloadTick, setReloadTick] = useState<number>(0);

  // 잔액 조회 (mount 1회)
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => setBalance(res.data.balance ?? 0))
      .catch(() => setBalance(0));
  }, []);

  // 필터 변경 시 page=0 리셋
  useEffect(() => { setPage(0); }, [filter]);

  // 이력 조회
  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError(null);
    plannerApi.points.getLedger({
      type: filterToType(filter),
      page,
      size: PAGE_SIZE,
    })
      .then((res) => {
        if (cancelled) return;
        setItems(res.data.content);
        setTotalPages(Math.max(1, res.data.totalPages));
      })
      .catch((e) => {
        if (cancelled) return;
        setError(e instanceof Error ? e.message : '포인트 이력 조회 실패');
        setItems([]);
        setTotalPages(1);
      })
      .finally(() => { if (!cancelled) setLoading(false); });
    return () => { cancelled = true; };
  }, [filter, page, reloadTick]);

  const paginationPages: (number | '...')[] = useMemo(() => {
    const total = totalPages;
    const current = page + 1;
    if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
    if (current <= 3) return [1, 2, 3, '...', total];
    if (current >= total - 2) return [1, '...', total - 2, total - 1, total];
    return [1, '...', current, '...', total];
  }, [page, totalPages]);

  return (
    <div className="fcpoh-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '환경 설정', onClick: () => navigate('/planner/settings', { state: { tab: '결제 및 자산 관리' } }) },
          { label: '포인트 이력' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcpoh-content">
        <div className="fcpoh-header">
          <h1 className="fcpoh-title">포인트 이력</h1>
          <p className="fcpoh-subtitle">충전·사용·환불·만료 등 잔액 변동 내역을 시간 순으로 확인합니다.</p>
        </div>

        {/* 현재 잔액 카드 */}
        <div className="fcpoh-balance-card">
          <div className="fcpoh-balance-row">
            <div>
              <div className="fcpoh-balance-label">현재 보유 포인트</div>
              <div className="fcpoh-balance-amount">{balance.toLocaleString()} P</div>
            </div>
            <button
              className="fcpoh-charge-btn"
              type="button"
              onClick={() => navigate('/planner/point-charge')}
            >
              충전하기
            </button>
          </div>
        </div>

        {/* 필터 + 리스트 카드 */}
        <div className="fcpoh-list-card">
          <div className="fcpoh-filters">
            {FILTERS.map((f) => (
              <button
                key={f}
                type="button"
                className={`fcpoh-chip${filter === f ? ' fcpoh-chip--active' : ''}`}
                onClick={() => setFilter(f)}
              >
                {f}
              </button>
            ))}
          </div>

          <div className="fcpoh-table-head">
            <span>날짜</span>
            <span>구분</span>
            <span>내용</span>
            <span style={{ textAlign: 'right' }}>금액</span>
            <span style={{ textAlign: 'right' }}>잔액</span>
          </div>

          <div className="fcpoh-list">
            {loading && <div className="fcpoh-empty">불러오는 중...</div>}
            {!loading && error && (
              <div className="fcpoh-empty" style={{ color: 'var(--text-danger, #e57373)' }}>{error}</div>
            )}
            {!loading && !error && items.length === 0 && (
              <div className="fcpoh-empty">포인트 이력이 없습니다.</div>
            )}
            {!loading && !error && items.map((it) => {
              const typeKey = it.type.toLowerCase();
              const clickable = !!it.orderId;
              const onClick = clickable ? () => setDetailOrderId(it.orderId) : undefined;
              return (
                <div
                  key={it.id}
                  className={`fcpoh-row fcpoh-row--${typeKey}${clickable ? ' fcpoh-row--clickable' : ''}`}
                  onClick={onClick}
                  role={clickable ? 'button' : undefined}
                  tabIndex={clickable ? 0 : undefined}
                  onKeyDown={clickable ? (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onClick?.(); } } : undefined}
                >
                  <span className="fcpoh-cell-date">{formatLedgerDate(it.registeredAt)}</span>
                  <span className={`fcpoh-cell-type fcpoh-cell-type--${typeKey}`}>
                    {typeKor(it.type)}
                  </span>
                  <span className="fcpoh-cell-memo">{displayMemo(it.memo)}</span>
                  <span className="fcpoh-cell-amount">
                    {formatSignedAmount(it.amount)} P
                  </span>
                  <span className="fcpoh-cell-balance">{it.balanceAfter.toLocaleString()} P</span>
                </div>
              );
            })}
          </div>

          {totalPages > 1 && (
            <div className="fce-pagination">
              <button
                className="fce-page-btn fce-page-btn--nav"
                type="button"
                onClick={() => setPage((p) => Math.max(0, p - 1))}
                disabled={page === 0}
              >
                <ChevronLeftIcon />
              </button>
              {paginationPages.map((p, i) =>
                p === '...' ? (
                  <span key={`dots-${i}`} className="fce-page-btn">...</span>
                ) : (
                  <button
                    key={p}
                    className={`fce-page-btn${page + 1 === p ? ' fce-page-btn--active' : ''}`}
                    type="button"
                    onClick={() => setPage(p - 1)}
                  >
                    {p}
                  </button>
                )
              )}
              <button
                className="fce-page-btn fce-page-btn--nav"
                type="button"
                onClick={() => setPage((p) => Math.min(totalPages - 1, p + 1))}
                disabled={page === totalPages - 1}
              >
                <ChevronRightIcon />
              </button>
            </div>
          )}
        </div>
      </div>

      <PaymentDetailModal
        orderId={detailOrderId}
        open={detailOrderId !== null}
        onClose={() => setDetailOrderId(null)}
        onAfterCancel={() => setReloadTick((n) => n + 1)}
      />
    </div>
  );
}
