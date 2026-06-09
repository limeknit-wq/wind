import { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcSelect } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon, SearchIcon, DownloadIcon } from '../../components/shared/icons';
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

/* ── Main ── */
export default function PlannerClaim() {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');
  const [sort, setSort] = useState('최신순');
  const [page, setPage] = useState(0);
  const [rows, setRows] = useState<PlannerFaxClaimItem[]>([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await plannerApi.faxClaim.getList({
        keyword: query.trim() || undefined,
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
  }, [query, page]);

  useEffect(() => { void fetchList(); }, [fetchList]);

  const handleQueryChange = (v: string) => { setQuery(v); setPage(0); };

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
            <p className="fcclm-subtitle">정확한 서류를 첨부하시면 심사가 빠르게 진행됩니다.</p>
          </div>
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
          <button className="fcc-excel-btn" type="button">
            <DownloadIcon size={16} />
            엑셀 다운로드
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
                            aria-label="더보기"
                            onClick={(e) => e.stopPropagation()}
                          >
                            <span className="material-symbols-rounded">more_vert</span>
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

