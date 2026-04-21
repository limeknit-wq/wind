import { useState } from 'react';

/* ── Types ────────────────────────────────────────────────── */
type FilterTab = '전체' | '지급 대기' | '정산 완료';

interface ReportRow {
  no: number;
  /** First letter for avatar initial */
  initial: string;
  customerName: string;
  contractNo: string;
  phone: string;
  productName: string;
  monthlyPremium: string;
  dbType: string;
  settlementAmount: string;
  registeredAt: string;
}

/* ── Static data ─────────────────────────────────────────── */
const REPORT_ROWS: ReportRow[] = [
  {
    no: 1,
    initial: 'K',
    customerName: '김지수',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    monthlyPremium: '월납입: 150,000원',
    dbType: '지문적성 DB',
    settlementAmount: '1,250,000원',
    registeredAt: '2023.10.15',
  },
  {
    no: 2,
    initial: 'L',
    customerName: '이태용',
    contractNo: '#C-8819',
    phone: '010-9876-5432',
    productName: '다이렉트 건강보험',
    monthlyPremium: '월납입: 85,000원',
    dbType: '차금차금 DB',
    settlementAmount: '850,000원',
    registeredAt: '2023.10.12',
  },
  {
    no: 3,
    initial: 'P',
    customerName: '박수진',
    contractNo: '#C-8790',
    phone: '010-4567-8901',
    productName: '프리미엄 연금보험',
    monthlyPremium: '월납입: 300,000원',
    dbType: '다큐상조 DB',
    settlementAmount: '2,100,000원',
    registeredAt: '2023.10.08',
  },
];

const FILTER_TABS: FilterTab[] = ['전체', '지급 대기', '정산 완료'];

type DbTagStyle = { bg: string; fg: string };
function getDbTagStyle(dbType: string): DbTagStyle {
  if (dbType.includes('지문적성')) return { bg: 'rgba(151, 255, 173, 0.2)', fg: '#35bf73' };
  if (dbType.includes('차금차금')) return { bg: 'rgba(105, 148, 255, 0.2)', fg: '#2f71ff' };
  if (dbType.includes('다큐상조')) return { bg: 'rgba(255, 159, 151, 0.2)', fg: '#fb5151' };
  return { bg: 'rgba(255, 255, 255, 0.08)', fg: '#b2b5bd' };
}

function formatAmount(amount: string) {
  return amount.replaceAll('원', '').trim();
}

/* ── SearchIcon SVG ──────────────────────────────────────── */
function SearchIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  );
}

function ArrowUpIcon() {
  return (
    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 19V5" />
      <path d="m5 12 7-7 7 7" />
    </svg>
  );
}

/* ── Component ───────────────────────────────────────────── */
export default function PlannerReport() {
  const [search, setSearch] = useState('');
  const [headerSearch, setHeaderSearch] = useState('');
  const [activeTab, setActiveTab] = useState<FilterTab>('전체');
  const [page] = useState(1);

  const filteredRows = REPORT_ROWS.filter((r) => {
    const matchesSearch =
      search.trim() === '' ||
      r.customerName.includes(search) ||
      r.productName.includes(search);
    return matchesSearch;
  });

  return (
    <div className="fc-page">
      {/* ── Page header ───────────────────────────────────── */}
      <div className="fc-page-header">
        <div className="fc-page-header__left">
          <h1 className="fcr-page-title">실적 리포트</h1>
          <p className="fcr-page-desc">이번 달 나의 영업 패턴을 분석하고, 더 높은 목표를 향한 전략을 세워보세요.</p>
        </div>
        <div className="fc-page-header__right">
          <div className="fc-search">
            <SearchIcon />
            <input
              type="text"
              placeholder="통합 검색 (공지, 상품, 고객)..."
              value={headerSearch}
              onChange={(e) => setHeaderSearch(e.target.value)}
            />
          </div>
          <div className="fcr-avatar" aria-label="사용자 아바타">
            <img src="/report/fcr-user-profile.png" alt="사용자 프로필" width={32} height={32} style={{ borderRadius: '50%', objectFit: 'cover', display: 'block' }} />
          </div>
        </div>
      </div>

      {/* ── Metrics row (3 cards) ─────────────────────────── */}
      <div className="fcr-metrics-row">

        {/* Card 1 — 이번 달 예상 수수료 */}
        <div className="fcr-metric-card">
          <img className="fcr-metric-icon fcr-metric-icon--72" src="/report/cash_regular.svg" alt="" aria-hidden="true" />
          <div className="fcr-metric-card__label">이번 달 예상 수수료</div>
          <div className="fcr-metric-card__value">
            <span className="fcr-metric-card__amount">6,500,000</span>
            <span className="fcr-metric-card__unit">원</span>
          </div>
          <div className="fcr-metric-card__trend-row">
            <span className="fcr-trend-pill">
              <ArrowUpIcon />
              12.5%
            </span>
            <span className="fcr-trend-label">전월 대비</span>
          </div>
        </div>

        {/* Card 2 — 이번달 목표 수수료 */}
        <div className="fcr-metric-card">
          <img className="fcr-metric-icon fcr-metric-icon--60" src="/report/flag_4_regular.svg" alt="" aria-hidden="true" />
          <div className="fcr-metric-card__label">이번 달 목표 수수료</div>
          <div className="fcr-metric-card__value">
            <span className="fcr-metric-card__amount">10,000,000</span>
            <span className="fcr-metric-card__unit">원</span>
          </div>
          <div className="fcr-goal-badge">총 12건 진행 중</div>
        </div>

        {/* Card 3 — 지난달 지급 수수료 */}
        <div className="fcr-metric-card">
          <img className="fcr-metric-icon fcr-metric-icon--72" src="/report/refund_dollar_regular.svg" alt="" aria-hidden="true" />
          <div className="fcr-metric-card__label">지난 달 지급 수수료</div>
          <div className="fcr-metric-card__value">
            <span className="fcr-metric-card__amount">7,500,000</span>
            <span className="fcr-metric-card__unit">원</span>
          </div>
          <div className="fcr-progress-wrap">
            <div className="fcr-progress-label">
              <span>달성률</span>
              <span className="fcr-progress-value">68%</span>
            </div>
            <div className="fcr-progress-track">
              <div className="fcr-progress-fill" style={{ width: '68%' }} />
            </div>
          </div>
        </div>
      </div>

      {/* ── Settlement detail table ───────────────────────── */}
      <div className="fc-table-section">
        <div className="fc-table-section__header">
          <h2 className="fc-table-section__title">예상 정산금 상세 내역</h2>
        </div>

        {/* Filter bar */}
        <div className="fcr-filter-bar">
          <div className="fcr-filter-month">
            <span className="material-symbols-rounded fcr-filter-month-icon">calendar_month</span>
            <select className="fcr-filter-select" defaultValue="2023년 10월" aria-label="월 선택">
              <option>2023년 10월</option>
              <option>2023년 09월</option>
              <option>2023년 08월</option>
            </select>
          </div>

          <div className="fcr-filter-tabs" role="tablist">
            {FILTER_TABS.map((tab) => (
              <button
                key={tab}
                role="tab"
                aria-selected={activeTab === tab}
                className={`fcr-filter-tab${activeTab === tab ? ' fcr-filter-tab--active' : ''}`}
                onClick={() => setActiveTab(tab)}
              >
                {tab}
              </button>
            ))}
          </div>

          <div className="fcr-filter-search">
            <SearchIcon />
            <input
              type="text"
              placeholder="고객명, 상품명 검색..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>
        </div>

        {/* Table */}
        <div className="fc-table-wrap">
          <table className="fc-table fcr-table">
            <thead>
              <tr>
                <th style={{ width: 80 }}>NO.</th>
                <th style={{ width: 150 }}>계약 정보</th>
                <th style={{ width: 150 }}>연락처</th>
                <th style={{ width: 150 }}>상품명</th>
                <th style={{ width: 150 }}>DB 종류</th>
                <th style={{ width: 160 }}>정산 금액 (원)</th>
                <th style={{ width: 160 }}>등록일</th>
                <th style={{ width: 80 }}>관리</th>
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
                  <tr key={row.no}>
                    <td className="fcr-td-center">{row.no}</td>
                    <td>
                      <div className="fcr-contract-info">
                        <div className="fcr-contract-info__top">
                          <div className="fcr-contract-avatar" aria-label={row.customerName}>
                            {row.initial}
                          </div>
                          <span className="fcr-contract-info__name">{row.customerName}</span>
                        </div>
                        <div className="fcr-contract-info__meta">
                          {row.contractNo}
                        </div>
                      </div>
                    </td>
                    <td className="fcr-td-pad">{row.phone}</td>
                    <td>
                      <div className="fcr-product-info">
                        <span className="fcr-product-info__name">{row.productName}</span>
                        <span className="fcr-product-info__sub">{row.monthlyPremium}</span>
                      </div>
                    </td>
                    <td>
                      {(() => {
                        const s = getDbTagStyle(row.dbType);
                        return (
                          <span className="fcr-db-type" style={{ background: s.bg, color: s.fg }}>
                            {row.dbType}
                          </span>
                        );
                      })()}
                    </td>
                    <td>
                      <span className="fcr-amount">{formatAmount(row.settlementAmount)}</span>
                    </td>
                    <td>
                      <span className="fcr-date">{row.registeredAt}</span>
                    </td>
                    <td>
                      <button className="fcr-more-btn" aria-label="더보기">⋯</button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="fcr-pagination">
          <span className="fcr-pagination__info">전체 128명의 고객 중 1 - {Math.min(3, filteredRows.length)}명 표시</span>
          <div className="fcr-pagination__pages">
            <button className="fcr-page-nav" aria-label="이전 페이지">‹</button>
            {[1, 2, 3].map((n) => (
              <button key={n} className={`fcr-page-btn${page === n ? ' fcr-page-btn--active' : ''}`}>
                {n}
              </button>
            ))}
            <button className="fcr-page-nav" aria-label="다음 페이지">›</button>
          </div>
        </div>
      </div>
      {/* ── Chatbot widget ── */}
      <div className="fcr-chatbot">
        <img src="/dbstore/robot_1_96_1733.png" alt="chatbot" className="fcr-chatbot-img" />
      </div>
    </div>
  );
}
