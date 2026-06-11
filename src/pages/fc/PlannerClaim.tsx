import { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcSelect } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon, SearchIcon, DownloadIcon, TrashIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerFaxClaimItem } from '../../types';

/** << 모양 (10페이지 chunk 점프) — PlannerCustomers 와 동일 */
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

const STATUS_TONE: Record<string, string> = {
  '대기': 'pending',
  '전송중': 'pending',
  '성공': 'done',
  '실패': 'fail',
};

const STATUS_CHIPS: { label: string; value: string | null }[] = [
  { label: '전체',   value: null },
  { label: '성공',   value: '성공' },
  { label: '실패',   value: '실패' },
  { label: '대기',   value: '대기' },
  { label: '전송중', value: '전송중' },
];

/* ── Main ── */
export default function PlannerClaim() {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<string | null>(null);
  const [sort, setSort] = useState('최신순');
  const [page, setPage] = useState(0);
  const [rows, setRows] = useState<PlannerFaxClaimItem[]>([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(false);
  const [downloading, setDownloading] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await plannerApi.faxClaim.getList({
        keyword: query.trim() || undefined,
        status: statusFilter || undefined,
        page,
        size: PAGE_SIZE,
      });
      setRows(res.data.content);
      setTotalElements(res.data.totalElements);
      setTotalPages(Math.max(1, res.data.totalPages));
    } catch (e) {
      console.warn('[fax-claim] fetch failed', e);
    } finally {
      setLoading(false);
    }
  }, [query, statusFilter, page]);

  useEffect(() => { void fetchList(); }, [fetchList]);

  const handleQueryChange = (v: string) => { setQuery(v); setPage(0); };
  const handleStatusChange = (v: string | null) => { setStatusFilter(v); setPage(0); };

  const handleDelete = async (id: number, customerName: string) => {
    if (!confirm(`'${customerName}' 청구 이력을 삭제하시겠습니까?`)) return;
    try {
      await plannerApi.faxClaim.remove(id);
      void fetchList();
    } catch (e: any) {
      alert(e?.response?.data?.message || '삭제에 실패했습니다.');
    }
  };

  const handleDownloadExcel = async () => {
    if (downloading) return;
    setDownloading(true);
    try {
      const res = await plannerApi.faxClaim.downloadExcel({
        keyword: query.trim() || undefined,
        status: statusFilter || undefined,
      });
      // 응답 인터셉터를 통해 data 만 노출되므로 Blob 직접 처리
      const blob = res.data instanceof Blob ? res.data : new Blob([res.data as BlobPart]);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      const ts = new Date().toISOString().slice(0, 16).replace(/[-:T]/g, '').slice(0, 13).replace(/^(\d{8})(\d{4})$/, '$1_$2');
      a.download = `팩스전송이력_${ts}.xlsx`;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
    } catch (e: any) {
      alert(e?.response?.data?.message || '엑셀 다운로드에 실패했습니다.');
    } finally {
      setDownloading(false);
    }
  };

  const currentPage1 = page + 1;
  const chunkStart = Math.floor(page / CHUNK_SIZE) * CHUNK_SIZE;
  const chunkEnd = Math.min(chunkStart + CHUNK_SIZE - 1, totalPages - 1);
  const showChunkNav = totalPages > CHUNK_SIZE;
  const hasPrevChunk = chunkStart > 0;
  const hasNextChunk = chunkEnd + 1 < totalPages;
  const isFirstPage = page === 0;
  const isLastPage = page === totalPages - 1;
  const displayPages: number[] = [];
  for (let p = chunkStart; p <= chunkEnd; p++) displayPages.push(p + 1);

  const splitDateTime = (s: string): [string, string] => {
    if (!s) return ['', ''];
    const idx = s.indexOf(' ');
    return idx < 0 ? [s, ''] : [s.slice(0, idx), s.slice(idx + 1)];
  };

  return (
    <div className="fcclm-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '보험 청구', onClick: () => navigate('/planner/claim') },
          { label: '전체 청구 내역' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Content ── */}
      <div className="fcclm-content">
        {/* Page header */}
        <div className="fcclm-page-header">
          <div>
            <h1 className="fcclm-title">전체 청구 내역</h1>
            <p className="fcclm-subtitle">보험 청구 내역을 확인하고 관리하세요.</p>
          </div>
        </div>

        {/* 상태 필터 탭 — 고객관리의 fcc-status-tabs 패턴 재사용 (탭 좌우 padding 포함) */}
        <div className="fcdd-tabs fcc-status-tabs">
          {STATUS_CHIPS.map((c) => (
            <button
              key={c.label}
              type="button"
              className={`fcdd-tab${statusFilter === c.value ? ' active' : ''}`}
              onClick={() => handleStatusChange(c.value)}
            >
              {c.label}
            </button>
          ))}
        </div>

        {/* Filter row — 우측 정렬: 검색 → 정렬 → 엑셀 순 */}
        <div className="fcc-filter-row" style={{ justifyContent: 'flex-end' }}>
          <div className="fcc-filter-search-wrap" style={{ flex: '0 0 280px' }}>
            <span className="fcc-filter-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-filter-search-input"
              placeholder="고객명, 수신처 검색..."
              value={query}
              onChange={(e) => handleQueryChange(e.target.value)}
            />
          </div>
          <FcSelect
            className="fcc-filter-select"
            value={sort}
            onChange={setSort}
            options={['최신순', '오래된순', '금액순']}
          />
          <button
            className="fcc-excel-btn"
            type="button"
            onClick={() => void handleDownloadExcel()}
            disabled={downloading}
          >
            <DownloadIcon size={16} />
            {downloading ? '내려받는 중...' : '엑셀 다운로드'}
          </button>
        </div>

        {/* Table — PlannerCustomers 패턴 (HTML table) */}
        <div className="fcc-table-wrap">
          <div className="fcc-table-scroll">
            <table className="fcc-table">
              <colgroup>
                <col style={{ width: '20%' }} />
                <col style={{ width: '16%' }} />
                <col style={{ width: '22%' }} />
                <col style={{ width: '14%' }} />
                <col style={{ width: '16%' }} />
                <col style={{ width: '12%' }} />
              </colgroup>
              <thead>
                <tr>
                  <th className="fcc-th">청구일시</th>
                  <th className="fcc-th">고객명</th>
                  <th className="fcc-th">수신처</th>
                  <th className="fcc-th">첨부파일</th>
                  <th className="fcc-th">상태</th>
                  <th className="fcc-th">관리</th>
                </tr>
              </thead>
              <tbody>
                {rows.length === 0 ? (
                  <tr>
                    <td colSpan={6} className="fcc-td" style={{ textAlign: 'center', padding: 48, color: 'var(--text-muted)' }}>
                      {loading ? '불러오는 중...' : '청구 내역이 없습니다.'}
                    </td>
                  </tr>
                ) : (
                  rows.map((r) => {
                    const [d, t] = splitDateTime(r.registeredAt);
                    const tone = STATUS_TONE[r.status] ?? 'pending';
                    return (
                      <tr key={r.id} className="fcc-tr">
                        <td className="fcc-td">
                          <div>{d}</div>
                          <div style={{ color: 'var(--text-muted)', fontSize: 13 }}>{t}</div>
                        </td>
                        <td className="fcc-td">{r.customerName}</td>
                        <td className="fcc-td">{r.recipient}</td>
                        <td className="fcc-td">
                          <span className="fcclm-attach-count">
                            <span className="material-symbols-rounded fcclm-attach-icon">attach_file</span>
                            {r.attachmentCount}
                          </span>
                        </td>
                        <td className="fcc-td">
                          <span className={`fcsub-pay-status fcsub-pay-status--${tone}`}>{r.status}</span>
                        </td>
                        <td className="fcc-td">
                          <button
                            className="fcclm-more-btn"
                            aria-label="삭제"
                            title="삭제"
                            onClick={(e) => {
                              e.stopPropagation();
                              void handleDelete(r.id, r.customerName);
                            }}
                          >
                            <TrashIcon size={18} />
                          </button>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>

          {/* Table footer — wrap 내부, 테이블 바로 아래 */}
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
    </div>
  );
}

