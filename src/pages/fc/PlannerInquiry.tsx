import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronLeftIcon,
  ChevronRightIcon,
  ImageIcon,
  LockIcon,
  PenIcon,
  SearchIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, PlannerPageHeader, FcModal } from '../../components/fc';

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

  const handleSubmit = () => {
    if (!category || !title.trim() || !content.trim()) {
      alert('모든 항목을 입력해주세요.');
      return;
    }
    alert('문의가 등록되었습니다.');
    onClose();
  };

  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="1 : 1 문의하기"
      footer={
        <>
          <button className="fci-modal-cancel" onClick={onClose}>취소</button>
          <button className="fci-modal-submit" onClick={handleSubmit}>등록</button>
        </>
      }
    >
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
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="var(--text-on-accent)" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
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
    </FcModal>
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
      <PlannerTopBar
        breadcrumb={[
          { label: '홈', onClick: () => navigate('/planner') },
          { label: '주요 소식 & 공지사항', onClick: () => navigate('/planner/notice') },
          { label: '1 : 1 문의' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* Content */}
      <div className="fcn-content">
        {/* Page header */}
        <PlannerPageHeader
          title="1 : 1 문의"
          subtitle="이용 중 궁금하신 점이나 불편 사항을 자유롭게 문의해 주세요."
          rightAction={
            <button className="fcn-register-btn" onClick={() => setModalOpen(true)}>
              <PenIcon />
              문의하기
            </button>
          }
        />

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
                    <td className="fcn-td" style={{ color: 'var(--text-muted)', fontSize: 13 }}>{row.category}</td>
                    <td className="fcn-td fcn-td--title">
                      <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
                        {row.hasLock && <span style={{ color: 'var(--text-muted)', display: 'inline-flex', flexShrink: 0 }}><LockIcon /></span>}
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
                    <td className="fcn-td" style={{ color: 'var(--text-muted)', fontSize: 13 }}>{row.author}</td>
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
