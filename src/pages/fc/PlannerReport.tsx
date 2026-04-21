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

/* ── SearchIcon SVG ──────────────────────────────────────── */
function SearchIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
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
          <h1>실적 리포트</h1>
          <p style={{ color: 'var(--fc-text-muted)', fontSize: 14, marginTop: 6 }}>
            이번 달 나의 영업 패턴을 분석하고, 더 높은 목표를 향한 전략을 세워보세요.
          </p>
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
        <div className="fcr-metric-card fcr-metric-card--purple">
          <div className="fcr-metric-card__glow" aria-hidden="true" />
          <div className="fcr-metric-card__label">이번 달 예상 수수료</div>
          <div className="fcr-metric-card__value">6,500,000 원</div>
          <div className="fcr-metric-card__trend">↑ 12.5% 지난달 대비</div>
        </div>

        {/* Card 2 — 이번달 목표 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__label">이번달 목표 수수료</div>
          <div className="fcr-metric-card__value">10,000,000 원</div>
          <div className="fcr-metric-card__sub">총 12건 진행 중</div>
          <div className="fcr-progress-wrap">
            <div className="fcr-progress-label">
              <span>달성률</span>
              <span>65%</span>
            </div>
            <div className="fcr-progress-track">
              <div className="fcr-progress-fill" style={{ width: '65%' }} />
            </div>
          </div>
        </div>

        {/* Card 3 — 지난달 지급 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__label">지난달 지급 수수료</div>
          <div className="fcr-metric-card__value">7,500,000 원</div>
          <div className="fcr-achieve-badge">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
              <polyline points="20 6 9 17 4 12" />
            </svg>
            달성률 68%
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
          <select className="fcr-filter-select" defaultValue="2023년 10월">
            <option>2023년 10월</option>
            <option>2023년 09월</option>
            <option>2023년 08월</option>
          </select>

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
          <table className="fc-table">
            <thead>
              <tr>
                <th style={{ width: 48 }}>NO.</th>
                <th>계약 정보</th>
                <th>상품명</th>
                <th>DB 종류</th>
                <th>정산 금액</th>
                <th>등록일</th>
                <th>관리</th>
              </tr>
            </thead>
            <tbody>
              {filteredRows.length === 0 ? (
                <tr>
                  <td colSpan={7} style={{ textAlign: 'center', padding: '32px 16px', color: 'var(--fc-text-muted)' }}>
                    검색 결과가 없습니다.
                  </td>
                </tr>
              ) : (
                filteredRows.map((row) => (
                  <tr key={row.no}>
                    <td style={{ textAlign: 'center', color: 'var(--fc-text-muted)' }}>
                      {row.no}
                    </td>
                    <td>
                      <div className="fcr-contract-info">
                        <div className="fcr-contract-info__top">
                          <div className="fcr-contract-avatar" aria-label={row.customerName}>
                            {row.initial}
                          </div>
                          <span className="fcr-contract-info__name">{row.customerName}</span>
                        </div>
                        <div className="fcr-contract-info__meta">
                          {row.contractNo} &nbsp;/&nbsp; {row.phone}
                        </div>
                      </div>
                    </td>
                    <td>
                      <div className="fcr-product-info">
                        <span className="fcr-product-info__name">{row.productName}</span>
                        <span className="fcr-product-info__sub">{row.monthlyPremium}</span>
                      </div>
                    </td>
                    <td>
                      <span className="fcr-db-type">{row.dbType}</span>
                    </td>
                    <td>
                      <span className="fcr-amount">{row.settlementAmount}</span>
                    </td>
                    <td>
                      <span className="fcr-date">{row.registeredAt}</span>
                    </td>
                    <td>
                      <button className="fc-table-btn">상세보기</button>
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
            전체 12건 중 1 - {Math.min(3, filteredRows.length)}건 표시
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
      {/* ── Chatbot widget ── */}
      <div className="fcr-chatbot">
        <img src="/dbstore/robot_1_96_1733.png" alt="chatbot" className="fcr-chatbot-img" />
      </div>
    </div>
  );
}
