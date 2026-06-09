import { useCallback, useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcModal } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon, SearchIcon, TrashIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerInsurerNumberListItem } from '../../types';
import { formatPhoneNumber, handlePhoneInput, stripPhoneNumber } from '../../utils/phone';

/** << 모양 (10페이지 chunk 점프) */
function DoubleChevronLeftIcon() {
  return (
    <svg width={16} height={16} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <path d="m18 18-6-6 6-6" />
      <path d="m12 18-6-6 6-6" />
    </svg>
  );
}
function DoubleChevronRightIcon() {
  return (
    <svg width={16} height={16} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <path d="m6 18 6-6-6-6" />
      <path d="m12 18 6-6-6-6" />
    </svg>
  );
}

const CHUNK_SIZE = 10;
const PAGE_SIZE = 10;

export default function PlannerClaimInsurerNumbers() {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');
  const [page, setPage] = useState(0);
  const [rows, setRows] = useState<PlannerInsurerNumberListItem[]>([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(false);

  // 추가/수정 모달 (동일 폼 재사용, mode 로 분기)
  const [modalOpen, setModalOpen] = useState(false);
  const [modalMode, setModalMode] = useState<'add' | 'edit'>('add');
  const [editingId, setEditingId] = useState<number | null>(null);
  const [formInsurer, setFormInsurer] = useState('');
  const [formFax, setFormFax] = useState('');
  const [formManagerPhone, setFormManagerPhone] = useState('');
  const [formMemo, setFormMemo] = useState('');
  const [formError, setFormError] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await plannerApi.insurerNumber.getList({
        keyword: query.trim() || undefined,
        page,
        size: PAGE_SIZE,
      });
      setRows(res.data.content);
      setTotalElements(res.data.totalElements);
      setTotalPages(Math.max(1, res.data.totalPages));
    } catch (e) {
      console.warn('[insurerNumber] fetch failed', e);
    } finally {
      setLoading(false);
    }
  }, [query, page]);

  useEffect(() => { void fetchList(); }, [fetchList]);

  // 검색어 변경 → 페이지 0 리셋 후 다시 fetch
  const handleQueryChange = (v: string) => { setQuery(v); setPage(0); };

  const openAddModal = () => {
    setModalMode('add');
    setEditingId(null);
    setFormInsurer('');
    setFormFax('');
    setFormManagerPhone('');
    setFormMemo('');
    setFormError(null);
    setModalOpen(true);
  };

  const openEditModal = (row: PlannerInsurerNumberListItem) => {
    setModalMode('edit');
    setEditingId(row.id);
    setFormInsurer(row.insurer);
    setFormFax(formatPhoneNumber(row.fax));
    setFormManagerPhone(row.managerPhone ? formatPhoneNumber(row.managerPhone) : '');
    setFormMemo(row.memo ?? '');
    setFormError(null);
    setModalOpen(true);
  };

  const handleSave = async () => {
    if (!formInsurer.trim()) { setFormError('보험사를 입력해 주세요.'); return; }
    if (!formFax.trim()) { setFormError('팩스번호를 입력해 주세요.'); return; }
    setSaving(true);
    try {
      const body = {
        insurer: formInsurer.trim(),
        fax: stripPhoneNumber(formFax),
        managerPhone: formManagerPhone ? stripPhoneNumber(formManagerPhone) : null,
        memo: formMemo.trim() || null,
      };
      if (modalMode === 'edit' && editingId != null) {
        await plannerApi.insurerNumber.update(editingId, body);
      } else {
        await plannerApi.insurerNumber.create(body);
      }
      setModalOpen(false);
      void fetchList();
    } catch (e: any) {
      setFormError(e?.response?.data?.message || '저장에 실패했습니다.');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('이 보험사 번호를 삭제하시겠습니까?')) return;
    try {
      await plannerApi.insurerNumber.remove(id);
      void fetchList();
    } catch (e: any) {
      alert(e?.response?.data?.message || '삭제에 실패했습니다.');
    }
  };

  // 페이지네이션 (PlannerCustomers 패턴)
  const currentPage1 = page + 1;
  const chunkStart = Math.floor(page / CHUNK_SIZE) * CHUNK_SIZE;
  const chunkEnd = Math.min(chunkStart + CHUNK_SIZE - 1, totalPages - 1);
  const showChunkNav = totalPages > CHUNK_SIZE;
  const hasPrevChunk = chunkStart > 0;
  const hasNextChunk = chunkEnd + 1 < totalPages;
  const isFirstPage = page === 0;
  const isLastPage = page === totalPages - 1;
  const displayPages: number[] = useMemo(() => {
    const arr: number[] = [];
    for (let p = chunkStart; p <= chunkEnd; p++) arr.push(p + 1);
    return arr;
  }, [chunkStart, chunkEnd]);

  return (
    <div className="fcclm-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '보험 청구', onClick: () => navigate('/planner/claim') },
          { label: '보험사 번호' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcclm-content">
        {/* Page header */}
        <div className="fcclm-page-header">
          <div>
            <h1 className="fcclm-title">보험사 번호</h1>
            <p className="fcclm-subtitle">
              보험사별로 청구·팩스가 전송·저장되는 팩스번호와 담당자 번호를 지정합니다.
            </p>
          </div>
          <button className="fcc-register-btn" onClick={openAddModal}>
            <span className="fcc-register-btn-plus">+</span>
            보험사 번호
          </button>
        </div>

        {/* Filter row */}
        <div className="fcc-filter-row" style={{ justifyContent: 'flex-end' }}>
          <div className="fcc-filter-search-wrap" style={{ flex: '0 0 280px' }}>
            <span className="fcc-filter-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-filter-search-input"
              placeholder="보험사 검색..."
              value={query}
              onChange={(e) => handleQueryChange(e.target.value)}
            />
          </div>
        </div>

        {/* Table */}
        <div className="fcc-table-wrap">
          <div className="fcc-table-scroll">
            <table className="fcc-table">
              <colgroup>
                <col style={{ width: '20%' }} />
                <col style={{ width: '22%' }} />
                <col style={{ width: '22%' }} />
                <col style={{ width: '28%' }} />
                <col style={{ width: '8%' }} />
              </colgroup>
              <thead>
                <tr>
                  <th className="fcc-th">보험사</th>
                  <th className="fcc-th">팩스번호 (전송·저장처)</th>
                  <th className="fcc-th">담당자 번호</th>
                  <th className="fcc-th">비고</th>
                  <th className="fcc-th">관리</th>
                </tr>
              </thead>
              <tbody>
                {rows.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="fcc-td" style={{ textAlign: 'center', padding: 48, color: 'var(--text-muted)' }}>
                      {loading ? '불러오는 중...' : '등록된 보험사 번호가 없습니다.'}
                    </td>
                  </tr>
                ) : (
                  rows.map((r) => (
                    <tr key={r.id} className="fcc-tr" onClick={() => openEditModal(r)}>
                      <td className="fcc-td">{r.insurer}</td>
                      <td className="fcc-td">{formatPhoneNumber(r.fax)}</td>
                      <td className="fcc-td">{r.managerPhone ? formatPhoneNumber(r.managerPhone) : '-'}</td>
                      <td className="fcc-td">{r.memo || '-'}</td>
                      <td className="fcc-td">
                        <button
                          type="button"
                          className="fcc-delete-btn"
                          aria-label="삭제"
                          onClick={(e) => { e.stopPropagation(); handleDelete(r.id); }}
                        >
                          <TrashIcon size={18} />
                        </button>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          {/* Table footer */}
          <div className="fcc-table-footer">
            <span className="fcc-total-label">
              전체 <strong>{totalElements.toLocaleString()}건</strong>
            </span>
            {totalPages > 1 && (
              <div className="fcc-pagination">
                {showChunkNav && (
                  <>
                    <button
                      type="button"
                      className="fcc-page-btn fcc-page-btn--nav"
                      disabled={isFirstPage}
                      onClick={() => setPage(0)}
                      aria-label="첫 페이지"
                    >
                      <DoubleChevronLeftIcon />
                    </button>
                    <button
                      type="button"
                      className="fcc-page-btn fcc-page-btn--nav"
                      disabled={!hasPrevChunk}
                      onClick={() => setPage(Math.max(0, chunkStart - CHUNK_SIZE))}
                      aria-label="이전 10 페이지"
                    >
                      <ChevronLeftIcon />
                    </button>
                  </>
                )}
                {displayPages.map((p) => (
                  <button
                    key={p}
                    type="button"
                    className={`fcc-page-btn${p === currentPage1 ? ' fcc-page-btn--active' : ''}`}
                    onClick={() => setPage(p - 1)}
                  >
                    {p}
                  </button>
                ))}
                {showChunkNav && (
                  <>
                    <button
                      type="button"
                      className="fcc-page-btn fcc-page-btn--nav"
                      disabled={!hasNextChunk}
                      onClick={() => setPage(chunkEnd + 1)}
                      aria-label="다음 10 페이지"
                    >
                      <ChevronRightIcon />
                    </button>
                    <button
                      type="button"
                      className="fcc-page-btn fcc-page-btn--nav"
                      disabled={isLastPage}
                      onClick={() => setPage(totalPages - 1)}
                      aria-label="마지막 페이지"
                    >
                      <DoubleChevronRightIcon />
                    </button>
                  </>
                )}
              </div>
            )}
          </div>
        </div>
      </div>

      {/* 보험사 번호 추가/수정 모달 (mode 분기) */}
      <FcModal
        open={modalOpen}
        onClose={() => setModalOpen(false)}
        title={modalMode === 'edit' ? '보험사 번호 수정' : '보험사 번호 추가'}
        size="md"
        footer={
          <>
            <button type="button" className="fcia-modal-cancel" onClick={() => setModalOpen(false)}>
              취소
            </button>
            <button type="button" className="fcia-modal-confirm" onClick={handleSave} disabled={saving}>
              {saving ? '저장 중...' : '저장'}
            </button>
          </>
        }
      >
        <div className="fcinm-form">
          <div className="fcinm-field">
            <label className="fcinm-label">보험사 <span className="fcinm-required">*</span></label>
            <input
              type="text"
              className="fcinm-input"
              placeholder="예: 삼성화재"
              value={formInsurer}
              onChange={(e) => setFormInsurer(e.target.value)}
            />
          </div>
          <div className="fcinm-field">
            <label className="fcinm-label">팩스번호 (전송·저장처) <span className="fcinm-required">*</span></label>
            <input
              type="tel"
              inputMode="numeric"
              className="fcinm-input"
              placeholder="예: 02-1234-5678"
              value={formFax}
              onChange={(e) => setFormFax(handlePhoneInput(e.target.value))}
            />
          </div>
          <div className="fcinm-field">
            <label className="fcinm-label">담당자 번호</label>
            <input
              type="tel"
              inputMode="numeric"
              className="fcinm-input"
              placeholder="예: 010-1234-5678"
              value={formManagerPhone}
              onChange={(e) => setFormManagerPhone(handlePhoneInput(e.target.value))}
            />
          </div>
          <div className="fcinm-field">
            <label className="fcinm-label">비고</label>
            <textarea
              className="fcinm-input fcinm-input--textarea"
              placeholder="메모 (선택)"
              rows={3}
              value={formMemo}
              onChange={(e) => setFormMemo(e.target.value)}
            />
          </div>
          {formError && <p className="fcinm-error">{formError}</p>}
        </div>
      </FcModal>
    </div>
  );
}
