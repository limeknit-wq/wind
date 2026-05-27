import { useCallback, useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronDownIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  DownloadIcon,
  FileCheckIcon,
  SearchIcon,
  TrashIcon,
  UploadIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, PlannerPageHeader, FcSelect, FcModal, CustomerFormModal } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerCustomerListItem,
  PlannerCustomerExcelUploadResult,
  PlannerCustomerProgressStatus,
} from '../../types';
import starIconUrl from '../../assets/star.svg';

const STATUS_TABS = ['전체', '즐겨찾기', '대기', '진행', '계약', '취소'] as const;
type StatusTab = (typeof STATUS_TABS)[number];

/** DB 유형 필터용 (모달 내부 옵션은 CustomerFormModal에 별도 보관). 표시명은 "DB" 접미 제거. */
const DB_TYPE_OPTION_LIST = [
  { code: '지문적성db', label: '지문적성' },
  { code: '환급금db', label: '환급금' },
  { code: '차금차금db', label: '차금차금' },
  { code: '메가케어db', label: '메가케어' },
  { code: '다큐상조db', label: '다큐상조' },
  { code: '기타db', label: '기타' },
] as const;
const DB_TYPE_FILTER_LABEL_ALL = 'DB 유형 전체';
const DB_TYPE_FILTERS = [DB_TYPE_FILTER_LABEL_ALL, ...DB_TYPE_OPTION_LIST.map((d) => d.label)];
const DB_TYPE_LABEL_TO_CODE: Record<string, string> = Object.fromEntries(
  DB_TYPE_OPTION_LIST.map((d) => [d.label, d.code])
);

const SORT_OPTIONS = ['등록일순', '이름순', '최근 접촉일순'] as const;
type SortOption = (typeof SORT_OPTIONS)[number];

const PAGE_SIZE = 10;
const CHUNK_SIZE = 10; // 페이지네이션 버튼 한 묶음 크기 (뉴스 패턴)

/** 등록일 picker / 빠른 버튼 공통 스타일. */
const dateInputStyle: React.CSSProperties = {
  height: 36,
  padding: '0 10px',
  background: 'var(--bg-input)',
  border: '1px solid var(--border-input)',
  borderRadius: 8,
  color: 'var(--text-primary)',
  fontSize: 14,
  outline: 'none',
  fontFamily: 'inherit',
};
const quickBtnStyle: React.CSSProperties = {
  padding: '6px 10px',
  background: 'transparent',
  border: '1px solid var(--border-input)',
  borderRadius: 6,
  color: 'var(--text-muted)',
  fontSize: 12,
  cursor: 'pointer',
};

/** << 모양 (chunk 점프) */
function DoubleChevronLeftIcon() {
  return (
    <svg width={16} height={16} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <path d="m18 18-6-6 6-6" />
      <path d="m12 18-6-6 6-6" />
    </svg>
  );
}
/** >> 모양 (chunk 점프) */
function DoubleChevronRightIcon() {
  return (
    <svg width={16} height={16} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <path d="m6 18 6-6-6-6" />
      <path d="m12 18 6-6-6-6" />
    </svg>
  );
}

/* ── Main Component ── */
export default function PlannerCustomers() {
  const navigate = useNavigate();
  const [activeStatusTab, setActiveStatusTab] = useState<StatusTab>('전체');
  const [searchValue, setSearchValue] = useState('');
  const [searchKeyword, setSearchKeyword] = useState(''); // debounced
  const [dbTypeFilter, setDbTypeFilter] = useState<string>(DB_TYPE_FILTERS[0]);
  const [sortOption, setSortOption] = useState<SortOption>(SORT_OPTIONS[0]);
  const [page, setPage] = useState(0); // 0-based (뉴스 패턴)
  const [customers, setCustomers] = useState<PlannerCustomerListItem[]>([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(false);
  const [registerOpen, setRegisterOpen] = useState(false);
  const [statusCounts, setStatusCounts] = useState<Partial<Record<StatusTab, number>>>({});
  /** AI 호출 중인 고객 ID set — 셀에 로딩 점 표시. */
  const [aiLoadingIds, setAiLoadingIds] = useState<Set<number>>(new Set());

  // ── 고급 필터 ──
  const [advancedOpen, setAdvancedOpen] = useState(false);
  const [tagInput, setTagInput] = useState('');
  const [tagFilters, setTagFilters] = useState<string[]>([]);
  const [registeredFrom, setRegisteredFrom] = useState('');
  const [registeredTo, setRegisteredTo] = useState('');

  const addTagFilter = () => {
    const v = tagInput.trim();
    if (!v || tagFilters.includes(v)) {
      setTagInput('');
      return;
    }
    setTagFilters([...tagFilters, v]);
    setTagInput('');
  };
  const removeTagFilter = (t: string) => setTagFilters(tagFilters.filter((x) => x !== t));
  const resetAdvanced = () => {
    setTagFilters([]);
    setRegisteredFrom('');
    setRegisteredTo('');
    setTagInput('');
  };
  const quickDays = (days: number) => {
    const to = new Date();
    const from = new Date();
    from.setDate(from.getDate() - days + 1);
    const fmt = (d: Date) =>
      `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
    setRegisteredFrom(fmt(from));
    setRegisteredTo(fmt(to));
  };
  const advancedActive = tagFilters.length > 0 || registeredFrom !== '' || registeredTo !== '';

  // 검색어 디바운스 (300ms)
  useEffect(() => {
    const t = setTimeout(() => setSearchKeyword(searchValue.trim()), 300);
    return () => clearTimeout(t);
  }, [searchValue]);

  // 탭/필터/검색 변경 시 첫 페이지로
  useEffect(() => {
    setPage(0);
  }, [activeStatusTab, dbTypeFilter, sortOption, searchKeyword, tagFilters, registeredFrom, registeredTo]);

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      // 진행상태/즐겨찾기 분기 처리
      const isFavTab = activeStatusTab === '즐겨찾기';
      const progressStatus =
        activeStatusTab === '전체' || isFavTab
          ? undefined
          : (activeStatusTab as PlannerCustomerProgressStatus);
      const favoriteOnly = isFavTab ? true : undefined;
      const dbTypeCode =
        dbTypeFilter === DB_TYPE_FILTER_LABEL_ALL ? undefined : DB_TYPE_LABEL_TO_CODE[dbTypeFilter];
      const res = await plannerApi.customer.getList({
        progressStatus,
        dbTypeCode,
        keyword: searchKeyword || undefined,
        sort: sortOption,
        favoriteOnly,
        tags: tagFilters.length > 0 ? tagFilters : undefined,
        registeredFrom: registeredFrom || undefined,
        registeredTo: registeredTo || undefined,
        page,
        size: PAGE_SIZE,
      });
      setCustomers(res.data.content);
      setTotalElements(res.data.totalElements);
      setTotalPages(Math.max(1, res.data.totalPages));
      setStatusCounts(res.data.statusCounts ?? {});

      // stale AI 추천 batch (백그라운드)
      const staleIds = res.data.content.filter((c) => c.todayActionStale).map((c) => c.id);
      if (staleIds.length > 0) {
        triggerAiBatch(staleIds, false);
      }
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  }, [activeStatusTab, dbTypeFilter, sortOption, searchKeyword, tagFilters, registeredFrom, registeredTo, page]);

  /** AI batch 호출 — 백그라운드. 로딩 셀 표시 + 응답 후 부분 갱신. */
  const triggerAiBatch = (ids: number[], force: boolean) => {
    setAiLoadingIds((prev) => {
      const next = new Set(prev);
      ids.forEach((id) => next.add(id));
      return next;
    });
    plannerApi.customer.recommendAi(ids, force)
      .then((res) => {
        const map = new Map<number, { recommendedContact: string; todayAction: string | null }>();
        for (const r of res.data) map.set(r.id, r);
        setCustomers((prev) =>
          prev.map((c) => {
            const r = map.get(c.id);
            if (!r) return c;
            return {
              ...c,
              todayContact: r.recommendedContact as PlannerCustomerListItem['todayContact'],
              todayActionStale: false,
            };
          })
        );
      })
      .catch((err) => console.warn('AI batch 실패:', err))
      .finally(() => {
        setAiLoadingIds((prev) => {
          const next = new Set(prev);
          ids.forEach((id) => next.delete(id));
          return next;
        });
      });
  };

  useEffect(() => {
    void fetchData();
  }, [fetchData]);

  // 청크 페이지네이션 (뉴스 패턴)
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

  const openDetail = (customer: PlannerCustomerListItem) => {
    navigate(`/planner/customers/${customer.id}`);
  };

  const handleDelete = async (e: React.MouseEvent, customerId: number, name: string) => {
    e.stopPropagation();
    if (!confirm(`'${name}' 고객을 삭제하시겠습니까?`)) return;
    try {
      await plannerApi.customer.remove(customerId);
      void fetchData();
    } catch (err) {
      alert('삭제 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  // ── 엑셀 관리 (다운로드 / 양식 / 업로드) ──
  const [excelMenuOpen, setExcelMenuOpen] = useState(false);
  const excelMenuRef = useRef<HTMLDivElement | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);
  const [uploadResult, setUploadResult] = useState<PlannerCustomerExcelUploadResult | null>(null);
  const [uploading, setUploading] = useState(false);

  useEffect(() => {
    if (!excelMenuOpen) return;
    const onDown = (e: MouseEvent) => {
      if (excelMenuRef.current?.contains(e.target as Node)) return;
      setExcelMenuOpen(false);
    };
    document.addEventListener('mousedown', onDown);
    return () => document.removeEventListener('mousedown', onDown);
  }, [excelMenuOpen]);

  const downloadBlob = (blob: Blob, fileName: string) => {
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = fileName;
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  };

  const tsName = () => {
    const d = new Date();
    const pad = (n: number) => String(n).padStart(2, '0');
    return `${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}_${pad(d.getHours())}${pad(d.getMinutes())}`;
  };

  const handleExcelDownload = async () => {
    setExcelMenuOpen(false);
    try {
      const isFavTab = activeStatusTab === '즐겨찾기';
      const progressStatus =
        activeStatusTab === '전체' || isFavTab
          ? undefined
          : (activeStatusTab as PlannerCustomerProgressStatus);
      const dbTypeCode =
        dbTypeFilter === DB_TYPE_FILTER_LABEL_ALL ? undefined : DB_TYPE_LABEL_TO_CODE[dbTypeFilter];
      const res = await plannerApi.customer.excel.downloadList({
        progressStatus,
        dbTypeCode,
        keyword: searchKeyword || undefined,
        sort: sortOption,
      });
      downloadBlob(res.data as unknown as Blob, `고객목록_${tsName()}.xlsx`);
    } catch (err) {
      alert('엑셀 다운로드 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  const handleTemplateDownload = async () => {
    setExcelMenuOpen(false);
    try {
      const res = await plannerApi.customer.excel.downloadTemplate();
      downloadBlob(res.data as unknown as Blob, '고객등록_양식.xlsx');
    } catch (err) {
      alert('양식 다운로드 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  const handleUploadClick = () => {
    setExcelMenuOpen(false);
    fileInputRef.current?.click();
  };

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const f = e.target.files?.[0];
    e.target.value = '';
    if (!f) return;
    try {
      setUploading(true);
      const res = await plannerApi.customer.excel.upload(f);
      setUploadResult(res.data as unknown as PlannerCustomerExcelUploadResult);
      if ((res.data as unknown as PlannerCustomerExcelUploadResult).successCount > 0) {
        void fetchData();
      }
    } catch (err) {
      alert('엑셀 업로드 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setUploading(false);
    }
  };

  return (
    <div className="fcc-page">
      <CustomerFormModal
        open={registerOpen}
        onClose={() => setRegisterOpen(false)}
        mode="create"
        onSaved={() => void fetchData()}
      />

      {/* 엑셀 업로드 결과 모달 */}
      <FcModal
        open={uploadResult != null}
        onClose={() => setUploadResult(null)}
        title="엑셀 업로드 결과"
        size="md"
        footer={
          <button
            type="button"
            className="fcc-reg-submit"
            onClick={() => setUploadResult(null)}
          >
            확인
          </button>
        }
      >
        {uploadResult && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <div style={{ display: 'flex', gap: 16 }}>
              <div
                style={{
                  flex: 1,
                  padding: 16,
                  background: 'var(--bg-elev-1, var(--bg-input))',
                  border: '1px solid var(--border-input)',
                  borderRadius: 8,
                  textAlign: 'center',
                }}
              >
                <div style={{ fontSize: 13, color: 'var(--text-muted)' }}>성공</div>
                <div style={{ fontSize: 24, fontWeight: 700, color: 'var(--accent)' }}>
                  {uploadResult.successCount.toLocaleString()}건
                </div>
              </div>
              <div
                style={{
                  flex: 1,
                  padding: 16,
                  background: 'var(--bg-elev-1, var(--bg-input))',
                  border: '1px solid var(--border-input)',
                  borderRadius: 8,
                  textAlign: 'center',
                }}
              >
                <div style={{ fontSize: 13, color: 'var(--text-muted)' }}>실패</div>
                <div
                  style={{
                    fontSize: 24,
                    fontWeight: 700,
                    color: uploadResult.failedCount > 0 ? 'var(--danger, #ef4444)' : 'var(--text-primary)',
                  }}
                >
                  {uploadResult.failedCount.toLocaleString()}건
                </div>
              </div>
            </div>

            {uploadResult.errors.length > 0 && (
              <div>
                <div style={{ fontSize: 14, fontWeight: 600, marginBottom: 8 }}>실패 상세</div>
                <div
                  style={{
                    maxHeight: 280,
                    overflowY: 'auto',
                    border: '1px solid var(--border-input)',
                    borderRadius: 8,
                  }}
                >
                  <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 13 }}>
                    <thead>
                      <tr style={{ background: 'var(--bg-elev-1, var(--bg-input))', textAlign: 'left' }}>
                        <th style={{ padding: '8px 12px', width: 80, borderBottom: '1px solid var(--border-input)' }}>행</th>
                        <th style={{ padding: '8px 12px', borderBottom: '1px solid var(--border-input)' }}>실패 사유</th>
                      </tr>
                    </thead>
                    <tbody>
                      {uploadResult.errors.map((e) => (
                        <tr key={e.rowNumber}>
                          <td style={{ padding: '8px 12px', borderBottom: '1px solid var(--border-input)', fontFamily: 'monospace' }}>
                            {e.rowNumber}행
                          </td>
                          <td style={{ padding: '8px 12px', borderBottom: '1px solid var(--border-input)' }}>
                            {e.reason}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            )}
          </div>
        )}
      </FcModal>

      {/* ── Chatbot FAB ── */}
      <button className="fcc-chatbot-fab" aria-label="챗봇 열기">
        <img src="/customers/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <PlannerTopBar
        breadcrumb={[
          { label: '고객 관리' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Content ── */}
      <div className="fcc-content">
        {/* Page header */}
        <PlannerPageHeader
          title="고객 관리"
          subtitle="모든 고객의 계약 현황과 생애주기 이벤트를 한 곳에서 조회하고 관리하세요."
          rightAction={
            <>
              <div ref={excelMenuRef} style={{ position: 'relative', display: 'inline-block' }}>
                <button
                  type="button"
                  className="fcc-excel-btn fcc-excel-btn--download"
                  onClick={() => setExcelMenuOpen((v) => !v)}
                  disabled={uploading}
                  style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}
                >
                  <span>{uploading ? '업로드 중...' : '엑셀 관리'}</span>
                  <span
                    style={{
                      display: 'inline-flex',
                      transition: 'transform 0.15s',
                      transform: excelMenuOpen ? 'rotate(180deg)' : 'none',
                    }}
                  >
                    <ChevronDownIcon size={14} />
                  </span>
                </button>
                {excelMenuOpen && (
                  <div
                    style={{
                      position: 'absolute',
                      top: 'calc(100% + 4px)',
                      right: 0,
                      minWidth: 180,
                      padding: 6,
                      background: 'var(--bg-elev-1, var(--bg-input))',
                      border: '1px solid var(--border-input)',
                      borderRadius: 8,
                      boxShadow: '0 12px 32px rgba(0,0,0,0.35)',
                      zIndex: 30,
                      display: 'flex',
                      flexDirection: 'column',
                      gap: 2,
                    }}
                  >
                    <button
                      type="button"
                      className="fcdd-select-opt"
                      onClick={handleExcelDownload}
                      style={{ display: 'flex', alignItems: 'center', gap: 8 }}
                    >
                      <DownloadIcon size={14} />
                      <span>엑셀 다운로드</span>
                    </button>
                    <button
                      type="button"
                      className="fcdd-select-opt"
                      onClick={handleUploadClick}
                      style={{ display: 'flex', alignItems: 'center', gap: 8 }}
                    >
                      <UploadIcon size={14} />
                      <span>엑셀 업로드</span>
                    </button>
                    <div
                      style={{
                        height: 1,
                        background: 'var(--border-input)',
                        margin: '4px 2px',
                      }}
                    />
                    <button
                      type="button"
                      className="fcdd-select-opt"
                      onClick={handleTemplateDownload}
                      style={{ display: 'flex', alignItems: 'center', gap: 8 }}
                    >
                      <FileCheckIcon size={14} />
                      <span>양식 다운로드</span>
                    </button>
                  </div>
                )}
              </div>
              <input
                ref={fileInputRef}
                type="file"
                accept=".xlsx,.xls"
                hidden
                onChange={handleFileChange}
              />
              <button className="fcc-register-btn" onClick={() => setRegisterOpen(true)}>
                <span className="fcc-register-btn-plus">+</span>
                고객 등록
              </button>
            </>
          }
        />

        {/* ── Status tabs ── */}
        <div className="fcdd-tabs fcc-status-tabs">
          {STATUS_TABS.map((t) => (
            <button
              key={t}
              type="button"
              className={`fcdd-tab${activeStatusTab === t ? ' active' : ''}`}
              onClick={() => setActiveStatusTab(t)}
            >
              {t === '즐겨찾기' ? '★ 즐겨찾기' : t}
              <span className="fcdd-tab-badge">{statusCounts[t] ?? 0}</span>
            </button>
          ))}
          <div className="fcc-status-tabs-end">
            <span className="fcc-today-call fcc-today-call--call">
              <img src={starIconUrl} alt="" className="fcc-today-call-icon" />
              <span className="fcc-today-call-label">AI 추천</span>
            </span>
            <span className="fcc-ai-hint">응답률·동선·이벤트 기반</span>
            <span className="fcc-today-call fcc-today-call--schedule">
              <span className="fcc-today-call-label">일정</span>
            </span>
            <span className="fcc-ai-hint">자동 관리 일정 도래</span>
          </div>
        </div>

        {/* ── Filter row ── */}
        <div className="fcc-filter-row">
          <div className="fcc-filter-search-wrap">
            <span className="fcc-filter-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-filter-search-input"
              placeholder="고객명, 전화번호 검색..."
              value={searchValue}
              onChange={(e) => setSearchValue(e.target.value)}
            />
          </div>
          <FcSelect
            className="fcc-filter-select"
            value={dbTypeFilter}
            onChange={setDbTypeFilter}
            options={[...DB_TYPE_FILTERS]}
          />
          <FcSelect
            className="fcc-filter-select"
            value={sortOption}
            onChange={(v) => setSortOption(v as SortOption)}
            options={[...SORT_OPTIONS]}
          />
          <button
            type="button"
            onClick={() => setAdvancedOpen((v) => !v)}
            style={{
              padding: '0 14px',
              height: 42,
              borderRadius: 10,
              border: '1px solid var(--border-input)',
              background: advancedActive ? 'var(--accent-light, rgba(105,89,244,0.10))' : 'transparent',
              color: advancedActive ? 'var(--accent)' : 'var(--text-primary)',
              fontSize: 14,
              fontWeight: 500,
              cursor: 'pointer',
              display: 'inline-flex',
              alignItems: 'center',
              gap: 6,
              whiteSpace: 'nowrap',
            }}
          >
            <span>고급 필터</span>
            {advancedActive && (
              <span
                style={{
                  background: 'var(--accent)',
                  color: '#fff',
                  borderRadius: 10,
                  fontSize: 11,
                  fontWeight: 700,
                  padding: '0 6px',
                  minWidth: 18,
                  height: 18,
                  display: 'inline-flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                {tagFilters.length + (registeredFrom || registeredTo ? 1 : 0)}
              </span>
            )}
            <span
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                justifyContent: 'center',
                transform: advancedOpen ? 'rotate(180deg)' : 'none',
                transition: 'transform 0.15s',
              }}
            >
              <ChevronDownIcon size={14} />
            </span>
          </button>
        </div>

        {/* ── 고급 필터 expand ── */}
        {advancedOpen && (
          <div
            style={{
              marginTop: 8,
              marginBottom: 20,
              padding: 16,
              background: 'var(--bg-elev-1, var(--bg-input))',
              border: '1px solid var(--border-input)',
              borderRadius: 10,
              display: 'flex',
              flexDirection: 'column',
              gap: 14,
            }}
          >
            {/* 다중 태그 */}
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, marginBottom: 8 }}>
                태그 (여러 개 추가 가능 — OR 검색)
              </label>
              <div style={{ display: 'flex', gap: 6 }}>
                <input
                  type="text"
                  value={tagInput}
                  onChange={(e) => setTagInput(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter' && !e.nativeEvent.isComposing) {
                      e.preventDefault();
                      addTagFilter();
                    }
                  }}
                  placeholder="태그 입력 후 Enter 또는 추가"
                  style={{
                    flex: 1,
                    height: 36,
                    padding: '0 12px',
                    background: 'var(--bg-input)',
                    border: '1px solid var(--border-input)',
                    borderRadius: 8,
                    color: 'var(--text-primary)',
                    fontSize: 14,
                    outline: 'none',
                  }}
                />
                <button
                  type="button"
                  onClick={addTagFilter}
                  style={{
                    padding: '0 16px',
                    height: 36,
                    background: 'var(--accent)',
                    color: '#fff',
                    border: 'none',
                    borderRadius: 8,
                    fontSize: 13,
                    fontWeight: 600,
                    cursor: 'pointer',
                  }}
                >
                  추가
                </button>
              </div>
              {tagFilters.length > 0 && (
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, marginTop: 8 }}>
                  {tagFilters.map((t) => (
                    <span
                      key={t}
                      style={{
                        display: 'inline-flex',
                        alignItems: 'center',
                        gap: 4,
                        padding: '4px 10px',
                        background: 'var(--accent-light, rgba(105,89,244,0.12))',
                        color: 'var(--accent)',
                        borderRadius: 12,
                        fontSize: 12,
                        fontWeight: 600,
                      }}
                    >
                      #{t}
                      <button
                        type="button"
                        onClick={() => removeTagFilter(t)}
                        aria-label={`${t} 제거`}
                        style={{
                          background: 'transparent',
                          border: 'none',
                          cursor: 'pointer',
                          color: 'inherit',
                          padding: 0,
                          fontSize: 14,
                          lineHeight: 1,
                        }}
                      >
                        ×
                      </button>
                    </span>
                  ))}
                </div>
              )}
            </div>

            {/* 등록일 범위 */}
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, marginBottom: 8 }}>
                등록일 범위
              </label>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
                <input
                  type="date"
                  value={registeredFrom}
                  onChange={(e) => setRegisteredFrom(e.target.value)}
                  style={dateInputStyle}
                />
                <span style={{ color: 'var(--text-muted)' }}>~</span>
                <input
                  type="date"
                  value={registeredTo}
                  onChange={(e) => setRegisteredTo(e.target.value)}
                  style={dateInputStyle}
                />
                <div style={{ display: 'flex', gap: 6, marginLeft: 8 }}>
                  {([['오늘', 1], ['7일', 7], ['30일', 30], ['90일', 90]] as const).map(([label, d]) => (
                    <button
                      key={label}
                      type="button"
                      onClick={() => quickDays(d)}
                      style={quickBtnStyle}
                    >
                      {label}
                    </button>
                  ))}
                </div>
              </div>
            </div>

            {/* 초기화 */}
            {advancedActive && (
              <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
                <button
                  type="button"
                  onClick={resetAdvanced}
                  style={{
                    padding: '6px 14px',
                    background: 'transparent',
                    border: '1px solid var(--border-input)',
                    borderRadius: 6,
                    color: 'var(--text-muted)',
                    fontSize: 12,
                    cursor: 'pointer',
                  }}
                >
                  필터 초기화
                </button>
              </div>
            )}
          </div>
        )}

        {/* ── Table ── */}
        <div className="fcc-table-wrap">
          <div className="fcc-table-scroll">
          <table className="fcc-table">
            <colgroup>
              <col style={{ width: '9%' }} />
              <col style={{ width: '11%' }} />
              <col style={{ width: '11%' }} />
              <col style={{ width: '9%' }} />
              <col style={{ width: '8%' }} />
              <col style={{ width: '15%' }} />
              <col style={{ width: '9%' }} />
              <col style={{ width: '7%' }} />
              <col style={{ width: '7%' }} />
              <col style={{ width: '10%' }} />
              <col style={{ width: '4%' }} />
            </colgroup>
            <thead>
              <tr>
                <th className="fcc-th">고객명</th>
                <th className="fcc-th">태그</th>
                <th className="fcc-th">등록일</th>
                <th className="fcc-th">연락처</th>
                <th className="fcc-th">지역</th>
                <th className="fcc-th">주소</th>
                <th className="fcc-th">DB 유형</th>
                <th className="fcc-th">상태</th>
                <th className="fcc-th">오늘 연락</th>
                <th className="fcc-th">최근 접촉일</th>
                <th className="fcc-th">관리</th>
              </tr>
            </thead>
            <tbody>
              {!loading && customers.length === 0 && (
                <tr>
                  <td colSpan={11} className="fcc-td" style={{ textAlign: 'center', padding: 48, color: 'var(--text-muted)' }}>
                    조회된 고객이 없습니다.
                  </td>
                </tr>
              )}
              {customers.map((customer) => (
                <tr
                  key={customer.id}
                  className="fcc-tr"
                  onClick={() => openDetail(customer)}
                >
                  <td className="fcc-td fcc-td--name">
                    <div className="fcc-name-main">{customer.name}</div>
                    <div className="fcc-name-sub">{customer.age ?? '-'}세, {customer.gender}</div>
                  </td>
                  <td className="fcc-td">
                    <div className="fcc-tags">
                      {customer.tags.slice(0, 2).map((t) => (
                        <span key={t} className="fcc-tag">#{t}</span>
                      ))}
                      {customer.tags.length > 2 && (
                        <span className="fcc-tag">+{customer.tags.length - 2}</span>
                      )}
                    </div>
                  </td>
                  <td className="fcc-td fcc-td--mono">{customer.registeredAt}</td>
                  <td className="fcc-td fcc-td--mono">{customer.phone}</td>
                  <td className="fcc-td" title={customer.region ?? ''}>
                    {customer.region || '-'}
                  </td>
                  <td className="fcc-td fcc-td--address" title={customer.address}>
                    {customer.address || '-'}
                  </td>
                  <td className="fcc-td fcc-td--dbtype">{customer.dbTypeLabel}</td>
                  <td className="fcc-td">
                    <span className={`fcc-status-badge fcc-status-badge--${
                      customer.progressStatus === '대기' ? 'wait'
                      : customer.progressStatus === '진행' ? 'progress'
                      : customer.progressStatus === '계약' ? 'contract'
                      : 'cancel'
                    }`}>{customer.progressStatus}</span>
                  </td>
                  <td className="fcc-td">
                    {aiLoadingIds.has(customer.id) ? (
                      <span className="fcc-today-call-empty" style={{ opacity: 0.6 }}>
                        AI 분석 중...
                      </span>
                    ) : customer.todayContact === '-' ? (
                      <span className="fcc-today-call-empty">-</span>
                    ) : (
                      <span className={`fcc-today-call fcc-today-call--${
                        customer.todayContact === '일정' ? 'schedule' : 'call'
                      }`}>
                        {customer.todayContact !== '일정' && (
                          <img src={starIconUrl} alt="" className="fcc-today-call-icon" />
                        )}
                        <span className="fcc-today-call-label">{customer.todayContact}</span>
                      </span>
                    )}
                  </td>
                  <td className="fcc-td fcc-td--mono">{customer.recentContactAt ?? '-'}</td>
                  <td className="fcc-td fcc-td--center">
                    <div className="fcc-row-actions" onClick={(e) => e.stopPropagation()}>
                      <button
                        className="fcc-delete-btn"
                        type="button"
                        aria-label="삭제"
                        onClick={(e) => handleDelete(e, customer.id, customer.name)}
                      >
                        <TrashIcon size={18} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          </div>

          {/* Table footer */}
          <div className="fcc-table-footer">
            <span className="fcc-total-label">
              전체 <strong>{totalElements.toLocaleString()}명</strong>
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
