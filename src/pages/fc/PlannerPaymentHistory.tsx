import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ChevronDownIcon, SearchIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerPaymentListItem, PlannerPaymentStatus } from '../../types';

/* ── Types & Constants ── */
type FilterTab = '전체' | '입금대기' | '결제완료' | '실패';

const TABS: FilterTab[] = ['전체', '입금대기', '결제완료', '실패'];

const TAB_TO_STATUS: Record<FilterTab, PlannerPaymentStatus[] | null> = {
  '전체': null,
  '입금대기': ['WAITING_FOR_DEPOSIT'],
  '결제완료': ['DONE'],
  '실패': ['FAILED', 'ABORTED', 'EXPIRED', 'CANCELED', 'PARTIAL_CANCELED'],
};

const METHOD_LABELS: Record<string, string> = {
  CARD: '카드', EASY_PAY: '간편결제', TRANSFER: '계좌이체',
  VIRTUAL_ACCOUNT: '가상계좌', MOBILE_PHONE: '휴대폰',
};

function statusBadge(status: PlannerPaymentStatus): { label: string; cls: string } {
  switch (status) {
    case 'WAITING_FOR_DEPOSIT': return { label: '입금대기', cls: 'pending' };
    case 'DONE': return { label: '결제완료', cls: 'done' };
    case 'CANCELED': return { label: '취소', cls: 'completed' };
    case 'PARTIAL_CANCELED': return { label: '부분취소', cls: 'completed' };
    case 'FAILED':
    case 'ABORTED':
    case 'EXPIRED': return { label: '실패', cls: 'completed' };
    case 'READY':
    case 'IN_PROGRESS': return { label: '진행중', cls: 'pending' };
    default: return { label: status, cls: 'completed' };
  }
}

export default function PlannerPaymentHistory() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState<FilterTab>('전체');
  const [searchQuery, setSearchQuery] = useState('');
  const [items, setItems] = useState<PlannerPaymentListItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // 최초 로드 — 전체 결제 이력
  useEffect(() => {
    setLoading(true);
    plannerApi.payment.getList({ purpose: 'POINT_CHARGE', page: 0, size: 50 })
      .then((res) => { setItems(res.data.content); setError(null); })
      .catch((err) => setError(err?.response?.data?.message || '결제 내역을 불러오지 못했습니다.'))
      .finally(() => setLoading(false));
  }, []);

  // 필터링 (탭 + 검색어)
  const filtered = useMemo(() => {
    const allowed = TAB_TO_STATUS[activeTab];
    const q = searchQuery.trim().toLowerCase();
    return items.filter((it) => {
      if (allowed && !allowed.includes(it.status)) return false;
      if (q && !(it.orderName.toLowerCase().includes(q) || it.orderId.toLowerCase().includes(q))) return false;
      return true;
    });
  }, [items, activeTab, searchQuery]);

  // 날짜별 그룹 (yyyy-MM-dd 단위)
  const grouped = useMemo(() => {
    const map = new Map<string, PlannerPaymentListItem[]>();
    for (const it of filtered) {
      const date = (it.requestedAt || '').slice(0, 10).replace(/-/g, '.');
      if (!map.has(date)) map.set(date, []);
      map.get(date)!.push(it);
    }
    return Array.from(map.entries()).sort((a, b) => b[0].localeCompare(a[0]));
  }, [filtered]);

  const handleAction = (item: PlannerPaymentListItem, action: 'detail' | 'retry' | 'inquiry') => {
    if (action === 'detail') {
      navigate(`/planner/payment-complete?orderId=${encodeURIComponent(item.orderId)}`);
    } else if (action === 'retry') {
      navigate('/planner/point-charge');
    } else if (action === 'inquiry') {
      navigate('/planner/inquiry');
    }
  };

  return (
    <div className="fcph-page">
      <div className="fcph-page-header">
        <h1 className="fcph-page-title">결제 내역</h1>
        <button className="fcph-receipt-link" onClick={() => navigate('/planner/point-charge')}>포인트 충전 →</button>
      </div>

      <div className="fcph-filter-bar">
        <div className="fcph-filter-left">
          <button className="fcph-sort-btn">
            <span>최신순</span>
            <ChevronDownIcon size={14} />
          </button>
        </div>
        <div className="fcph-filter-right">
          <div className="fcph-search-wrap">
            <SearchIcon size={16} />
            <input
              type="text"
              className="fcph-search-input"
              placeholder="주문명 또는 주문번호 검색"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          </div>
        </div>
      </div>

      <div className="fcph-tabs">
        {TABS.map((t) => (
          <button
            key={t}
            className={`fcph-tab${activeTab === t ? ' fcph-tab--active' : ''}`}
            onClick={() => setActiveTab(t)}
          >
            {t}
          </button>
        ))}
      </div>

      {loading && <div style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>불러오는 중...</div>}
      {error && <div style={{ padding: 40, textAlign: 'center', color: 'var(--text-danger, #e57373)' }}>{error}</div>}
      {!loading && !error && grouped.length === 0 && (
        <div style={{ padding: 80, textAlign: 'center', color: 'var(--text-muted)' }}>결제 내역이 없습니다.</div>
      )}

      <div className="fcph-order-list">
        {grouped.map(([date, list]) => (
          <div key={date} className="fcph-order-group">
            <div className="fcph-order-group-header">
              <div className="fcph-order-date-status">
                <span className="fcph-order-date">{date}</span>
              </div>
            </div>
            {list.map((item) => {
              const badge = statusBadge(item.status);
              return (
                <div key={item.id} className="fcph-order-card">
                  <div className="fcph-order-card-left">
                    <div className="fcph-order-thumb" style={{ background: 'var(--product-charge)' }}>
                      <span className="fcph-order-thumb-label">P</span>
                    </div>
                    <div className="fcph-order-info">
                      <h3 className="fcph-order-name">{item.orderName}</h3>
                      <p className="fcph-order-meta">
                        {METHOD_LABELS[item.method ?? ''] || item.method || '결제수단 미정'}
                        {' | '}
                        <span className={`fcph-status fcph-status--${badge.cls}`}>{badge.label}</span>
                      </p>
                      <p className="fcph-order-no">주문번호 {item.orderId}</p>
                    </div>
                  </div>
                  <div className="fcph-order-card-right">
                    <span className="fcph-order-price">
                      {(item.approvedAmount ?? item.requestedAmount).toLocaleString()} 원
                    </span>
                    <div className="fcph-order-actions">
                      {(item.status === 'WAITING_FOR_DEPOSIT' || item.status === 'DONE') && (
                        <button className="fcph-action-btn fcph-action-btn--primary" onClick={() => handleAction(item, 'detail')}>
                          {item.status === 'WAITING_FOR_DEPOSIT' ? '입금 안내' : '상세 보기'}
                        </button>
                      )}
                      {(item.status === 'FAILED' || item.status === 'ABORTED' || item.status === 'EXPIRED') && (
                        <button className="fcph-action-btn fcph-action-btn--primary" onClick={() => handleAction(item, 'retry')}>
                          다시 시도
                        </button>
                      )}
                      <button className="fcph-action-btn fcph-action-btn--outline" onClick={() => handleAction(item, 'inquiry')}>
                        문의하기
                      </button>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        ))}
      </div>
    </div>
  );
}
