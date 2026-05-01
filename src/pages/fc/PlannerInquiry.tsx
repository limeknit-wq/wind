import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
interface InquiryItem {
  id: number;
  displayNo: number;
  category: string;
  title: string;
  hasLock?: boolean;
  replyCount?: number;
  thumbnail?: string;
  author: string;
  status: '답변대기' | '답변완료';
  date: string;
}

/* ── Static Data ── */
const INQUIRY_ROWS: InquiryItem[] = [
  { id: 1, displayNo: 26, category: '서비스', title: '플랫폼 이용 방법 및 파트너 등급 산정 기준 문의', author: '사이****', status: '답변대기', date: '2025-12-01' },
  { id: 2, displayNo: 25, category: '서비스', title: '앱 알림 설정했는데 푸시가 오지 않습니다.', thumbnail: '/images/inquiry-thumb-1.png', author: '든든****', status: '답변대기', date: '2025-11-21' },
  { id: 3, displayNo: 24, category: '계정관리', title: '비밀번호 찾기 시 본인인증 문자가 발송되지 않아요.', replyCount: 1, author: '데이터****', status: '답변완료', date: '2025-11-13' },
  { id: 4, displayNo: 23, category: 'DB', title: '특정 지역(수도권) 외에 지방 DB 필터링 기능이 있나요?', replyCount: 1, author: '전국****', status: '답변완료', date: '2025-10-06' },
  { id: 5, displayNo: 22, category: '주문/결제', title: '법인 카드 결제 시 세금계산서 발행 프로세스 문의', replyCount: 1, author: '에이****', status: '답변완료', date: '2025-09-07' },
  { id: 6, displayNo: 21, category: '기타', title: '사이트 내 오타 및 UI 레이아웃 깨짐 현상 제보', hasLock: true, replyCount: 1, thumbnail: '/images/inquiry-thumb-2.png', author: '꼼꼼****', status: '답변완료', date: '2025-08-11' },
  { id: 7, displayNo: 20, category: 'DB', title: '어제 수령한 실손보험 DB 중 중복 데이터 건 확인...', hasLock: true, replyCount: 1, thumbnail: '/images/inquiry-thumb-3.png', author: '비즈****', status: '답변완료', date: '2025-07-01' },
];

const TABS = ['전체', '서비스', '계정 관리', 'DB', '주문/결제', '기타'] as const;
type Tab = (typeof TABS)[number];

const INQUIRY_CATEGORIES = ['서비스', '계정 관리', 'DB', '주문/결제', '기타'] as const;

/* ── Icon Components ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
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

function BellIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
      <path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}

function PenIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 20h9" />
      <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z" />
    </svg>
  );
}

function LockIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" style={{ color: '#8b8fa3', flexShrink: 0 }}>
      <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
      <path d="M7 11V7a5 5 0 0 1 10 0v4" />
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

function CloseIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  );
}

function ImageIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">
      <rect x="3" y="3" width="18" height="18" rx="2" ry="2" />
      <circle cx="8.5" cy="8.5" r="1.5" />
      <polyline points="21 15 16 10 5 21" />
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

/* ── Inquiry Write Modal ── */
function InquiryModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const [category, setCategory] = useState('');
  const [title, setTitle] = useState('');
  const [content, setContent] = useState('');
  const [isSecret, setIsSecret] = useState(false);

  if (!open) return null;

  const handleSubmit = () => {
    if (!category || !title.trim() || !content.trim()) {
      alert('모든 항목을 입력해주세요.');
      return;
    }
    alert('문의가 등록되었습니다.');
    onClose();
  };

  return (
    <div className="fci-modal-overlay" onClick={onClose}>
      <div className="fci-modal" onClick={(e) => e.stopPropagation()}>
        <div className="fci-modal-header">
          <h2 className="fci-modal-title">1 : 1 문의하기</h2>
          <button className="fci-modal-close" onClick={onClose} aria-label="닫기">
            <CloseIcon />
          </button>
        </div>

        <div className="fci-modal-body">
          <div className="fci-modal-field">
            <label className="fci-modal-label">문의 유형</label>
            <select
              className="fci-modal-select"
              value={category}
              onChange={(e) => setCategory(e.target.value)}
            >
              <option value="">문의 유형을 선택해주세요.</option>
              {INQUIRY_CATEGORIES.map((c) => (
                <option key={c} value={c}>{c}</option>
              ))}
            </select>
          </div>

          <div className="fci-modal-field">
            <input
              type="text"
              className="fci-modal-input"
              placeholder="제목을 작성해주세요."
              value={title}
              onChange={(e) => setTitle(e.target.value)}
            />
          </div>

          <div className="fci-modal-field">
            <textarea
              className="fci-modal-textarea"
              placeholder="내용을 상세하게 작성해주세요."
              value={content}
              onChange={(e) => setContent(e.target.value)}
            />
          </div>

          <label className="fci-modal-checkbox">
            <span className={`fci-check-box${isSecret ? ' fci-check-box--checked' : ''}`}>
              {isSecret && (
                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#fff" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                  <polyline points="20 6 9 17 4 12" />
                </svg>
              )}
            </span>
            <input
              type="checkbox"
              hidden
              checked={isSecret}
              onChange={(e) => setIsSecret(e.target.checked)}
            />
            비밀글로 작성하기
          </label>

          <p className="fci-modal-note">• PNG, JPG, PDF 파일만 첨부 가능하며, 용량은 최대 10MB 까지만 가능합니다.</p>
        </div>

        <div className="fci-modal-actions">
          <button className="fci-modal-cancel" onClick={onClose}>취소</button>
          <button className="fci-modal-submit" onClick={handleSubmit}>등록</button>
        </div>
      </div>
    </div>
  );
}

/* ── Main Component ── */
export default function PlannerInquiry() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState<Tab>('전체');
  const [currentPage, setCurrentPage] = useState(1);
  const [searchField, setSearchField] = useState('제목');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [modalOpen, setModalOpen] = useState(false);
  const totalPages = 5;

  const filteredRows = INQUIRY_ROWS.filter((r) => {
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
      {/* Chatbot FAB */}
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      {/* Inquiry Modal */}
      <InquiryModal open={modalOpen} onClose={() => setModalOpen(false)} />

      {/* Top Header */}
      <div className="fcn-topheader">
        <div className="fcn-breadcrumb">
          <span className="fcn-breadcrumb-home" onClick={() => navigate('/planner')}>홈</span>
          <span className="fcn-breadcrumb-sep">/</span>
          <span className="fcn-breadcrumb-home">주요 소식 &amp; 공지사항</span>
          <span className="fcn-breadcrumb-sep">/</span>
          <span className="fcn-breadcrumb-current">1 : 1 문의</span>
        </div>
        <div className="fcn-topheader-right">
          <div className="fcn-search-wrap">
            <input type="text" className="fcn-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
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

      {/* Content */}
      <div className="fcn-content">
        {/* Page header */}
        <div className="fcn-page-header">
          <div className="fcn-page-header-left">
            <h1 className="fcn-title">1 : 1 문의</h1>
          </div>
          <button className="fcn-register-btn" onClick={() => setModalOpen(true)}>
            <PenIcon />
            문의하기
          </button>
        </div>

        {/* List Section */}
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
                  <th className="fcn-th" style={{ width: 100 }}>문의유형</th>
                  <th className="fcn-th fcn-th--title">제목</th>
                  <th className="fcn-th" style={{ width: 100, textAlign: 'center' }}>첨부 이미지</th>
                  <th className="fcn-th" style={{ width: 100 }}>작성자</th>
                  <th className="fcn-th" style={{ width: 80, textAlign: 'center' }}>상태</th>
                  <th className="fcn-th fcn-th--date">작성일</th>
                </tr>
              </thead>
              <tbody>
                {filteredRows.map((row) => (
                  <tr key={row.id} className="fcn-tr" onClick={() => navigate(`/planner/inquiry/${row.id}`)}>
                    <td className="fcn-td fcn-td--no">{row.displayNo}</td>
                    <td className="fcn-td" style={{ color: '#b2b5bd', fontSize: 13 }}>{row.category}</td>
                    <td className="fcn-td fcn-td--title">
                      <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
                        {row.hasLock && <LockIcon />}
                        <span>{row.title}</span>
                        {row.replyCount && (
                          <span className="fci-reply-count">+{row.replyCount}</span>
                        )}
                      </span>
                    </td>
                    <td className="fcn-td" style={{ textAlign: 'center' }}>
                      {row.thumbnail && (
                        <div className="fci-thumb">
                          <ImageIcon />
                        </div>
                      )}
                    </td>
                    <td className="fcn-td" style={{ color: '#b2b5bd', fontSize: 13 }}>{row.author}</td>
                    <td className="fcn-td" style={{ textAlign: 'center' }}>
                      <span className={`fci-status${row.status === '답변완료' ? ' fci-status--done' : ''}`}>
                        {row.status}
                      </span>
                    </td>
                    <td className="fcn-td fcn-td--date">{row.date}</td>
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
