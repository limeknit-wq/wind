import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
type ClaimStatus = '접수 완료' | '추가 서류 필요' | '심사 중' | '지급 완료';

interface ClaimRow {
  id: string;
  customer: string;
  insurer: string;
  accidentType: string;
  amount: number;
  receivedDate: string;
  receivedTime: string;
  status: ClaimStatus;
}

/* ── Data (Figma: 142:5417) ── */
const CLAIM_ROWS: ClaimRow[] = [
  { id: 'CLM-2023-001', customer: '홍길동', insurer: '현대해상',   accidentType: '교통사고',  amount: 2_500_000,  receivedDate: '2025-12-01', receivedTime: '09:30', status: '접수 완료' },
  { id: 'CLM-2023-002', customer: '김철수', insurer: '삼성화재',   accidentType: '질병/상해', amount: 850_000,    receivedDate: '2025-12-01', receivedTime: '09:30', status: '접수 완료' },
  { id: 'CLM-2023-003', customer: '이명회', insurer: 'DB손해보험', accidentType: '화재/재물', amount: 15_000_000, receivedDate: '2025-12-01', receivedTime: '09:30', status: '추가 서류 필요' },
  { id: 'CLM-2023-004', customer: '박민지', insurer: 'KB손해보험', accidentType: '배상책임',  amount: 3_200_000,  receivedDate: '2025-12-01', receivedTime: '09:30', status: '지급 완료' },
  { id: 'CLM-2023-005', customer: '최동훈', insurer: '메리츠화재', accidentType: '교통사고',  amount: 1_100_000,  receivedDate: '2025-12-01', receivedTime: '09:30', status: '지급 완료' },
];

/* ── Stat Cards (순서: 접수완료 → 심사중 → 지급완료 → 추가서류 필요) ── */
interface StatCard {
  label: string;
  value: string;
  delta: string;
  tone: 'green' | 'red' | 'neutral';
  deltaDir: 'up' | 'down';
  icon: string;
}

const STAT_CARDS: StatCard[] = [
  { label: '접수 완료',     value: '142',   delta: '+ 12%', tone: 'green',   deltaDir: 'up',   icon: '/icons/claim/save_regular.svg' },
  { label: '심사 중',       value: '86',    delta: '- 3%',  tone: 'neutral', deltaDir: 'down', icon: '/icons/claim/quarter_circle_dash_regular.svg' },
  { label: '지급 완료',     value: '1,204', delta: '+ 8%',  tone: 'green',   deltaDir: 'up',   icon: '/icons/claim/check_circle_dash_regular.svg' },
  { label: '추가 서류 필요', value: '28',    delta: '5',     tone: 'red',     deltaDir: 'up',   icon: '/icons/claim/file_new_regular.svg' },
];

/* ── Status Badge ── */
function StatusBadge({ status }: { status: ClaimStatus }) {
  const toneClass =
    status === '추가 서류 필요' ? 'fcclm-badge--red'
    : status === '지급 완료'     ? 'fcclm-badge--green'
    : 'fcclm-badge--gray';
  return (
    <span className={`fcclm-badge ${toneClass}`}>
      <span className="fcclm-badge-dot" />
      {status}
    </span>
  );
}

/* ── Main ── */
export default function PlannerClaim() {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');
  const [sort, setSort] = useState('최신순');
  const [statusFilter, setStatusFilter] = useState('계약 상태');
  const [typeFilter, setTypeFilter] = useState('사고 유형');
  const [page, setPage] = useState(1);

  const rows = useMemo(() => {
    const q = query.trim();
    if (!q) return CLAIM_ROWS;
    return CLAIM_ROWS.filter((r) =>
      [r.id, r.customer, r.insurer, r.accidentType].some((v) =>
        v.toLowerCase().includes(q.toLowerCase()),
      ),
    );
  }, [query]);

  function goRequest(id?: string) {
    navigate(id ? `/planner/claim/request?id=${encodeURIComponent(id)}` : '/planner/claim/request');
  }

  return (
    <div className="fcclm-page">
      {/* ── Top Header ── */}
      <div className="fcclm-topheader">
        <div className="fcclm-breadcrumb">
          <span className="fcclm-breadcrumb-item">홈</span>
          <span className="fcclm-breadcrumb-sep">/</span>
          <span className="fcclm-breadcrumb-item">보험 청구</span>
          <span className="fcclm-breadcrumb-sep">/</span>
          <span className="fcclm-breadcrumb-item active">전체 청구 내역</span>
        </div>
        <div className="fcclm-topheader-right">
          <div className="fcclm-search-wrap">
            <span className="material-symbols-rounded fcclm-search-icon">search</span>
            <input
              type="text"
              className="fcclm-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcclm-icon-btn fcclm-cart-btn" aria-label="장바구니">
            <span className="material-symbols-rounded">shopping_cart</span>
            <span className="fcclm-cart-badge">2</span>
          </button>
          <button className="fcclm-icon-btn" aria-label="알림">
            <span className="material-symbols-rounded">notifications_none</span>
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcclm-content">
        {/* Page header */}
        <div className="fcclm-page-header">
          <div>
            <h1 className="fcclm-title">전체 청구 내역</h1>
            <p className="fcclm-subtitle">정확한 서류를 첨부하시면 심사가 빠르게 진행됩니다.</p>
          </div>
          <button className="fcclm-cta" onClick={() => goRequest()}>
            <span className="material-symbols-rounded">add</span>
            신규 보험청구 신청
          </button>
        </div>

        {/* Stat cards */}
        <div className="fcclm-stats">
          {STAT_CARDS.map((s) => (
            <div key={s.label} className="fcclm-stat">
              <img src={s.icon} alt="" className="fcclm-stat-icon" aria-hidden="true" />
              <span className="fcclm-stat-label">{s.label}</span>
              <div className="fcclm-stat-row">
                <span className="fcclm-stat-value">{s.value}</span>
                <span className={`fcclm-stat-delta fcclm-stat-delta--${s.tone}`}>
                  <svg className="fcclm-trend-icon" width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
                    {s.deltaDir === 'up' ? (
                      <path d="M2 12L6 7L9 10L14 4" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
                    ) : (
                      <path d="M2 4L6 9L9 6L14 12" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
                    )}
                  </svg>
                  {s.delta}
                </span>
              </div>
            </div>
          ))}
        </div>

        {/* Toolbar */}
        <div className="fcclm-toolbar">
          <div className="fcclm-toolbar-left">
            <ToolbarSelect value={sort}         options={['최신순', '오래된순', '금액순']}                      onChange={setSort} />
            <ToolbarSelect value={statusFilter} options={['계약 상태', '접수 완료', '심사 중', '지급 완료']} onChange={setStatusFilter} />
            <ToolbarSelect value={typeFilter}   options={['사고 유형', '교통사고', '질병/상해', '화재/재물', '배상책임']} onChange={setTypeFilter} />
          </div>
          <div className="fcclm-toolbar-right">
            <span className="material-symbols-rounded fcclm-toolbar-search-icon">search</span>
            <input
              className="fcclm-toolbar-search"
              placeholder="청구 내역 검색..."
              value={query}
              onChange={(e) => setQuery(e.target.value)}
            />
          </div>
        </div>

        {/* Table */}
        <div className="fcclm-table">
          <div className="fcclm-thead">
            <div className="fcclm-th fcclm-col-id">청구 번호</div>
            <div className="fcclm-th fcclm-col-name">고객명</div>
            <div className="fcclm-th fcclm-col-insurer">보험사</div>
            <div className="fcclm-th fcclm-col-type">사고유형</div>
            <div className="fcclm-th fcclm-col-amount">청구 금액 (원)</div>
            <div className="fcclm-th fcclm-col-date">접수 일시</div>
            <div className="fcclm-th fcclm-col-status">현재 상태</div>
            <div className="fcclm-th fcclm-col-more">관리</div>
          </div>
          {rows.map((r) => (
            <div
              key={r.id}
              className="fcclm-tr"
              role="button"
              tabIndex={0}
              onClick={() => goRequest(r.id)}
              onKeyDown={(e) => {
                if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); goRequest(r.id); }
              }}
            >
              <div className="fcclm-td fcclm-col-id">#{r.id}</div>
              <div className="fcclm-td fcclm-col-name">{r.customer}</div>
              <div className="fcclm-td fcclm-col-insurer">{r.insurer}</div>
              <div className="fcclm-td fcclm-col-type">{r.accidentType}</div>
              <div className="fcclm-td fcclm-col-amount">{r.amount.toLocaleString()}</div>
              <div className="fcclm-td fcclm-col-date">
                <span>{r.receivedDate}</span>
                <span>{r.receivedTime}</span>
              </div>
              <div className="fcclm-td fcclm-col-status">
                <StatusBadge status={r.status} />
              </div>
              <div className="fcclm-td fcclm-col-more">
                <button
                  className="fcclm-more-btn"
                  aria-label="더보기"
                  onClick={(e) => e.stopPropagation()}
                >
                  <span className="material-symbols-rounded">more_vert</span>
                </button>
              </div>
            </div>
          ))}
          <div className="fcclm-pagination">
            <span className="fcclm-pagination-info">전체 128건 중 1 - 5건 표시</span>
            <div className="fcclm-pagination-controls">
              <button className="fcclm-page-btn" aria-label="이전" onClick={() => setPage((p) => Math.max(1, p - 1))}>
                <span className="material-symbols-rounded">chevron_left</span>
              </button>
              {[1, 2, 3].map((n) => (
                <button
                  key={n}
                  className={`fcclm-page-btn${page === n ? ' active' : ''}`}
                  onClick={() => setPage(n)}
                >
                  {n}
                </button>
              ))}
              <button className="fcclm-page-btn" aria-label="다음" onClick={() => setPage((p) => p + 1)}>
                <span className="material-symbols-rounded">chevron_right</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

/* ── Toolbar Select (native select styled as dropdown) ── */
function ToolbarSelect({
  value,
  options,
  onChange,
}: {
  value: string;
  options: string[];
  onChange: (v: string) => void;
}) {
  return (
    <div className="fcclm-select-wrap">
      <select
        className="fcclm-select"
        value={value}
        onChange={(e) => onChange(e.target.value)}
      >
        {options.map((o) => (
          <option key={o} value={o}>{o}</option>
        ))}
      </select>
      <span className="material-symbols-rounded fcclm-select-caret">expand_more</span>
    </div>
  );
}
