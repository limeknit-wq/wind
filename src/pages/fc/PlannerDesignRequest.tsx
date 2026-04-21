/* ── Types ── */
type RequestStatus = '대기 중' | '검토 중' | '완료';
type StatusColor = 'yellow' | 'blue' | 'green';

interface DesignRequest {
  id: number;
  status: RequestStatus;
  customerName: string;
  requestType: string;
  requestDate: string;
  desiredProduct: string;
  assignedPlanner: string;
}

/* ── Static Data ── */
const STATUS_COLOR_MAP: Record<RequestStatus, StatusColor> = {
  '대기 중': 'yellow',
  '검토 중': 'blue',
  '완료': 'green',
};

const STAT_CARDS = [
  { label: '대기 중', count: 3, color: 'yellow' as StatusColor },
  { label: '검토 중', count: 7, color: 'blue' as StatusColor },
  { label: '완료',   count: 24, color: 'green' as StatusColor },
];

const REQUESTS: DesignRequest[] = [
  { id: 1, status: '대기 중', customerName: '이민수', requestType: '신규 설계', requestDate: '2024.05.21', desiredProduct: '종신보험',   assignedPlanner: '미배정' },
  { id: 2, status: '검토 중', customerName: '박지영', requestType: '갱신 설계', requestDate: '2024.05.20', desiredProduct: '자동차보험', assignedPlanner: '김설계사' },
  { id: 3, status: '검토 중', customerName: '최동수', requestType: '추가 설계', requestDate: '2024.05.19', desiredProduct: '건강보험',   assignedPlanner: '이설계사' },
  { id: 4, status: '완료',   customerName: '정수빈', requestType: '신규 설계', requestDate: '2024.05.15', desiredProduct: '연금보험',   assignedPlanner: '박설계사' },
  { id: 5, status: '완료',   customerName: '김철수', requestType: '갱신 설계', requestDate: '2024.05.10', desiredProduct: '화재보험',   assignedPlanner: '최설계사' },
];

/* ── Inline SVG Icons ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  );
}

function BellIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
      <path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}

function FileEditIcon() {
  return (
    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
      <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
    </svg>
  );
}

function EyeIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
      <circle cx="12" cy="12" r="3" />
    </svg>
  );
}

function XIcon() {
  return (
    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="6" x2="6" y2="18" />
      <line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  );
}

/* ── Stat Card ── */
function StatCard({ label, count, color }: { label: string; count: number; color: StatusColor }) {
  return (
    <div className={`fcdr-stat-card fcdr-stat-card--${color}`}>
      <div className="fcdr-stat-label">{label}</div>
      <div className="fcdr-stat-count">
        {count}<span className="fcdr-stat-unit">건</span>
      </div>
    </div>
  );
}

/* ── Row actions ── */
function RowActions({ status }: { status: RequestStatus }) {
  if (status === '대기 중') {
    return (
      <div className="fcdr-actions">
        <button className="fcdr-action-btn fcdr-action-btn--edit">
          <FileEditIcon />
          수정
        </button>
        <button className="fcdr-action-btn fcdr-action-btn--cancel">
          <XIcon />
          취소
        </button>
      </div>
    );
  }
  return (
    <button className="fcdr-action-btn fcdr-action-btn--view">
      <EyeIcon />
      보기
    </button>
  );
}

/* ── Main Component ── */
export default function PlannerDesignRequest() {

  return (
    <div className="fcdr-page">
      {/* ── Top Header ── */}
      <div className="fcdr-topheader">
        <div className="fcdr-breadcrumb">
          <span className="fcdr-breadcrumb-home">홈</span>
          <span className="fcdr-breadcrumb-sep">/</span>
          <span className="fcdr-breadcrumb-current">설계요청</span>
        </div>
        <div className="fcdr-topheader-right">
          <div className="fcdr-search-wrap">
            <span className="fcdr-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcdr-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcdr-icon-btn" aria-label="알림">
            <BellIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcdr-content">
        {/* Page Header */}
        <div className="fcdr-page-header">
          <div className="fcdr-page-header-left">
            <h1 className="fcdr-title">설계 요청</h1>
            <p className="fcdr-subtitle">
              고객에게 맞는 최적의 보험 설계를 요청하고 관리하세요.
            </p>
          </div>
          <button className="fcdr-primary-btn">
            <span className="fcdr-primary-btn-plus">+</span>
            신규 설계 요청
          </button>
        </div>

        {/* Stats Row */}
        <div className="fcdr-stats-row">
          {STAT_CARDS.map((s) => (
            <StatCard key={s.label} label={s.label} count={s.count} color={s.color} />
          ))}
        </div>

        {/* Request List Table */}
        <div className="fcdr-table-section">
          <div className="fcdr-table-wrap">
            <table className="fcdr-table">
              <thead>
                <tr>
                  <th className="fcdr-th fcdr-th--status">상태</th>
                  <th className="fcdr-th fcdr-th--name">고객명</th>
                  <th className="fcdr-th fcdr-th--type">요청 유형</th>
                  <th className="fcdr-th fcdr-th--date">요청일</th>
                  <th className="fcdr-th fcdr-th--product">희망 상품</th>
                  <th className="fcdr-th fcdr-th--planner">담당 설계사</th>
                  <th className="fcdr-th fcdr-th--manage">관리</th>
                </tr>
              </thead>
              <tbody>
                {REQUESTS.map((req) => (
                  <tr
                    key={req.id}
                    className="fcdr-tr"
                  >
                    <td className="fcdr-td fcdr-td--status">
                      <span className={`fcdr-status-badge fcdr-status-badge--${STATUS_COLOR_MAP[req.status]}`}>
                        {req.status}
                      </span>
                    </td>
                    <td className="fcdr-td fcdr-td--name">
                      <div className="fcdr-customer-cell">
                        <div className="fcdr-customer-avatar">
                          {req.customerName[0]}
                        </div>
                        <span>{req.customerName}</span>
                      </div>
                    </td>
                    <td className="fcdr-td fcdr-td--type">{req.requestType}</td>
                    <td className="fcdr-td fcdr-td--date">{req.requestDate}</td>
                    <td className="fcdr-td fcdr-td--product">{req.desiredProduct}</td>
                    <td className="fcdr-td fcdr-td--planner">
                      <span className={req.assignedPlanner === '미배정' ? 'fcdr-unassigned' : ''}>
                        {req.assignedPlanner}
                      </span>
                    </td>
                    <td className="fcdr-td fcdr-td--manage" onClick={(e) => e.stopPropagation()}>
                      <RowActions status={req.status} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
