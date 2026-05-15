import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronLeftIcon,
  ChevronRightIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, PlannerPageHeader, FcModal } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import type { PlannerInquiryListItem } from '../../types';

const TABS = ['전체', '서비스', '계정 관리', 'DB', '주문/결제', '기타'] as const;
type Tab = (typeof TABS)[number];

const INQUIRY_CATEGORIES = ['서비스', '계정 관리', 'DB', '주문/결제', '기타'] as const;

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

/* ── Inquiry Write Modal ── */
function InquiryModal({ open, onClose, onCreated }: { open: boolean; onClose: () => void; onCreated: () => void }) {
  const [category, setCategory] = useState('');
  const [title, setTitle] = useState('');
  const [content, setContent] = useState('');
  const [images, setImages] = useState<File[]>([]);
  const [submitting, setSubmitting] = useState(false);

  // 닫힐 때 초기화
  useEffect(() => {
    if (!open) {
      setCategory('');
      setTitle('');
      setContent('');
      setImages([]);
    }
  }, [open]);

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) {
      const arr = Array.from(e.target.files);
      setImages((prev) => [...prev, ...arr]);
      e.target.value = '';
    }
  };

  const removeImage = (idx: number) => setImages((prev) => prev.filter((_, i) => i !== idx));

  const handleSubmit = async () => {
    if (!category) {
      alert('문의 유형을 선택해 주세요.');
      return;
    }
    if (!title.trim()) {
      alert('제목을 입력해 주세요.');
      return;
    }
    if (!content.trim()) {
      alert('내용을 입력해 주세요.');
      return;
    }
    setSubmitting(true);
    try {
      await plannerApi.inquiry.create({ category, title: title.trim(), content }, images);
      alert('문의가 등록되었습니다.');
      onCreated();
      onClose();
    } catch (err: any) {
      alert(err?.message || '등록에 실패했습니다.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="1:1 문의하기"
      footer={
        <>
          <button className="fci-modal-cancel" onClick={onClose}>취소</button>
          <button className="fci-modal-submit" onClick={handleSubmit} disabled={submitting}>
            {submitting ? '등록 중...' : '등록'}
          </button>
        </>
      }
    >
      <div className="fci-modal-field">
        <label className="fci-modal-label">문의 유형</label>
        <select
          className="fci-modal-select"
          data-placeholder={category === '' ? 'true' : 'false'}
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
        <label className="fci-modal-label">제목</label>
        <input
          type="text"
          className="fci-modal-input"
          placeholder="제목을 작성해주세요."
          value={title}
          onChange={(e) => setTitle(e.target.value)}
        />
      </div>

      <div className="fci-modal-field">
        <label className="fci-modal-label">내용</label>
        <textarea
          className="fci-modal-textarea"
          placeholder="내용을 상세하게 작성해주세요."
          value={content}
          onChange={(e) => setContent(e.target.value)}
        />
      </div>

      <div className="fci-modal-field">
        <label className="fci-modal-label">첨부파일</label>
        {images.length > 0 && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, marginBottom: 4 }}>
            {images.map((f, i) => (
              <div key={i} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 10px', border: '1px solid #2c2d33', borderRadius: 6, background: '#0f0f19' }}>
                <span style={{ color: 'var(--text-muted)', display: 'inline-flex' }}>
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                    <polyline points="14 2 14 8 20 8" />
                  </svg>
                </span>
                <span style={{ flex: 1, fontSize: 14, color: '#ffffff', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{f.name}</span>
                <button
                  type="button"
                  onClick={() => removeImage(i)}
                  aria-label="삭제"
                  style={{ background: 'transparent', border: 'none', color: 'var(--text-muted)', cursor: 'pointer', fontSize: 16, padding: 0, lineHeight: 1 }}
                >
                  ×
                </button>
              </div>
            ))}
          </div>
        )}
        <label style={{ display: 'inline-block', padding: '8px 14px', border: '1px dashed #626468', borderRadius: 6, color: 'var(--text-muted)', cursor: 'pointer', fontSize: 13, alignSelf: 'flex-start' }}>
          + 파일 첨부
          <input type="file" multiple hidden onChange={handleImageChange} />
        </label>
      </div>
    </FcModal>
  );
}

/* ── Main Component ── */
export default function PlannerInquiry() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const isAdmin = user?.authority === 'FC_ADMIN';
  const [activeTab, setActiveTab] = useState<Tab>('전체');
  const [currentPage, setCurrentPage] = useState(1);

  const [searchField, setSearchField] = useState('제목+내용');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [appliedField, setAppliedField] = useState('제목+내용');
  const [appliedKeyword, setAppliedKeyword] = useState('');

  const [modalOpen, setModalOpen] = useState(false);

  const [rows, setRows] = useState<PlannerInquiryListItem[]>([]);
  const [totalPages, setTotalPages] = useState(1);
  const [isLoading, setIsLoading] = useState(false);
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    plannerApi.inquiry.getList({
      category: activeTab,
      searchField: appliedField,
      keyword: appliedKeyword,
      page: currentPage - 1,
      size: PAGE_SIZE,
    })
      .then((res) => {
        if (cancelled) return;
        setRows(res.data.content);
        setTotalPages(Math.max(1, res.data.totalPages));
      })
      .catch((err) => {
        if (cancelled) return;
        console.error('문의 목록 조회 실패', err);
        setRows([]);
        setTotalPages(1);
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => { cancelled = true; };
  }, [activeTab, appliedField, appliedKeyword, currentPage, reloadKey]);

  const handleSearch = () => {
    setAppliedField(searchField);
    setAppliedKeyword(searchKeyword.trim());
    setCurrentPage(1);
  };

  const paginationPages = getPaginationPages(currentPage, totalPages);

  return (
    <div className="fcn-page">
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      <InquiryModal
        open={modalOpen}
        onClose={() => setModalOpen(false)}
        onCreated={() => setReloadKey((k) => k + 1)}
      />

      <PlannerTopBar
        breadcrumb={[
          { label: '공지사항 & 1:1 문의', onClick: () => navigate('/planner/notice') },
          { label: '1 : 1 문의' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcn-content">
        <PlannerPageHeader
          title="1 : 1 문의"
          subtitle="이용 중 궁금하신 점이나 불편 사항을 자유롭게 문의해 주세요."
          rightAction={
            isAdmin ? undefined : (
              <button
                className="fcn-register-btn"
                style={{ minWidth: 'auto' }}
                onClick={() => setModalOpen(true)}
              >
                <span
                  className="fcn-register-btn-icon"
                  style={{ WebkitMaskImage: 'url(/header/plus_button.svg)', maskImage: 'url(/header/plus_button.svg)' }}
                />
                문의하기
              </button>
            )
          }
        />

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
                <option value="제목+내용">제목+내용</option>
                {isAdmin && <option value="작성자">작성자</option>}
              </select>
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
                  <th className="fcn-th" style={{ width: 100 }}>문의유형</th>
                  <th className="fcn-th fcn-th--title">제목</th>
                  {isAdmin && <th className="fcn-th" style={{ width: 100 }}>작성자</th>}
                  <th className="fcn-th" style={{ width: 80, textAlign: 'center' }}>상태</th>
                  <th className="fcn-th fcn-th--date">작성일</th>
                </tr>
              </thead>
              <tbody>
                {isLoading && rows.length === 0 ? (
                  <tr>
                    <td colSpan={isAdmin ? 6 : 5} className="fcn-td" style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
                      불러오는 중...
                    </td>
                  </tr>
                ) : rows.length === 0 ? (
                  <tr>
                    <td colSpan={isAdmin ? 6 : 5} className="fcn-td" style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
                      등록된 문의가 없습니다.
                    </td>
                  </tr>
                ) : (
                  rows.map((row) => (
                    <tr key={row.id} className="fcn-tr" onClick={() => navigate(`/planner/inquiry/${row.id}`)}>
                      <td className="fcn-td fcn-td--no">{row.id}</td>
                      <td className="fcn-td">{row.category}</td>
                      <td className="fcn-td fcn-td--title">
                        <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
                          <span>{row.title}</span>
                          {row.replyCount > 0 && (
                            <span className="fci-reply-count">+{row.replyCount}</span>
                          )}
                        </span>
                      </td>
                      {isAdmin && (
                        <td className="fcn-td">{row.author}</td>
                      )}
                      <td className="fcn-td" style={{ textAlign: 'center' }}>
                        <span className={`fci-status${row.status === '답변완료' ? ' fci-status--done' : ''}`}>
                          {row.status}
                        </span>
                      </td>
                      <td className="fcn-td fcn-td--date">{row.date}</td>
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
