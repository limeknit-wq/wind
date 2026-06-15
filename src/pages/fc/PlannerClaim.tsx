import { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcSelect, FcModal } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon, SearchIcon, DownloadIcon, TrashIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerFaxClaimItem, PlannerFaxClaimDetail, PlannerClaimReviewListItem, PlannerClaimReviewResult } from '../../types';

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

const VERDICT_CHIPS: { label: string; value: string | null }[] = [
  { label: '전체',         value: null },
  { label: '받을 가능성 높음', value: 'likely' },
  { label: '불확실',       value: 'risky' },
  { label: '어려움',       value: 'unlikely' },
];

const VERDICT_LABEL: Record<string, string> = {
  likely: '받을 가능성 높음',
  risky: '불확실',
  unlikely: '어려움',
};

const VERDICT_TONE: Record<string, 'good' | 'mid' | 'bad'> = {
  likely: 'good',
  risky: 'mid',
  unlikely: 'bad',
};

/* ── Main ── */
export default function PlannerClaim() {
  const navigate = useNavigate();
  const [mainTab, setMainTab] = useState<'fax' | 'review'>('fax');
  const [query, setQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<string | null>(null);
  const [sort, setSort] = useState('최신순');
  const [page, setPage] = useState(0);
  const [rows, setRows] = useState<PlannerFaxClaimItem[]>([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(false);
  const [downloading, setDownloading] = useState(false);
  const [faxDetail, setFaxDetail] = useState<PlannerFaxClaimDetail | null>(null);
  const [faxDetailLoading, setFaxDetailLoading] = useState(false);

  const openFaxDetail = async (id: number) => {
    setFaxDetailLoading(true);
    try {
      const res = await plannerApi.faxClaim.getOne(id);
      setFaxDetail(res.data);
    } catch (e: any) {
      alert(e?.response?.data?.message || '상세 조회에 실패했습니다.');
    } finally {
      setFaxDetailLoading(false);
    }
  };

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
          { label: '전체 이력' },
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
            <h1 className="fcclm-title">전체 이력</h1>
            <p className="fcclm-subtitle">팩스 전송 이력과 AI 청구 검토 이력을 한 곳에서 확인하세요.</p>
          </div>
        </div>

        {/* 상위 탭 — 팩스 전송 이력 / 검토 이력 */}
        <div className="fcdd-tabs fcc-status-tabs" style={{ marginBottom: 16 }}>
          <button
            type="button"
            className={`fcdd-tab${mainTab === 'fax' ? ' active' : ''}`}
            onClick={() => setMainTab('fax')}
          >
            팩스 전송 이력
          </button>
          <button
            type="button"
            className={`fcdd-tab${mainTab === 'review' ? ' active' : ''}`}
            onClick={() => setMainTab('review')}
          >
            검토 이력
          </button>
        </div>

        {mainTab === 'review' && <ClaimReviewHistorySection />}

        {mainTab === 'fax' && <>
        <FaxDetailModal
          open={Boolean(faxDetail || faxDetailLoading)}
          loading={faxDetailLoading}
          data={faxDetail}
          onClose={() => setFaxDetail(null)}
        />

        {/* Filter row — 왼쪽: 상태 칩 / 오른쪽: 검색 → 정렬 → 엑셀 */}
        <div className="fcc-filter-row" style={{ justifyContent: 'space-between' }}>
          <div className="fcclm-chip-row">
            {STATUS_CHIPS.map((c) => (
              <button
                key={c.label}
                type="button"
                className={`fcclm-chip${statusFilter === c.value ? ' is-active' : ''}`}
                onClick={() => handleStatusChange(c.value)}
              >
                {c.label}
              </button>
            ))}
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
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
                      <tr key={r.id} className="fcc-tr" style={{ cursor: 'pointer' }} onClick={() => void openFaxDetail(r.id)}>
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
                        <td className="fcc-td" onClick={(e) => e.stopPropagation()}>
                          <button
                            className="fcclm-more-btn"
                            aria-label="삭제"
                            title="삭제"
                            onClick={() => void handleDelete(r.id, r.customerName)}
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
        </>}
      </div>
    </div>
  );
}

/* ────────────────────────────────────────────────────────────────────
 * 검토 이력 sub-section — FC_청구검토 페이지 + 판정 칩 + 행 클릭 모달
 * ──────────────────────────────────────────────────────────────────── */
function ClaimReviewHistorySection() {
  const PAGE_SIZE = 10;
  const [verdict, setVerdict] = useState<string | null>(null);
  const [page, setPage] = useState(0);
  const [rows, setRows] = useState<PlannerClaimReviewListItem[]>([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(false);
  const [detail, setDetail] = useState<PlannerClaimReviewResult | null>(null);
  const [detailLoading, setDetailLoading] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await plannerApi.claimReview.getList({
        verdict: verdict || undefined,
        page,
        size: PAGE_SIZE,
      });
      setRows(res.data.content);
      setTotalElements(res.data.totalElements);
      setTotalPages(Math.max(1, res.data.totalPages));
    } catch (e) {
      console.warn('[claim-review] fetch failed', e);
    } finally {
      setLoading(false);
    }
  }, [verdict, page]);

  useEffect(() => { void fetchList(); }, [fetchList]);

  const handleVerdictChange = (v: string | null) => { setVerdict(v); setPage(0); };

  const openDetail = async (id: number) => {
    setDetailLoading(true);
    try {
      const res = await plannerApi.claimReview.getOne(id);
      setDetail(res.data);
    } catch (e: any) {
      alert(e?.response?.data?.message || '상세 조회에 실패했습니다.');
    } finally {
      setDetailLoading(false);
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('이 검토 이력을 삭제하시겠습니까?')) return;
    try {
      await plannerApi.claimReview.remove(id);
      void fetchList();
    } catch (e: any) {
      alert(e?.response?.data?.message || '삭제에 실패했습니다.');
    }
  };

  const splitDateTime = (s: string): [string, string] => {
    if (!s) return ['', ''];
    const idx = s.indexOf(' ');
    return idx < 0 ? [s, ''] : [s.slice(0, idx), s.slice(idx + 1)];
  };

  return (
    <>
      {/* Filter row — 왼쪽: 판정 칩 / 오른쪽: 총건수 */}
      <div className="fcc-filter-row" style={{ justifyContent: 'space-between' }}>
        <div className="fcclm-chip-row">
          {VERDICT_CHIPS.map((c) => (
            <button
              key={c.label}
              type="button"
              className={`fcclm-chip${verdict === c.value ? ' is-active' : ''}`}
              onClick={() => handleVerdictChange(c.value)}
            >
              {c.label}
            </button>
          ))}
        </div>
        <span style={{ color: 'var(--text-muted)', fontSize: 13 }}>
          전체 {totalElements.toLocaleString()}건
        </span>
      </div>

      <div className="fcc-table-wrap">
        <div className="fcc-table-scroll">
          <table className="fcc-table">
            <colgroup>
              <col style={{ width: '18%' }} />
              <col style={{ width: '34%' }} />
              <col style={{ width: '18%' }} />
              <col style={{ width: '10%' }} />
              <col style={{ width: '10%' }} />
              <col style={{ width: '10%' }} />
            </colgroup>
            <thead>
              <tr>
                <th className="fcc-th">검토일시</th>
                <th className="fcc-th">청구 상황</th>
                <th className="fcc-th">판정</th>
                <th className="fcc-th">확률</th>
                <th className="fcc-th">첨부</th>
                <th className="fcc-th">관리</th>
              </tr>
            </thead>
            <tbody>
              {rows.length === 0 ? (
                <tr>
                  <td colSpan={6} className="fcc-td" style={{ textAlign: 'center', padding: 48, color: 'var(--text-muted)' }}>
                    {loading ? '불러오는 중...' : '검토 이력이 없습니다. "보험 청구 & 검토" 페이지에서 AI 분석을 시작해 보세요.'}
                  </td>
                </tr>
              ) : (
                rows.map((r) => {
                  const [d, t] = splitDateTime(r.registeredAt);
                  const v = r.verdict;
                  const tone = v ? VERDICT_TONE[v] : 'mid';
                  const label = v ? VERDICT_LABEL[v] : '미판정';
                  return (
                    <tr key={r.id} className="fcc-tr" style={{ cursor: 'pointer' }} onClick={() => void openDetail(r.id)}>
                      <td className="fcc-td">
                        <div>{d}</div>
                        <div style={{ color: 'var(--text-muted)', fontSize: 13 }}>{t}</div>
                      </td>
                      <td className="fcc-td">{r.situationPreview}</td>
                      <td className="fcc-td">
                        <span className={`fccr-verdict-tag fccr-verdict-tag--${tone}`}>{label}</span>
                      </td>
                      <td className="fcc-td">{r.probabilityPercent != null ? `${r.probabilityPercent}%` : '-'}</td>
                      <td className="fcc-td">{(r.medicalFileCount ?? 0) + (r.policyFileCount ?? 0)}건</td>
                      <td className="fcc-td" onClick={(e) => e.stopPropagation()}>
                        <button
                          className="fcclm-more-btn"
                          aria-label="삭제"
                          title="삭제"
                          onClick={() => void handleDelete(r.id)}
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
        <div className="fcc-table-footer">
          <span className="fcc-total-label">전체 <strong>{totalElements.toLocaleString()}건</strong></span>
          {totalPages > 1 && (
            <div className="fcc-pagination">
              <button
                type="button"
                className="fcc-page-btn fcc-page-btn--nav"
                disabled={page === 0}
                onClick={() => page > 0 && setPage(page - 1)}
                aria-label="이전 페이지"
              >
                <ChevronLeftIcon />
              </button>
              {Array.from({ length: totalPages }, (_, i) => i).map((p) => (
                <button
                  key={p}
                  type="button"
                  className={`fcc-page-btn${p === page ? ' fcc-page-btn--active' : ''}`}
                  onClick={() => setPage(p)}
                >
                  {p + 1}
                </button>
              ))}
              <button
                type="button"
                className="fcc-page-btn fcc-page-btn--nav"
                disabled={page >= totalPages - 1}
                onClick={() => page < totalPages - 1 && setPage(page + 1)}
                aria-label="다음 페이지"
              >
                <ChevronRightIcon />
              </button>
            </div>
          )}
        </div>
      </div>

      <ReviewDetailModal
        open={Boolean(detail || detailLoading)}
        loading={detailLoading}
        data={detail}
        onClose={() => { setDetail(null); }}
      />
    </>
  );
}

function ReviewDetailModal({ open, loading, data, onClose }: {
  open: boolean;
  loading: boolean;
  data: PlannerClaimReviewResult | null;
  onClose: () => void;
}) {
  const navigate = useNavigate();
  const v = data?.verdict ?? 'risky';
  const tone: 'good' | 'mid' | 'bad' =
    v === 'likely' ? 'good' : v === 'unlikely' ? 'bad' : 'mid';
  const label = VERDICT_LABEL[v] ?? '미판정';
  const [copiedKey, setCopiedKey] = useState<string | null>(null);

  const copyText = (text: string, key: string) => {
    void navigator.clipboard.writeText(text).then(() => {
      setCopiedKey(key);
      window.setTimeout(() => setCopiedKey((cur) => (cur === key ? null : cur)), 1200);
    });
  };

  const reAnalyze = () => {
    if (!data?.situation) return;
    onClose();
    // 보험 청구 페이지의 청구 검토 탭으로 진입하면서 situation 미리 채움
    navigate('/planner/claim/request', {
      state: { prefilledSituation: data.situation, focusTab: 'review' },
    });
  };

  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="청구 검토 결과"
      size="lg"
      className="fccr-detail-modal"
      footer={
        <>
          <button type="button" className="fccr-reset-btn" onClick={onClose}>닫기</button>
          <button type="button" className="fccr-analyze-btn" onClick={reAnalyze} disabled={!data?.situation}>
            이 상황 다시 분석
          </button>
        </>
      }
    >
      <div className="fccr-modal-body">
          {loading && <p style={{ color: 'var(--text-muted)' }}>불러오는 중...</p>}
          {!loading && data && (
            <>
              {/* === 문의 === */}
              <div className="fccr-section-label">문의</div>
              {data.situation && (
                <div className="fccr-card">
                  <div className="fccr-card-head-row">
                    <h4 className="fccr-card-title">청구 상황</h4>
                    <CopyAllBtn label="복사" active={copiedKey === 'situation'} onCopy={() => copyText(data.situation!, 'situation')} />
                  </div>
                  <p className="fccr-situation-text">{data.situation}</p>
                </div>
              )}

              <AttachmentList title="진료내역서" items={(data.attachments ?? []).filter((a) => a.kind === 'medical')} />
              <AttachmentList title="가입 약관 / 보장 내역" items={(data.attachments ?? []).filter((a) => a.kind === 'policy')} />

              {/* === 답변 === */}
              <div className="fccr-section-label fccr-section-label--answer">답변</div>

              <div className={`fccr-verdict fccr-verdict--${tone}`}>
                <div className="fccr-verdict-head">
                  <span className="fccr-verdict-label">{label}</span>
                  <span className="fccr-verdict-pct">{data.probabilityPercent ?? '-'}%</span>
                </div>
                <p className="fccr-verdict-summary">{data.summary}</p>
              </div>

              <DetailGroundCard title="약관 근거" items={data.groundsByCategory?.contract} prefix="contract"
                copiedKey={copiedKey} onCopy={copyText} />
              <DetailGroundCard title="판례·분쟁조정 근거" items={data.groundsByCategory?.precedent} prefix="precedent"
                copiedKey={copiedKey} onCopy={copyText} />
              <DetailGroundCard title="의학적 검토" items={data.groundsByCategory?.medical} prefix="medical"
                copiedKey={copiedKey} onCopy={copyText} />
              <DetailGroundCard title="주의·리스크" items={data.groundsByCategory?.risk} prefix="risk" tone="warn"
                copiedKey={copiedKey} onCopy={copyText} />

              {data.recommendations && data.recommendations.length > 0 && (
                <div className="fccr-card fccr-recommend">
                  <div className="fccr-card-head-row">
                    <h4 className="fccr-card-title">권장 보완 액션</h4>
                    <CopyAllBtn
                      label="복사"
                      active={copiedKey === 'rec-all'}
                      onCopy={() => copyText(data.recommendations.map((r, i) => `${i + 1}. ${r}`).join('\n'), 'rec-all')}
                    />
                  </div>
                  <ol className="fccr-card-list-ol fccr-card-list-ol--plain">
                    {data.recommendations.map((r, i) => <li key={i}>{r}</li>)}
                  </ol>
                </div>
              )}

            </>
          )}
        </div>
    </FcModal>
  );
}

/* ────────────────────────────────────────────────────────────────────
 * 팩스 전송 이력 — 상세 모달
 * ──────────────────────────────────────────────────────────────────── */
function FaxDetailModal({ open, loading, data, onClose }: {
  open: boolean;
  loading: boolean;
  data: PlannerFaxClaimDetail | null;
  onClose: () => void;
}) {
  const formatPhoneDash = (n?: string | null) => {
    if (!n) return '-';
    const s = n.replace(/\D/g, '');
    if (s.length === 8) return `${s.slice(0,4)}-${s.slice(4)}`;
    if (s.length === 9) return `${s.slice(0,2)}-${s.slice(2,5)}-${s.slice(5)}`;
    if (s.length === 10) return `${s.slice(0,2)}-${s.slice(2,6)}-${s.slice(6)}`;
    if (s.length === 11) return `${s.slice(0,3)}-${s.slice(3,7)}-${s.slice(7)}`;
    return n;
  };
  const handleViewFax = async (id: number) => {
    try {
      const res = await plannerApi.faxClaim.attachmentViewUrl(id);
      window.open(res.data.url, '_blank', 'noopener,noreferrer');
    } catch (e: any) { alert(e?.response?.data?.message || '미리보기 실패'); }
  };
  const handleDownloadFax = async (id: number, fileName: string) => {
    try {
      const res = await plannerApi.faxClaim.attachmentUrl(id);
      const a = document.createElement('a');
      a.href = res.data.url; a.download = fileName;
      a.target = '_blank'; a.rel = 'noopener noreferrer';
      document.body.appendChild(a); a.click(); a.remove();
    } catch (e: any) { alert(e?.response?.data?.message || '다운로드 실패'); }
  };
  const handleViewMerged = async (id: number) => {
    try {
      const res = await plannerApi.faxClaim.mergedPdfViewUrl(id);
      window.open(res.data.url, '_blank', 'noopener,noreferrer');
    } catch (e: any) { alert(e?.response?.data?.message || '미리보기 실패'); }
  };
  const handleDownloadMerged = async (id: number, customerName: string, recipient: string) => {
    try {
      const res = await plannerApi.faxClaim.mergedPdfUrl(id);
      const a = document.createElement('a');
      a.href = res.data.url;
      a.download = `${customerName}_${recipient}.pdf`;
      a.target = '_blank'; a.rel = 'noopener noreferrer';
      document.body.appendChild(a); a.click(); a.remove();
    } catch (e: any) { alert(e?.response?.data?.message || '다운로드 실패'); }
  };
  const formatSize = (b: number): string => {
    if (b < 1024) return `${b} B`;
    if (b < 1024 * 1024) return `${(b / 1024).toFixed(1)} KB`;
    return `${(b / (1024 * 1024)).toFixed(1)} MB`;
  };
  const statusTone = data?.status ? (STATUS_TONE[data.status] ?? 'pending') : 'pending';
  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="팩스 전송 상세"
      size="lg"
      className="fccr-detail-modal"
      footer={<button type="button" className="fccr-reset-btn" onClick={onClose}>닫기</button>}
    >
      <div className="fccr-modal-body">
        {loading && <p style={{ color: 'var(--text-muted)' }}>불러오는 중...</p>}
        {!loading && data && (
          <>
            {/* 상태 + 페이지수 */}
            <div className="fccr-card">
              <div className="fccr-fax-status-row">
                <span className={`fcsub-pay-status fcsub-pay-status--${statusTone}`}>{data.status}</span>
                {data.pageCount != null && <span className="fccr-fax-meta-item">{data.pageCount} 페이지</span>}
                {data.completedAt && <span className="fccr-fax-meta-item">완료 {data.completedAt}</span>}
              </div>
              {data.failureReason && (
                <p className="fccr-fax-fail-reason">{data.failureReason}</p>
              )}
            </div>

            {/* 기본 정보 */}
            <div className="fccr-card">
              <h4 className="fccr-card-title">기본 정보</h4>
              <dl className="fccr-fax-info">
                <dt>청구일시</dt><dd>{data.registeredAt}</dd>
                <dt>고객명</dt><dd>{data.customerName}</dd>
                <dt>수신처</dt><dd>{data.recipient}</dd>
                <dt>수신팩스번호</dt><dd>{formatPhoneDash(data.faxNumber)}</dd>
                <dt>발신팩스번호</dt><dd>{formatPhoneDash(data.senderNumber)}</dd>
              </dl>
            </div>

            {/* 발송본 (병합 PDF) — 실제 보험사에 전송된 단일 PDF */}
            {data.mergedPdfReady && (
              <div className="fccr-card">
                <div className="fccr-card-head-row">
                  <h4 className="fccr-card-title">발송본 (병합 PDF)</h4>
                  <div className="fccr-attach-actions">
                    <button type="button" className="fccr-attach-action" onClick={() => void handleViewMerged(data.id)}
                            aria-label="미리보기" title="새 창에서 보기">
                      <span className="material-symbols-rounded">visibility</span>
                    </button>
                    <button type="button" className="fccr-attach-action" onClick={() => void handleDownloadMerged(data.id, data.customerName, data.recipient)}
                            aria-label="다운로드" title="다운로드">
                      <span className="material-symbols-rounded">download</span>
                    </button>
                  </div>
                </div>
                <p style={{ margin: '6px 0 0', fontSize: 12, color: 'var(--text-muted)' }}>
                  분쟁/감사 시 실제 보험사에 전달된 자료를 확인할 수 있습니다.
                </p>
              </div>
            )}

            {/* 첨부 */}
            {data.attachments && data.attachments.length > 0 && (
              <div className="fccr-card">
                <h4 className="fccr-card-title">전송 자료 <span className="fccr-attach-count">({data.attachments.length})</span></h4>
                <ul className="fccr-attach-list">
                  {data.attachments.map((f) => (
                    <li key={f.id} className="fccr-attach-item">
                      <span className="material-symbols-rounded fccr-attach-icon">draft</span>
                      <div className="fccr-attach-meta">
                        <div className="fccr-attach-name" title={f.fileName}>{f.fileName}</div>
                        <div className="fccr-attach-size">{formatSize(f.fileSize)}</div>
                      </div>
                      <div className="fccr-attach-actions">
                        <button type="button" className="fccr-attach-action" onClick={() => void handleViewFax(f.id)}
                                aria-label="미리보기" title="새 창에서 보기">
                          <span className="material-symbols-rounded">visibility</span>
                        </button>
                        <button type="button" className="fccr-attach-action" onClick={() => void handleDownloadFax(f.id, f.fileName)}
                                aria-label="다운로드" title="다운로드">
                          <span className="material-symbols-rounded">download</span>
                        </button>
                      </div>
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </>
        )}
      </div>
    </FcModal>
  );
}

function AttachmentList({ title, items }: { title: string; items: import('../../types').PlannerClaimReviewAttachment[] }) {
  if (!items || items.length === 0) return null;
  const formatSize = (b: number): string => {
    if (b < 1024) return `${b} B`;
    if (b < 1024 * 1024) return `${(b / 1024).toFixed(1)} KB`;
    return `${(b / (1024 * 1024)).toFixed(1)} MB`;
  };
  const handleDownload = async (id: number, fileName: string) => {
    try {
      const res = await plannerApi.claimReview.attachmentUrl(id);
      const a = document.createElement('a');
      a.href = res.data.url;
      a.download = fileName;
      a.target = '_blank';
      a.rel = 'noopener noreferrer';
      document.body.appendChild(a);
      a.click();
      a.remove();
    } catch (e: any) {
      alert(e?.response?.data?.message || '다운로드 URL 발급에 실패했습니다.');
    }
  };
  const handleView = async (id: number) => {
    try {
      const res = await plannerApi.claimReview.attachmentViewUrl(id);
      window.open(res.data.url, '_blank', 'noopener,noreferrer');
    } catch (e: any) {
      alert(e?.response?.data?.message || '미리보기 URL 발급에 실패했습니다.');
    }
  };
  return (
    <div className="fccr-card">
      <h4 className="fccr-card-title">{title} <span className="fccr-attach-count">({items.length})</span></h4>
      <ul className="fccr-attach-list">
        {items.map((f) => (
          <li key={f.id} className="fccr-attach-item">
            <span className="material-symbols-rounded fccr-attach-icon">draft</span>
            <div className="fccr-attach-meta">
              <div className="fccr-attach-name" title={f.fileName}>{f.fileName}</div>
              <div className="fccr-attach-size">{formatSize(f.fileSize)}</div>
            </div>
            <div className="fccr-attach-actions">
              <button
                type="button"
                className="fccr-attach-action"
                onClick={() => void handleView(f.id)}
                aria-label="미리보기"
                title="새 창에서 보기"
              >
                <span className="material-symbols-rounded">visibility</span>
              </button>
              <button
                type="button"
                className="fccr-attach-action"
                onClick={() => void handleDownload(f.id, f.fileName)}
                aria-label="다운로드"
                title="다운로드"
              >
                <span className="material-symbols-rounded">download</span>
              </button>
            </div>
          </li>
        ))}
      </ul>
    </div>
  );
}

function DetailGroundCard({ title, items, prefix, tone, copiedKey, onCopy }: {
  title: string;
  items?: string[];
  prefix: string;
  tone?: 'warn';
  copiedKey: string | null;
  onCopy: (text: string, key: string) => void;
}) {
  if (!items || items.length === 0) return null;
  const allKey = `${prefix}-all`;
  return (
    <div className={`fccr-card${tone === 'warn' ? ' fccr-card--warn' : ''}`}>
      <div className="fccr-card-head-row">
        <h4 className="fccr-card-title">{title}</h4>
        <CopyAllBtn
          label="복사"
          active={copiedKey === allKey}
          onCopy={() => onCopy(items.map((it, i) => `${i + 1}. ${it}`).join('\n'), allKey)}
        />
      </div>
      <ul className="fccr-card-list-ul fccr-card-list-ul--plain">
        {items.map((it, i) => <li key={i}>{it}</li>)}
      </ul>
    </div>
  );
}

function CopyAllBtn({ label, active, onCopy }: { label: string; active: boolean; onCopy: () => void }) {
  return (
    <button
      type="button"
      className={`fccr-copy-all-btn${active ? ' is-copied' : ''}`}
      onClick={onCopy}
    >
      <span className="material-symbols-rounded">{active ? 'check' : 'content_copy'}</span>
      {active ? '복사됨' : label}
    </button>
  );
}

