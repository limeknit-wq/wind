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
  dbType: string;
  settlementAmount: string;
  registeredAt: string;
}

/* ── Static data ─────────────────────────────────────────── */
const REPORT_ROWS: ReportRow[] = [
  {
    no: 4,
    initial: 'K',
    customerName: '김지수',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '지문적성 DB',
    settlementAmount: '1,250,000',
    registeredAt: '2025-12-01',
  },
  {
    no: 3,
    initial: 'L',
    customerName: '이태용',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '차금차금 DB',
    settlementAmount: '850,000',
    registeredAt: '2025-12-01',
  },
  {
    no: 2,
    initial: 'P',
    customerName: '박수진',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '다큐상조 DB',
    settlementAmount: '2,100,000',
    registeredAt: '2025-12-01',
  },
  {
    no: 1,
    initial: 'P',
    customerName: '박수진',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '메가케어 DB',
    settlementAmount: '2,100,000',
    registeredAt: '2025-12-01',
  },
];

const FILTER_TABS: FilterTab[] = ['전체', '지급 대기', '정산 완료'];

type DbTagStyle = { bg: string; fg: string };
function getDbTagStyle(dbType: string): DbTagStyle {
  if (dbType.includes('지문적성')) return { bg: 'rgba(75, 185, 130, 0.10)', fg: '#22c584' };
  if (dbType.includes('차금차금')) return { bg: 'rgba(166, 191, 255, 0.15)', fg: '#538aff' };
  if (dbType.includes('다큐상조')) return { bg: 'rgba(181, 129, 255, 0.08)', fg: '#bc8cff' };
  if (dbType.includes('메가케어')) return { bg: 'rgba(255, 234, 177, 0.15)', fg: '#ffcd45' };
  return { bg: 'rgba(255, 255, 255, 0.08)', fg: '#b2b5bd' };
}

/* ── SVG Icons (Figma 기준) ───────────────────────────────── */
/** 검색 아이콘 — Figma SearchBar 내 Vector (18×18) */
function SearchIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M12.5 12.5L16 16" stroke="#b2b5bd" strokeWidth="1.5" strokeLinecap="round" />
      <circle cx="7.5" cy="7.5" r="6" stroke="#b2b5bd" strokeWidth="1.5" />
    </svg>
  );
}

/** 트렌드 상승 화살표 — Figma 371:12500 (초록 우상향) */
function TrendUpIcon() {
  return (
    <svg width="12" height="7" viewBox="0 0 12 7" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M1 6L4.5 2.5L7 4.5L11 1" stroke="#22c55e" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M8 1H11V4" stroke="#22c55e" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

/** 목표 설정 아이콘 — Figma Write (24×24) */
function WriteIcon() {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M16.474 5.408l2.118 2.117m-.756-3.982L12.109 9.27a2.118 2.118 0 00-.58 1.082L11 13l2.648-.53c.41-.082.786-.283 1.082-.579l5.727-5.727a1.853 1.853 0 10-2.621-2.621z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M19 15v3a2 2 0 01-2 2H6a2 2 0 01-2-2V7a2 2 0 012-2h3" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

/** 엑셀 다운로드 아이콘 — Figma 371:12522 Container (12×12) */
function DownloadIcon() {
  return (
    <svg width="12" height="12" viewBox="0 0 12 12" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M6 1.5v6m0 0L3.5 5M6 7.5L8.5 5" stroke="currentColor" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M2 9v1.5h8V9" stroke="currentColor" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

/** 파일체크 아이콘 — Figma 371:12506 file_check_regular (18×18) */
function FileCheckIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M10.5 2.25H5.25a1.5 1.5 0 00-1.5 1.5v10.5a1.5 1.5 0 001.5 1.5h7.5a1.5 1.5 0 001.5-1.5V6L10.5 2.25z" stroke="currentColor" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M10.5 2.25V6h3.75" stroke="currentColor" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M7.5 10.5l1.5 1.5 3-3" stroke="currentColor" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

/* ── Goal Setting Modal ──────────────────────────────────── */
function GoalModal({ onClose }: { onClose: () => void }) {
  const [goalAmount, setGoalAmount] = useState('10,000,000');
  const [goalContracts, setGoalContracts] = useState('12');
  const [saved, setSaved] = useState(false);

  const handleSave = () => {
    setSaved(true);
    setTimeout(() => {
      setSaved(false);
      onClose();
    }, 1200);
  };

  return (
    <div className="fcr-modal-overlay" onClick={onClose}>
      <div className="fcr-modal" onClick={(e) => e.stopPropagation()}>
        <div className="fcr-modal-header">
          <h3 className="fcr-modal-title">이번 달 목표 설정</h3>
          <button className="fcr-modal-close" onClick={onClose} aria-label="닫기">&times;</button>
        </div>
        <div className="fcr-modal-body">
          <div className="fcr-modal-field">
            <label className="fcr-modal-label">목표 수수료 (원)</label>
            <input
              type="text"
              className="fcr-modal-input"
              value={goalAmount}
              onChange={(e) => setGoalAmount(e.target.value)}
            />
          </div>
          <div className="fcr-modal-field">
            <label className="fcr-modal-label">목표 계약 건수</label>
            <input
              type="text"
              className="fcr-modal-input"
              value={goalContracts}
              onChange={(e) => setGoalContracts(e.target.value)}
            />
          </div>
          <div className="fcr-modal-presets">
            <span className="fcr-modal-presets-label">빠른 설정:</span>
            {['5,000,000', '10,000,000', '15,000,000', '20,000,000'].map((v) => (
              <button
                key={v}
                className={`fcr-modal-preset${goalAmount === v ? ' active' : ''}`}
                onClick={() => setGoalAmount(v)}
              >
                {(parseInt(v.replaceAll(',', '')) / 10000).toLocaleString()}만
              </button>
            ))}
          </div>
        </div>
        <div className="fcr-modal-footer">
          <button className="fcr-modal-cancel" onClick={onClose}>취소</button>
          <button className="fcr-modal-save" onClick={handleSave}>
            {saved ? '저장 완료!' : '목표 저장'}
          </button>
        </div>
      </div>
    </div>
  );
}

/* ── Component ───────────────────────────────────────────── */
export default function PlannerReport() {
  const [search, setSearch] = useState('');
  const [activeTab, setActiveTab] = useState<FilterTab>('전체');
  const [page] = useState(1);
  const [showGoalModal, setShowGoalModal] = useState(false);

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
          <button className="fcr-goal-setting-btn" onClick={() => setShowGoalModal(true)}>
            <WriteIcon />
            목표 설정하기
          </button>
        </div>
      </div>

      {/* ── Metrics row (3 cards) ─────────────────────────── */}
      <div className="fcr-metrics-row">

        {/* Card 1 — 이번 달 예상 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__top">
            <div className="fcr-metric-card__text">
              <div className="fcr-metric-card__label">이번 달 예상 수수료</div>
              <div className="fcr-metric-card__value">
                <span className="fcr-metric-card__amount">6,500,000</span>
                <span className="fcr-metric-card__unit">원</span>
              </div>
            </div>
            <div className="fcr-metric-card__icon-wrap">
              <img src="/report/cash_regular.svg" alt="" aria-hidden="true" />
            </div>
          </div>
          <div className="fcr-metric-card__trend-row">
            <span className="fcr-trend-label">전월 대비</span>
            <span className="fcr-trend-pill">
              <TrendUpIcon />
              12.5%
            </span>
          </div>
        </div>

        {/* Card 2 — 지난달 지급 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__top">
            <div className="fcr-metric-card__text">
              <div className="fcr-metric-card__label">지난달 지급 수수료</div>
              <div className="fcr-metric-card__value">
                <span className="fcr-metric-card__amount">5,500,000</span>
                <span className="fcr-metric-card__unit">원</span>
              </div>
            </div>
            <div className="fcr-metric-card__icon-wrap">
              <img src="/report/refund_dollar_regular.svg" alt="" aria-hidden="true" />
            </div>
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

        {/* Card 3 — 이번 달 목표 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__top">
            <div className="fcr-metric-card__text">
              <div className="fcr-metric-card__label">이번 달 목표 수수료</div>
              <div className="fcr-metric-card__value">
                <span className="fcr-metric-card__amount">10,000,000</span>
                <span className="fcr-metric-card__unit">원</span>
              </div>
            </div>
            <div className="fcr-metric-card__icon-wrap">
              <img src="/report/flag_4_regular.svg" alt="" aria-hidden="true" />
            </div>
          </div>
          <div className="fcr-goal-row">
            <div className="fcr-goal-badge">
              <FileCheckIcon />
              총 12건 진행 중
            </div>
          </div>
        </div>
      </div>

      {/* ── Settlement detail table ───────────────────────── */}
      <div className="fc-table-section">
        <h2 className="fc-table-section__title">정산금 상세 내역</h2>

        {/* Filter bar */}
        <div className="fcr-filter-bar">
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

          <div className="fcr-filter-right">
            <div className="fcr-filter-search">
              <SearchIcon />
              <input
                type="text"
                placeholder="고객명, 상품명 검색..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
              />
            </div>

            <div className="fcr-filter-month">
              <select className="fcr-filter-select" defaultValue="2023년 10월" aria-label="월 선택">
                <option>2023년 10월</option>
                <option>2023년 09월</option>
                <option>2023년 08월</option>
              </select>
              <span className="material-symbols-rounded fcr-filter-month-icon">calendar_month</span>
            </div>

            <button className="fcr-excel-btn" type="button">
              <DownloadIcon />
              엑셀 다운로드
            </button>
          </div>
        </div>

        {/* Table */}
        <div className="fc-table-wrap">
          <table className="fc-table fcr-table">
            <thead>
              <tr>
                <th style={{ width: '6%' }}>NO.</th>
                <th style={{ width: '16%' }}>계약 정보</th>
                <th style={{ width: '14%' }}>연락처</th>
                <th style={{ width: '18%' }}>상품명</th>
                <th style={{ width: '12%' }}>DB 종류</th>
                <th style={{ width: '14%' }}>정산 금액 (원)</th>
                <th style={{ width: '14%' }}>등록일</th>
                <th style={{ width: '6%' }}>관리</th>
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
                    <td className="fcr-td-pad">{row.productName}</td>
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
                    <td className="fcr-td-pad">{row.settlementAmount}</td>
                    <td className="fcr-td-pad">{row.registeredAt}</td>
                    <td>
                      <button className="fcr-more-btn" aria-label="더보기">&#8942;</button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="fcr-pagination">
          <span className="fcr-pagination__info">전체 <strong>128</strong>명의 고객 중 <strong>1 - 3</strong>명 표시</span>
          <div className="fcr-pagination__pages">
            <button className="fcr-page-nav" aria-label="이전 페이지">&#8249;</button>
            {[1, 2, 3].map((n) => (
              <button key={n} className={`fcr-page-btn${page === n ? ' fcr-page-btn--active' : ''}`}>
                {n}
              </button>
            ))}
            <button className="fcr-page-btn" disabled>...</button>
            <button className="fcr-page-btn">5</button>
            <button className="fcr-page-nav" aria-label="다음 페이지">&#8250;</button>
          </div>
        </div>
      </div>

      {/* ── Goal Setting Modal ── */}
      {showGoalModal && <GoalModal onClose={() => setShowGoalModal(false)} />}

      {/* ── Chatbot widget ── */}
      <button className="fcr-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>
    </div>
  );
}
