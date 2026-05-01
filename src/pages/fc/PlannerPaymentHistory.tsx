import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
type FilterTab = '전체' | '포인트 사용' | 'DB 스토어' | '교육/특강';
type OrderStatus = '입금대기' | '결제완료' | '다운로드 완료';

interface OrderGroup {
  date: string;
  status: OrderStatus;
  items: OrderItem[];
}

interface OrderItem {
  id: number;
  name: string;
  unitPrice: number;
  qty: number;
  option: string;
  orderNo: string;
  iconBg: string;
  iconLabel: string;
  totalPrice: number;
}

/* ── Static Data ── */
const TABS: FilterTab[] = ['전체', '포인트 사용', 'DB 스토어', '교육/특강'];

const ORDER_GROUPS: OrderGroup[] = [
  {
    date: '2025.12.06',
    status: '입금대기',
    items: [{
      id: 1, name: '메가케어 DB', unitPrice: 15000, qty: 10, option: '지역 무관 (전국)',
      orderNo: '2026042450034121', iconBg: '#4A90D9', iconLabel: '메가', totalPrice: 120000,
    }],
  },
  {
    date: '2025.12.01',
    status: '결제완료',
    items: [{
      id: 2, name: '차금차금 DB', unitPrice: 15000, qty: 420, option: '수도권 (서울/경기)',
      orderNo: '2026042450034121', iconBg: '#34A853', iconLabel: '차금', totalPrice: 6300000,
    }],
  },
  {
    date: '2025.11.14',
    status: '다운로드 완료',
    items: [{
      id: 3, name: '다큐상조 DB', unitPrice: 10000, qty: 35, option: '지역 무관 (전국)',
      orderNo: '2026042450034121', iconBg: '#E8913A', iconLabel: '다큐', totalPrice: 350000,
    }],
  },
];

function ChevronDownIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><polyline points="6 9 12 15 18 9" /></svg>
  );
}

function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" /></svg>
  );
}

function statusActions(status: OrderStatus, navigate: (path: string) => void): { label: string; variant: 'primary' | 'ghost' | 'outline'; onClick: () => void }[] {
  switch (status) {
    case '입금대기':
      return [
        { label: '입금하기', variant: 'primary', onClick: () => navigate('/planner/point-charge') },
        { label: '취소 요청', variant: 'outline', onClick: () => alert('취소 요청이 접수되었습니다.') },
        { label: '문의하기', variant: 'outline', onClick: () => navigate('/planner/inquiry') },
      ];
    case '결제완료':
      return [
        { label: 'DB 다운로드', variant: 'primary', onClick: () => alert('DB 다운로드가 시작됩니다.') },
        { label: '다시 구매하기', variant: 'outline', onClick: () => navigate('/planner/db-store') },
        { label: '문의하기', variant: 'outline', onClick: () => navigate('/planner/inquiry') },
      ];
    case '다운로드 완료':
      return [
        { label: 'DB 다운로드', variant: 'primary', onClick: () => alert('DB 다운로드가 시작됩니다.') },
        { label: '다시 구매하기', variant: 'outline', onClick: () => navigate('/planner/db-store') },
        { label: '문의하기', variant: 'outline', onClick: () => navigate('/planner/inquiry') },
      ];
  }
}

export default function PlannerPaymentHistory() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState<FilterTab>('전체');
  const [searchQuery, setSearchQuery] = useState('');

  return (
    <div className="fcph-page">
      <div className="fcph-page-header">
        <h1 className="fcph-page-title">결제 내역</h1>
        <button className="fcph-receipt-link">영수증/계산서 조회 →</button>
      </div>

      {/* Filter bar */}
      <div className="fcph-filter-bar">
        <div className="fcph-filter-left">
          <button className="fcph-sort-btn">
            <span>최신순</span>
            <ChevronDownIcon />
          </button>
        </div>
        <div className="fcph-filter-right">
          <div className="fcph-search-wrap">
            <SearchIcon />
            <input
              type="text"
              className="fcph-search-input"
              placeholder="검색어를 입력하세요"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          </div>
          <button className="fcph-search-btn">조회하기</button>
        </div>
      </div>

      {/* Tabs */}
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

      {/* Order list */}
      <div className="fcph-order-list">
        {ORDER_GROUPS.map((group, gi) => (
          <div key={gi} className="fcph-order-group">
            <div className="fcph-order-group-header">
              <div className="fcph-order-date-status">
                <span className="fcph-order-date">{group.date}</span>
                <span className={`fcph-status fcph-status--${group.status === '입금대기' ? 'pending' : group.status === '결제완료' ? 'done' : 'completed'}`}>
                  {group.status}
                </span>
              </div>
              <button className="fcph-order-detail-link">주문 상세 →</button>
            </div>

            {group.items.map((item) => (
              <div key={item.id} className="fcph-order-card">
                <div className="fcph-order-card-left">
                  <div className="fcph-order-thumb" style={{ background: item.iconBg }}>
                    <span className="fcph-order-thumb-label">{item.iconLabel}</span>
                  </div>
                  <div className="fcph-order-info">
                    <h3 className="fcph-order-name">{item.name}</h3>
                    <p className="fcph-order-meta">
                      건당 {item.unitPrice.toLocaleString()}원 | 수량 {item.qty} | 옵션: {item.option}
                    </p>
                    <p className="fcph-order-no">주문번호 {item.orderNo}</p>
                  </div>
                </div>
                <div className="fcph-order-card-right">
                  <span className="fcph-order-price">{item.totalPrice.toLocaleString()} 원</span>
                  <div className="fcph-order-actions">
                    {statusActions(group.status, navigate).map((action) => (
                      <button
                        key={action.label}
                        className={`fcph-action-btn fcph-action-btn--${action.variant}`}
                        onClick={action.onClick}
                      >
                        {action.label}
                      </button>
                    ))}
                  </div>
                </div>
              </div>
            ))}
          </div>
        ))}
      </div>
    </div>
  );
}
