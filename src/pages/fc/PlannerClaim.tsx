import { useState } from 'react';

/* ── Types ────────────────────────────────────────────────── */
type ClaimStatus = '접수 완료' | '심사 중' | '추가 서류 필요' | '지급 완료';

interface ClaimRow {
  id: string;
  customer: string;
  insurer: string;
  accidentType: string;
  amount: string;
  receivedAt: string;
  status: ClaimStatus;
}

/* ── Static data ─────────────────────────────────────────── */
const CLAIM_ROWS: ClaimRow[] = [
  {
    id: '#CLM-2023-001',
    customer: '홍길동',
    insurer: '현대해상',
    accidentType: '교통사고',
    amount: '₩2,500,000',
    receivedAt: '2023-10-24 09:30',
    status: '접수 완료',
  },
  {
    id: '#CLM-2023-002',
    customer: '김철수',
    insurer: '삼성화재',
    accidentType: '질병/상해',
    amount: '₩850,000',
    receivedAt: '2023-10-24 11:15',
    status: '심사 중',
  },
  {
    id: '#CLM-2023-003',
    customer: '이영희',
    insurer: 'DB손해보험',
    accidentType: '화재/재물',
    amount: '₩15,000,000',
    receivedAt: '2023-10-23 14:20',
    status: '추가 서류 필요',
  },
  {
    id: '#CLM-2023-004',
    customer: '박민수',
    insurer: 'KB손해보험',
    accidentType: '배상책임',
    amount: '₩3,200,000',
    receivedAt: '2023-10-22 16:45',
    status: '지급 완료',
  },
  {
    id: '#CLM-2023-005',
    customer: '최동호',
    insurer: '메리츠화재',
    accidentType: '교통사고',
    amount: '₩1,100,000',
    receivedAt: '2023-10-22 10:05',
    status: '지급 완료',
  },
];

const STATUS_BADGE_CLASS: Record<ClaimStatus, string> = {
  '접수 완료': 'fc-badge fc-badge--blue',
  '심사 중': 'fc-badge fc-badge--yellow',
  '추가 서류 필요': 'fc-badge fc-badge--orange',
  '지급 완료': 'fc-badge fc-badge--green',
};

/* ── Summary card config ─────────────────────────────────── */
interface SummaryCard {
  colorKey: 'purple' | 'yellow' | 'green' | 'red';
  badge: string;
  label: string;
  value: string;
  trend: string;
  trendDir: 'up' | 'down' | 'neu';
}

const SUMMARY_CARDS: SummaryCard[] = [
  {
    colorKey: 'purple',
    badge: 'TODAY',
    label: '접수 완료',
    value: '142',
    trend: '↑ 12%',
    trendDir: 'up',
  },
  {
    colorKey: 'yellow',
    badge: 'COMPLETED',
    label: '심사 중',
    value: '86',
    trend: '↓ 3%',
    trendDir: 'down',
  },
  {
    colorKey: 'green',
    badge: 'ACTION REQUIRED',
    label: '지급 완료',
    value: '1,204',
    trend: '↑ 8%',
    trendDir: 'up',
  },
  {
    colorKey: 'red',
    badge: '',
    label: '추가 서류 필요',
    value: '28',
    trend: '+5',
    trendDir: 'neu',
  },
];

/* ── SearchIcon SVG ──────────────────────────────────────── */
function SearchIcon() {
  return (
    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  );
}

/* ── Component ───────────────────────────────────────────── */
export default function PlannerClaim() {
  const [search, setSearch] = useState('');
  const [page] = useState(1);

  const filteredRows = CLAIM_ROWS.filter(
    (r) =>
      search.trim() === '' ||
      r.id.toLowerCase().includes(search.toLowerCase()) ||
      r.customer.includes(search) ||
      r.insurer.includes(search) ||
      r.accidentType.includes(search),
  );

  return (
    <div className="fc-page">
      {/* ── Page header ───────────────────────────────────── */}
      <div className="fc-page-header">
        <div className="fc-page-header__left">
          <h1>전체 청구 내역</h1>
          <p>Manage and track all insurance claims in real-time.</p>
        </div>
        <div className="fc-page-header__right">
          <div className="fc-search">
            <SearchIcon />
            <input
              type="text"
              placeholder="Search claims..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>
          <button className="fccl-cta-btn">신규 보험청구 신청</button>
        </div>
      </div>

      {/* ── Summary bento grid ────────────────────────────── */}
      <div className="fccl-summary-grid">
        {SUMMARY_CARDS.map((card) => (
          <div
            key={card.label}
            className={`fccl-card fccl-card--${card.colorKey}`}
          >
            <div className="fccl-card__glow" aria-hidden="true" />
            {card.badge && (
              <div className="fccl-card__badge">{card.badge}</div>
            )}
            <div className="fccl-card__label">{card.label}</div>
            <div className="fccl-card__value">{card.value}</div>
            <div className={`fccl-card__trend fccl-card__trend--${card.trendDir}`}>
              {card.trend}
            </div>
          </div>
        ))}
      </div>

      {/* ── Recent claims table ───────────────────────────── */}
      <div className="fc-table-section">
        <div className="fc-table-section__header">
          <h2 className="fc-table-section__title">최근 청구 목록</h2>
          <button className="fc-table-section__link">View All</button>
        </div>

        <div className="fc-table-wrap">
          <table className="fc-table">
            <thead>
              <tr>
                <th>청구 번호</th>
                <th>고객명</th>
                <th>보험사</th>
                <th>사고 유형</th>
                <th>청구 금액</th>
                <th>접수 일시</th>
                <th>현재 상태</th>
                <th>ACTION</th>
              </tr>
            </thead>
            <tbody>
              {filteredRows.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '32px 16px', color: 'var(--fc-text-muted)' }}>
                    검색 결과가 없습니다.
                  </td>
                </tr>
              ) : (
                filteredRows.map((row) => (
                  <tr key={row.id}>
                    <td><span className="fccl-clm-num">{row.id}</span></td>
                    <td><span className="fccl-customer">{row.customer}</span></td>
                    <td>{row.insurer}</td>
                    <td>{row.accidentType}</td>
                    <td><span className="fccl-amount">{row.amount}</span></td>
                    <td>{row.receivedAt}</td>
                    <td>
                      <span className={STATUS_BADGE_CLASS[row.status]}>
                        {row.status}
                      </span>
                    </td>
                    <td>
                      <button className="fc-table-btn">보기</button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="fc-pagination">
          <span className="fc-pagination__info">
            Showing 1 to {Math.min(5, filteredRows.length)} of 248 entries
          </span>
          <div className="fc-pagination__pages">
            {[1, 2, 3].map((n) => (
              <button
                key={n}
                className={`fc-pagination__btn${page === n ? ' fc-pagination__btn--active' : ''}`}
              >
                {n}
              </button>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
