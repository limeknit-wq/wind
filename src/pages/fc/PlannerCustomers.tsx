import { useState } from 'react';

/* ── Types ── */
interface Customer {
  id: number;
  status: 'active' | 'inactive';
  name: string;
  registeredAt: string;
  phone: string;
  address: string;
  dbType: string;
  manager: string;
  consultDate: string;
}

/* ── Static Data ── */
const CUSTOMERS: Customer[] = [
  { id: 1, status: 'active', name: '윤지혜', registeredAt: '2025-12-01 11:43', phone: '010-6678-2608', address: '경기 의정부시 호암로 256 신일유토빌 113동 102호', dbType: '지문적성', manager: '양예지', consultDate: '2025-12-01 11:43' },
  { id: 2, status: 'active', name: '박준서', registeredAt: '2025-11-28 09:15', phone: '010-3421-8897', address: '서울 강남구 테헤란로 152 (역삼동)', dbType: '암보험', manager: '김민재', consultDate: '2025-11-30 14:00' },
  { id: 3, status: 'active', name: '이소연', registeredAt: '2025-11-25 16:32', phone: '010-9812-3305', address: '인천 남동구 구월동 1234 (구월아이파크)', dbType: '운전자보험', manager: '양예지', consultDate: '2025-11-27 10:30' },
  { id: 4, status: 'active', name: '최도현', registeredAt: '2025-11-20 13:22', phone: '010-5523-7741', address: '부산 해운대구 센텀중앙로 55 (우동)', dbType: '종신보험', manager: '이지훈', consultDate: '2025-11-22 15:00' },
  { id: 5, status: 'active', name: '한수진', registeredAt: '2025-11-18 11:05', phone: '010-2234-6690', address: '대전 유성구 대학로 99 (궁동)', dbType: '지문적성', manager: '김민재', consultDate: '2025-11-20 09:00' },
];

const FILTER_CHIPS = ['전체 고객', '정상 계약', '보상 진행 중', '수납 대기'] as const;
type FilterChip = (typeof FILTER_CHIPS)[number];

const TOTAL_COUNT = 1248;

/* ── Sub-components ── */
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

function MoonIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </svg>
  );
}

function ChevronDownIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="6 9 12 15 18 9" />
    </svg>
  );
}

function ChevronLeftIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="15 18 9 12 15 6" />
    </svg>
  );
}

function ChevronRightIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="9 18 15 12 9 6" />
    </svg>
  );
}

function DownloadIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
      <polyline points="7 10 12 15 17 10" />
      <line x1="12" y1="15" x2="12" y2="3" />
    </svg>
  );
}

function UploadIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
      <polyline points="17 8 12 3 7 8" />
      <line x1="12" y1="3" x2="12" y2="15" />
    </svg>
  );
}

/* ── Main Component ── */
export default function PlannerCustomers() {
  const [activeChip, setActiveChip] = useState<FilterChip>('전체 고객');
  const [searchValue, setSearchValue] = useState('');
  const [currentPage, setCurrentPage] = useState(1);
  const totalPages = 12;

  const displayedPages = [1, 2, 3, null, totalPages] as (number | null)[];

  return (
    <div className="fcc-page">
      {/* ── Chatbot FAB ── */}
      <button className="fcc-chatbot-fab" aria-label="챗봇 열기">
        <img src="/customers/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <div className="fcc-topheader">
        <div className="fcc-breadcrumb">
          <span className="fcc-breadcrumb-home">홈</span>
          <span className="fcc-breadcrumb-sep">/</span>
          <span className="fcc-breadcrumb-current">고객 관리</span>
        </div>
        <div className="fcc-topheader-right">
          <div className="fcc-search-wrap">
            <span className="fcc-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcc-icon-btn" aria-label="알림">
            <BellIcon />
          </button>
          <button className="fcc-icon-btn" aria-label="다크모드">
            <MoonIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcc-content">
        {/* Page header */}
        <div className="fcc-page-header">
          <div className="fcc-page-header-left">
            <h1 className="fcc-title">고객 관리</h1>
            <p className="fcc-subtitle">
              모든 고객의 계약 현황과 생애주기 이벤트를 한 곳에서 조회하고 관리하세요.
            </p>
          </div>
          <button className="fcc-register-btn">
            <span className="fcc-register-btn-plus">+</span>
            고객 등록
          </button>
        </div>

        {/* ── Filter / Search bar ── */}
        <div className="fcc-filter-bar">
          <div className="fcc-filter-top">
            <div className="fcc-filter-search-wrap">
              <span className="fcc-filter-search-icon"><SearchIcon /></span>
              <input
                type="text"
                className="fcc-filter-search-input"
                placeholder="이름, 증권번호, 전화번호 검색..."
                value={searchValue}
                onChange={(e) => setSearchValue(e.target.value)}
              />
            </div>
            <div className="fcc-filter-actions">
              <button className="fcc-excel-btn fcc-excel-btn--download">
                <DownloadIcon />
                엑셀 다운로드
              </button>
              <button className="fcc-excel-btn fcc-excel-btn--upload">
                <UploadIcon />
                엑셀 업로드
              </button>
            </div>
          </div>
          <div className="fcc-filter-bottom">
            <div className="fcc-chips">
              {FILTER_CHIPS.map((chip) => (
                <button
                  key={chip}
                  className={`fcc-chip${activeChip === chip ? ' fcc-chip--active' : ''}`}
                  onClick={() => setActiveChip(chip)}
                >
                  {chip}
                </button>
              ))}
            </div>
            <div className="fcc-dropdowns">
              <button className="fcc-dropdown">
                계약 상태
                <ChevronDownIcon />
              </button>
              <button className="fcc-dropdown">
                담당자 선택
                <ChevronDownIcon />
              </button>
            </div>
          </div>
        </div>

        {/* ── Table ── */}
        <div className="fcc-table-wrap">
          <table className="fcc-table">
            <thead>
              <tr>
                <th className="fcc-th">상태</th>
                <th className="fcc-th">고객명</th>
                <th className="fcc-th">등록일</th>
                <th className="fcc-th">연락처</th>
                <th className="fcc-th fcc-th--wide">주소</th>
                <th className="fcc-th">DB 유형</th>
                <th className="fcc-th">진행(대)</th>
                <th className="fcc-th">진행(소)</th>
                <th className="fcc-th">담당자</th>
                <th className="fcc-th">상담일</th>
                <th className="fcc-th">관리</th>
              </tr>
            </thead>
            <tbody>
              {CUSTOMERS.map((customer) => (
                <tr key={customer.id} className="fcc-tr">
                  <td className="fcc-td">
                    <div className="fcc-status-icons">
                      <span className="material-symbols-rounded fcc-status-star">star</span>
                      <span className="material-symbols-rounded fcc-status-check">check_circle</span>
                    </div>
                  </td>
                  <td className="fcc-td fcc-td--name">{customer.name}</td>
                  <td className="fcc-td fcc-td--mono">{customer.registeredAt}</td>
                  <td className="fcc-td fcc-td--mono">{customer.phone}</td>
                  <td className="fcc-td fcc-td--address" title={customer.address}>
                    {customer.address}
                  </td>
                  <td className="fcc-td">
                    <span className="fcc-db-badge">{customer.dbType}</span>
                  </td>
                  <td className="fcc-td fcc-td--center">—</td>
                  <td className="fcc-td fcc-td--center">—</td>
                  <td className="fcc-td">{customer.manager}</td>
                  <td className="fcc-td fcc-td--mono">{customer.consultDate}</td>
                  <td className="fcc-td fcc-td--center">
                    <button className="fcc-delete-btn" aria-label="삭제">
                      <span className="material-symbols-rounded">delete</span>
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {/* Table footer */}
          <div className="fcc-table-footer">
            <span className="fcc-total-label">
              전체 <strong>{TOTAL_COUNT.toLocaleString()}명</strong>의 고객 중{' '}
              <strong>1 - {CUSTOMERS.length}명</strong> 표시
            </span>
            <div className="fcc-pagination">
              <button
                className="fcc-page-btn fcc-page-btn--nav"
                onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                disabled={currentPage === 1}
              >
                <ChevronLeftIcon />
              </button>
              {displayedPages.map((page, idx) =>
                page === null ? (
                  <span key={`ellipsis-${idx}`} className="fcc-page-ellipsis">
                    ...
                  </span>
                ) : (
                  <button
                    key={page}
                    className={`fcc-page-btn${currentPage === page ? ' fcc-page-btn--active' : ''}`}
                    onClick={() => setCurrentPage(page)}
                  >
                    {page}
                  </button>
                )
              )}
              <button
                className="fcc-page-btn fcc-page-btn--nav"
                onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                disabled={currentPage === totalPages}
              >
                <ChevronRightIcon />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
