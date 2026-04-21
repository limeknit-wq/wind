import { useState } from 'react';

/* ── Types ── */
interface NoticeItem {
  id: number;
  category: string;
  categoryColor: 'red' | 'blue' | 'green' | 'gray';
  title: string;
  author: string;
  date: string;
  views: number;
}

interface PinnedItem {
  variant: 'urgent' | 'system';
  badgeLabel: string;
  title: string;
  body: string;
  author: string;
  date: string;
  views: number;
}

/* ── Static Data ── */
const PINNED_ITEMS: PinnedItem[] = [
  {
    variant: 'urgent',
    badgeLabel: '긴급 공지',
    title: '2024년 2분기 자동차 보험 약관 핵심 변경사항 안내',
    body: '오는 6월 1일부터 적용되는 자동차 보험 약관 개정 사항을 안내드립니다. 대물 배상 한도 증액 및 특약 사항 변경 건에 대해 필히 숙지하시기 바랍니다.',
    author: '준법감시팀',
    date: '2024.05.21',
    views: 2451,
  },
  {
    variant: 'system',
    badgeLabel: '시스템 점검',
    title: '주말 정기 서버 점검 안내 (5/25 00:00 ~ 06:00)',
    body: '점검 시간 동안 모든 서비스가 일시적으로 중단될 예정입니다. 서비스 이용에 불편을 드려 죄송합니다.',
    author: 'IT인프라팀',
    date: '2024.05.20',
    views: 1184,
  },
];

const NOTICE_ROWS: NoticeItem[] = [
  { id: 1, category: '일반공지', categoryColor: 'gray',  title: '2024년 상반기 우수 설계사 시상식 개최 안내',                    author: '인사팀',     date: '2024.05.19', views: 932  },
  { id: 2, category: '긴급공지', categoryColor: 'red',   title: '실손보험 4세대 전환 안내 및 고객 응대 매뉴얼 배포',           author: '준법감시팀', date: '2024.05.17', views: 3210 },
  { id: 3, category: '시스템',   categoryColor: 'blue',  title: '모바일 앱 v3.2.1 업데이트 안내 — 계약 조회 기능 개선',       author: 'IT인프라팀', date: '2024.05.15', views: 876  },
  { id: 4, category: '일반공지', categoryColor: 'gray',  title: '6월 정기 교육 일정 및 참석 신청 방법 안내',                   author: '교육지원팀', date: '2024.05.14', views: 1540 },
  { id: 5, category: '일반공지', categoryColor: 'green', title: '고객 감사 이벤트 당첨자 발표 및 경품 발송 일정 공지',         author: '마케팅팀',   date: '2024.05.12', views: 2108 },
];

const TABS = ['전체', '긴급공지', '시스템', '일반공지'] as const;
type Tab = (typeof TABS)[number];

/* ── Sub-components ── */
function EyeIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
      <circle cx="12" cy="12" r="3" />
    </svg>
  );
}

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

/* ── Main Component ── */
export default function PlannerNotice() {
  const [activeTab, setActiveTab] = useState<Tab>('전체');
  const [currentPage, setCurrentPage] = useState(1);
  const totalPages = 4;

  const filteredRows =
    activeTab === '전체'
      ? NOTICE_ROWS
      : NOTICE_ROWS.filter((r) => r.category === activeTab);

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
            <span className="fcn-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcn-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcn-icon-btn" aria-label="알림">
            <BellIcon />
          </button>
          <button className="fcn-icon-btn" aria-label="다크모드">
            <MoonIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcn-content">
        {/* Header section */}
        <div className="fcn-page-header">
          <div className="fcn-page-header-left">
            <h1 className="fcn-title">주요 소식 &amp; 공지</h1>
            <p className="fcn-subtitle">
              회사의 주요 정책 변경사항과 업계 뉴스를 실시간으로 확인하세요.
            </p>
          </div>
          <button className="fcn-register-btn">
            <span className="fcn-register-btn-plus">+</span>
            공지 등록 요청
          </button>
        </div>

        {/* ── Featured Pinned Cards ── */}
        <div className="fcn-pinned-grid">
          {/* Card 1 — Urgent */}
          <div className="fcn-pinned-card fcn-pinned-card--urgent">
            <div className="fcn-pinned-badge fcn-pinned-badge--urgent">
              <span className="fcn-badge-dot fcn-badge-dot--red" />
              긴급 공지
            </div>
            <h2 className="fcn-pinned-title">{PINNED_ITEMS[0].title}</h2>
            <p className="fcn-pinned-body">{PINNED_ITEMS[0].body}</p>
            <div className="fcn-pinned-meta">
              <span className="fcn-meta-author">{PINNED_ITEMS[0].author}</span>
              <span className="fcn-meta-dot" />
              <span className="fcn-meta-date">{PINNED_ITEMS[0].date}</span>
              <span className="fcn-meta-spacer" />
              <span className="fcn-meta-views">
                <EyeIcon />
                {PINNED_ITEMS[0].views.toLocaleString()}
              </span>
            </div>
          </div>

          {/* Card 2 — System */}
          <div className="fcn-pinned-card fcn-pinned-card--system">
            <div className="fcn-pinned-badge fcn-pinned-badge--system">
              시스템 점검
            </div>
            <h2 className="fcn-pinned-title">{PINNED_ITEMS[1].title}</h2>
            <p className="fcn-pinned-body">{PINNED_ITEMS[1].body}</p>
            <div className="fcn-pinned-meta">
              <span className="fcn-meta-author">{PINNED_ITEMS[1].author}</span>
              <span className="fcn-meta-dot" />
              <span className="fcn-meta-date">{PINNED_ITEMS[1].date}</span>
              <span className="fcn-meta-spacer" />
              <span className="fcn-meta-views">
                <EyeIcon />
                {PINNED_ITEMS[1].views.toLocaleString()}
              </span>
            </div>
          </div>
        </div>

        {/* ── Notice List Section ── */}
        <div className="fcn-list-section">
          {/* Tab bar */}
          <div className="fcn-tab-bar">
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

          {/* Table */}
          <div className="fcn-table-wrap">
            <table className="fcn-table">
              <thead>
                <tr>
                  <th className="fcn-th fcn-th--no">NO.</th>
                  <th className="fcn-th fcn-th--cat">카테고리</th>
                  <th className="fcn-th fcn-th--title">제목</th>
                  <th className="fcn-th fcn-th--author">작성자</th>
                  <th className="fcn-th fcn-th--date">등록일</th>
                  <th className="fcn-th fcn-th--views">조회수</th>
                </tr>
              </thead>
              <tbody>
                {filteredRows.map((row) => (
                  <tr key={row.id} className="fcn-tr">
                    <td className="fcn-td fcn-td--no">{row.id}</td>
                    <td className="fcn-td fcn-td--cat">
                      <span className={`fcn-cat-badge fcn-cat-badge--${row.categoryColor}`}>
                        {row.category}
                      </span>
                    </td>
                    <td className="fcn-td fcn-td--title">{row.title}</td>
                    <td className="fcn-td fcn-td--author">{row.author}</td>
                    <td className="fcn-td fcn-td--date">{row.date}</td>
                    <td className="fcn-td fcn-td--views">
                      <span className="fcn-views-cell">
                        <EyeIcon />
                        {row.views.toLocaleString()}
                      </span>
                    </td>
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
            {Array.from({ length: totalPages }, (_, i) => i + 1).map((page) => (
              <button
                key={page}
                className={`fcn-page-btn${currentPage === page ? ' fcn-page-btn--active' : ''}`}
                onClick={() => setCurrentPage(page)}
              >
                {page}
              </button>
            ))}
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
