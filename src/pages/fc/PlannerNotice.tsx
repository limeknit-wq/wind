import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronLeftIcon,
  ChevronRightIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, PlannerPageHeader, FcSelect } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import type { PlannerNoticeListItem } from '../../types';

const TABS = ['전체', '공지사항', '보도자료', '영업자료', '이벤트'] as const;
type Tab = (typeof TABS)[number];

const PAGE_SIZE = 10;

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
  const { user } = useAuth();
  const isAdmin = user?.authority === 'FC_ADMIN';
  const [activeTab, setActiveTab] = useState<Tab>('전체');
  const [currentPage, setCurrentPage] = useState(1);

  // 입력 중 상태 (검색 버튼/Enter 누르기 전)
  const [searchField, setSearchField] = useState('제목+내용');
  const [searchKeyword, setSearchKeyword] = useState('');

  // 실제 API에 적용된 검색 조건
  const [appliedField, setAppliedField] = useState('제목+내용');
  const [appliedKeyword, setAppliedKeyword] = useState('');

  // 서버 응답
  const [rows, setRows] = useState<PlannerNoticeListItem[]>([]);
  const [totalPages, setTotalPages] = useState(1);
  const [isLoading, setIsLoading] = useState(false);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    plannerApi.notice.getList({
      category: activeTab,                  // '전체'는 백엔드에서 자동 무시
      searchField: appliedField,
      keyword: appliedKeyword,
      page: currentPage - 1,                // 1-based UI → 0-based 백엔드
      size: PAGE_SIZE,
    })
      .then((res) => {
        if (cancelled) return;
        setRows(res.data.content);
        setTotalPages(Math.max(1, res.data.totalPages));
      })
      .catch((err) => {
        if (cancelled) return;
        console.error('공지 목록 조회 실패', err);
        setRows([]);
        setTotalPages(1);
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => { cancelled = true; };
  }, [activeTab, appliedField, appliedKeyword, currentPage]);

  const handleSearch = () => {
    setAppliedField(searchField);
    setAppliedKeyword(searchKeyword.trim());
    setCurrentPage(1);
  };

  const paginationPages = getPaginationPages(currentPage, totalPages);

  return (
    <div className="fcn-page">
      {/* ── Chatbot FAB ── */}
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <PlannerTopBar
        breadcrumb={[
          { label: '주요 소식 & 공지사항', onClick: () => navigate('/planner/notice') },
          { label: '공지사항' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Content ── */}
      <div className="fcn-content">
        <PlannerPageHeader
          title="공지사항"
          subtitle="회사의 공지사항과 안내사항을 한눈에 확인하세요."
          rightAction={
            isAdmin ? (
              <button
                className="fcn-register-btn"
                onClick={() => navigate('/planner/notice/write')}
              >
                <span className="fcn-register-btn-plus">+</span>
                공지사항 쓰기
              </button>
            ) : undefined
          }
        />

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
              <FcSelect
                className="fcn-tab-search-select-wrap"
                value={searchField}
                onChange={setSearchField}
                options={['제목+내용']}
                width={140}
              />
              <div className="fcn-tab-search-input-wrap">
                <input
                  type="text"
                  className="fcn-tab-search-input"
                  placeholder="검색어를 입력하세요."
                  value={searchKeyword}
                  onChange={(e) => setSearchKeyword(e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') handleSearch(); }}
                />
              </div>
              <button className="fcn-tab-search-btn" aria-label="검색" onClick={handleSearch}>
                <span
                  className="fcn-tab-search-btn-icon"
                  style={{ WebkitMaskImage: 'url(/header/search_button.svg)', maskImage: 'url(/header/search_button.svg)' }}
                />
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
                {isLoading && rows.length === 0 ? (
                  <tr>
                    <td colSpan={7} className="fcn-td" style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
                      불러오는 중...
                    </td>
                  </tr>
                ) : rows.length === 0 ? (
                  <tr>
                    <td colSpan={7} className="fcn-td" style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
                      게시된 공지가 없습니다.
                    </td>
                  </tr>
                ) : (
                  rows.map((row) => (
                    <tr key={row.id} className={`fcn-tr${row.badge ? ' fcn-tr--pinned' : ''}`} onClick={() => navigate(`/planner/notice/${row.id}`)}>
                      <td className="fcn-td fcn-td--no">
                        {row.badge === 'urgent' ? (
                          <span className="fcn-row-badge fcn-row-badge--urgent">중요</span>
                        ) : row.badge === 'system' ? (
                          <span className="fcn-row-badge fcn-row-badge--system">점검</span>
                        ) : (
                          row.id
                        )}
                      </td>
                      <td className="fcn-td fcn-td--cat">
                        <span className={`pd-news-tag pd-news-tag--${
                          row.category === '공지사항' ? 'notice'
                          : row.category === '보도자료' ? 'news'
                          : row.category === '영업자료' ? 'edu'
                          : row.category === '이벤트' ? 'event'
                          : 'soft'
                        }`}>
                          {row.category}
                        </span>
                      </td>
                      <td className={`fcn-td fcn-td--title${row.badge ? ' fcn-td--title-bold' : ''}`}>
                        {row.title}
                        {row.isNew && <span className="fcn-new-badge">N</span>}
                      </td>
                      <td className="fcn-td fcn-td--file">
                        {row.hasFile && <img src="/header/file_download.svg" alt="파일" width={24} height={24} />}
                      </td>
                      <td className="fcn-td fcn-td--author">{row.author}</td>
                      <td className="fcn-td fcn-td--date">{row.date}</td>
                      <td className="fcn-td fcn-td--views">{row.views.toLocaleString()}</td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          {totalPages > 1 && (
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
          )}
        </div>
      </div>
    </div>
  );
}
