import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  DownloadIcon,
  FileCheckIcon,
  SearchIcon,
  WriteIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, FcSelect } from '../../components/fc';

const MONTH_OPTIONS = ['2023년 10월', '2023년 09월', '2023년 08월'] as const;

/* ── Types ────────────────────────────────────────────────── */
type FilterTab = '전체' | '지급대기' | '정산완료';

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

const FILTER_TABS: FilterTab[] = ['전체', '지급대기', '정산완료'];

type DbTagStyle = { bg: string; fg: string };
function getDbTagStyle(dbType: string): DbTagStyle {
  if (dbType.includes('지문적성')) return { bg: 'var(--report-tag-fingerprint-bg)', fg: 'var(--report-tag-fingerprint-fg)' };
  if (dbType.includes('차금차금')) return { bg: 'var(--report-tag-charge-bg)', fg: 'var(--report-tag-charge-fg)' };
  if (dbType.includes('다큐상조')) return { bg: 'var(--report-tag-daiku-bg)', fg: 'var(--report-tag-daiku-fg)' };
  if (dbType.includes('메가케어')) return { bg: 'var(--report-tag-megacare-bg)', fg: 'var(--report-tag-megacare-fg)' };
  return { bg: 'rgba(255, 255, 255, 0.08)', fg: 'var(--text-muted)' };
}

/* ── SVG Icons (Figma 기준) ───────────────────────────────── */
/** 트렌드 상승 화살표 — 초록색 (semantic success) — 인라인 유지 */
function TrendUpIcon() {
  return (
    <svg width="12" height="7" viewBox="0 0 12 7" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M1 6L4.5 2.5L7 4.5L11 1" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M8 1H11V4" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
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
  const navigate = useNavigate();
  const [search, setSearch] = useState('');
  const [activeTab, setActiveTab] = useState<FilterTab>('전체');
  const [page] = useState(1);
  const [showGoalModal, setShowGoalModal] = useState(false);
  const [monthFilter, setMonthFilter] = useState<string>(MONTH_OPTIONS[0]);

  const filteredRows = REPORT_ROWS.filter((r) => {
    const matchesSearch =
      search.trim() === '' ||
      r.customerName.includes(search) ||
      r.productName.includes(search);
    return matchesSearch;
  });

  return (
    <div className="fc-page">
      <PlannerTopBar
        breadcrumb={[{ label: '실적 리포트' }]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fc-page-content">
      {/* ── Page header ───────────────────────────────────── */}
      <div className="fc-page-header">
        <div className="fc-page-header__left">
          <h1 className="fcr-page-title">실적 리포트</h1>
          <p className="fcr-page-desc">이번 달 나의 영업 패턴을 분석하고, 더 높은 목표를 향한 전략을 세워보세요.</p>
        </div>
        <div className="fc-page-header__right">
          <button className="fcr-goal-setting-btn" onClick={() => setShowGoalModal(true)}>
            <WriteIcon size={20} />
            목표 설정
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
              <FileCheckIcon size={18} />
              총 12건 진행 중
            </div>
          </div>
        </div>
      </div>

      {/* ── Settlement detail table ───────────────────────── */}
      <div className="fc-table-section">
        {/* Filter card */}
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
              <SearchIcon size={18} />
              <input
                type="text"
                placeholder="고객명, 상품명 검색..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
              />
            </div>

            <div className="fcr-filter-month">
              <FcSelect
                className="fcr-filter-select"
                value={monthFilter}
                onChange={setMonthFilter}
                options={[...MONTH_OPTIONS]}
              />
              <span className="material-symbols-rounded fcr-filter-month-icon">calendar_month</span>
            </div>

            <button className="fcr-excel-btn" type="button">
              <DownloadIcon size={12} />
              엑셀 다운로드
            </button>
          </div>
        </div>

        {/* Table card */}
        <div className="fcr-table-card">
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
