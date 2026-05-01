import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
interface NoticeItem {
  id: number;
  displayNo?: number;
  badge?: 'urgent' | 'system';
  category: string;
  title: string;
  author: string;
  date: string;
  views: number;
  hasFile?: boolean;
  isNew?: boolean;
}

/* ── Static Data ── */
const NOTICE_ROWS: NoticeItem[] = [
  { id: 1, badge: 'urgent', category: '공지사항', title: '2024년 2분기 자동차 보험 약관 핵심 변경사항 안내', author: '영업지원팀', date: '2025-12-01', views: 2451, hasFile: true, isNew: true },
  { id: 2, badge: 'system', category: '공지사항', title: '주말 정기 서버 점검 안내 (5/25 00:00 ~ 06:00)',   author: 'IT지원팀',  date: '2025-12-01', views: 1102, isNew: true },
  { id: 3, displayNo: 24, category: '영업자료', title: '3월 우수 설계사 판매 노하우 공유 및 인터뷰 자료',           author: '영업지원팀', date: '2025-12-01', views: 1102, hasFile: false, isNew: true },
  { id: 4, displayNo: 23, category: '이벤트',   title: '가정의 달 맞이 고객 감사 이벤트 당첨자 발표',               author: '마케팅팀',   date: '2025-12-01', views: 431, hasFile: true },
  { id: 5, displayNo: 22, category: '공지사항', title: 'IMS Korea, 3년 연속 고객 만족도 1위 선정 쾌거',             author: '정보보안팀', date: '2025-12-01', views: 993, hasFile: true },
  { id: 6, displayNo: 21, category: '보도자료', title: '3월 우수 설계사 판매 노하우 공유 및 인터뷰 자료',           author: '홍보팀',     date: '2025-12-01', views: 124 },
  { id: 7, displayNo: 20, category: '영업자료', title: '신규 암보험 상품 \'든든한 100세\' 상품 설명서 및 FAQ',       author: '상품개발팀', date: '2025-12-01', views: 1152, hasFile: false },
];

const TABS = ['전체', '공지사항', '보도자료', '영업자료', '이벤트'] as const;
type Tab = (typeof TABS)[number];

/* ── Sub-components (Icons) ── */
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

function CartIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z" />
      <line x1="3" y1="6" x2="21" y2="6" />
      <path d="M16 10a4 4 0 0 1-8 0" />
    </svg>
  );
}

function PenIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z" />
    </svg>
  );
}

function FileDocIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="#b2b5bd">
      <path fillRule="evenodd" clipRule="evenodd" d="M14 2H6C4.9 2 4 2.9 4 4V20C4 21.1 4.9 22 6 22H18C19.1 22 20 21.1 20 20V8L14 2ZM12 17L8 13H10.5V10H13.5V13H16L12 17Z" />
      <path d="M14 2V7C14 7.55 14.45 8 15 8H20L14 2Z" fillOpacity="0.6" />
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

/* ── Pagination Helper ── */
function getPaginationPages(current: number, total: number): (number | '...')[] {
  if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
  const pages: (number | '...')[] = [];
  if (current <= 3) {
    pages.push(1, 2, 3, '...', total);
  } else if (current >= total - 2) {
    pages.push(1, '...', total - 2, total - 1, total);
  } else {
    pages.push(1, '...', current, '...', total);
  }
  return pages;
}

/* ── Main Component ── */
export default function PlannerNotice() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState<Tab>('전체');
  const [currentPage, setCurrentPage] = useState(1);
  const [searchField, setSearchField] = useState('제목');
  const [searchKeyword, setSearchKeyword] = useState('');
  const totalPages = 5;

  const filteredRows = NOTICE_ROWS.filter((r) => {
    const matchTab = activeTab === '전체' || r.category === activeTab;
    const matchSearch = searchKeyword.trim() === '' || (
      searchField === '제목' ? r.title.includes(searchKeyword) :
      searchField === '작성자' ? r.author.includes(searchKeyword) :
      r.title.includes(searchKeyword) || r.author.includes(searchKeyword)
    );
    return matchTab && matchSearch;
  });

  const paginationPages = getPaginationPages(currentPage, totalPages);

  return (
    <div className="fcn-page">
      {/* ── Chatbot FAB ── */}
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <div className="fcn-topheader">
        <div className="fcn-breadcrumb">
          <span className="fcn-breadcrumb-home">홈</span>
          <span className="fcn-breadcrumb-sep">/</span>
          <span className="fcn-breadcrumb-current">주요 소식 &amp; 공지</span>
        </div>
        <div className="fcn-topheader-right">
          <div className="fcn-search-wrap">
            <input
              type="text"
              className="fcn-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
            <span className="fcn-search-icon"><SearchIcon /></span>
          </div>
          <button className="fcn-icon-btn fcn-icon-btn--badge" aria-label="장바구니" onClick={() => navigate('/planner/cart')}>
            <CartIcon />
            <span className="fcn-header-badge">2</span>
          </button>
          <button className="fcn-icon-btn" aria-label="알림" onClick={() => navigate('/planner/notice')}>
            <BellIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcn-content">
        {/* Header section */}
        <div className="fcn-page-header">
          <div className="fcn-page-header-left">
            <h1 className="fcn-title">주요 소식 &amp; 공지사항</h1>
            <p className="fcn-subtitle">
              회사의 주요 정책 변경사항과 업계 뉴스를 실시간으로 확인하세요.
            </p>
          </div>
          <button className="fcn-register-btn" onClick={() => navigate('/planner/notice/write')}>
            <PenIcon />
            공지 등록 요청
          </button>
        </div>

        {/* ── Notice List Section ── */}
        <div className="fcn-list-section">
          {/* Tab bar */}
          <div className="fcn-tab-bar">
            <div className="fcn-tab-group">
              {TABS.map((tab) => (
                <button
                  key={tab}
                  className={`fcn-tab${activeTab === tab ? ' fcn-tab--active' : ''}`}
                  onClick={() => {
                    setActiveTab(tab);
                    setCurrentPage(1);
                  }}
                >
                  {tab}
                </button>
              ))}
            </div>
            <div className="fcn-tab-search">
              <select
                className="fcn-tab-search-select"
                value={searchField}
                onChange={(e) => setSearchField(e.target.value)}
              >
                <option value="제목">제목</option>
                <option value="작성자">작성자</option>
                <option value="전체">전체</option>
              </select>
              <div className="fcn-tab-search-input-wrap">
                <input
                  type="text"
                  className="fcn-tab-search-input"
                  placeholder="검색어를 입력하세요."
                  value={searchKeyword}
                  onChange={(e) => setSearchKeyword(e.target.value)}
                />
              </div>
              <button className="fcn-tab-search-btn" aria-label="검색">
                <SearchIcon />
              </button>
            </div>
          </div>

          {/* Table */}
          <div className="fcn-table-wrap">
            <table className="fcn-table">
              <thead>
                <tr>
                  <th className="fcn-th fcn-th--no">NO.</th>
                  <th className="fcn-th fcn-th--cat">분류</th>
                  <th className="fcn-th fcn-th--title">제목</th>
                  <th className="fcn-th fcn-th--file">파일</th>
                  <th className="fcn-th fcn-th--author">작성자/부서</th>
                  <th className="fcn-th fcn-th--date">작성일</th>
                  <th className="fcn-th fcn-th--views">조회수</th>
                </tr>
              </thead>
              <tbody>
                {filteredRows.map((row) => (
                  <tr key={row.id} className={`fcn-tr${row.badge ? ' fcn-tr--pinned' : ''}`} onClick={() => navigate(`/planner/notice/${row.id}`)}>
                    <td className="fcn-td fcn-td--no">
                      {row.badge === 'urgent' ? (
                        <span className="fcn-row-badge fcn-row-badge--urgent">중요</span>
                      ) : row.badge === 'system' ? (
                        <span className="fcn-row-badge fcn-row-badge--system">점검</span>
                      ) : (
                        row.displayNo ?? row.id
                      )}
                    </td>
                    <td className="fcn-td fcn-td--cat">{row.category}</td>
                    <td className={`fcn-td fcn-td--title${row.badge ? ' fcn-td--title-bold' : ''}`}>
                      {row.title}
                      {row.isNew && <span className="fcn-new-badge">N</span>}
                    </td>
                    <td className="fcn-td fcn-td--file">
                      {row.hasFile && <FileDocIcon />}
                    </td>
                    <td className="fcn-td fcn-td--author">{row.author}</td>
                    <td className="fcn-td fcn-td--date">{row.date}</td>
                    <td className="fcn-td fcn-td--views">{row.views.toLocaleString()}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          <div className="fcn-pagination">
            <button
              className="fcn-page-btn fcn-page-btn--nav"
              onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
              disabled={currentPage === 1}
            >
              <ChevronLeftIcon />
            </button>
            {paginationPages.map((page, idx) =>
              page === '...' ? (
                <span key={`dots-${idx}`} className="fcn-page-btn fcn-page-dots">...</span>
              ) : (
                <button
                  key={page}
                  className={`fcn-page-btn${currentPage === page ? ' fcn-page-btn--active' : ''}`}
                  onClick={() => setCurrentPage(page)}
                >
                  {page}
                </button>
              )
            )}
            <button
              className="fcn-page-btn fcn-page-btn--nav"
              onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
              disabled={currentPage === totalPages}
            >
              <ChevronRightIcon />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
