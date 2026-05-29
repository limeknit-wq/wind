import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerNewsListItem } from '../../types';

const PAGE_SIZE = 12;
const CHUNK_SIZE = 10;     // 페이지네이션에 한 번에 보이는 페이지 버튼 개수
const CATEGORY_TABS = ['전체', '보험', '금융', '경제'] as const;
type CategoryTab = typeof CATEGORY_TABS[number];

function formatDate(iso: string | null): string {
  if (!iso) return '';
  return iso.slice(0, 10).replace(/-/g, '.');
}

/** ChevronLeftIcon path 2개를 한 SVG에 — << 모양, 단일 chevron과 동일 크기/굵기 */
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

export default function PlannerNews() {
  const navigate = useNavigate();
  const [items, setItems] = useState<PlannerNewsListItem[]>([]);
  const [page, setPage] = useState(0);          // 0-based
  const [totalPages, setTotalPages] = useState(1);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [category, setCategory] = useState<CategoryTab>('전체');

  // 탭 변경 시 페이지 0 으로
  useEffect(() => { setPage(0); }, [category]);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    plannerApi.news.getList({
      page,
      size: PAGE_SIZE,
      keyword: category === '전체' ? undefined : category,
    })
      .then((res) => {
        if (cancelled) return;
        setItems(res.data.content);
        setTotalPages(Math.max(1, res.data.totalPages));
        setError(null);
      })
      .catch((err) => {
        if (cancelled) return;
        setError(err?.message ?? '뉴스를 불러오지 못했습니다.');
      })
      .finally(() => {
        if (cancelled) return;
        setIsLoading(false);
      });
    return () => { cancelled = true; };
  }, [page, category]);

  const currentPage1 = page + 1;
  const chunkStart = Math.floor(page / CHUNK_SIZE) * CHUNK_SIZE;        // 0-based 청크 첫 페이지
  const chunkEnd = Math.min(chunkStart + CHUNK_SIZE - 1, totalPages - 1); // 0-based 청크 끝 페이지
  const showChunkNav = totalPages > CHUNK_SIZE;
  const hasPrevChunk = chunkStart > 0;
  const hasNextChunk = chunkEnd + 1 < totalPages;
  const isFirstPage = page === 0;
  const isLastPage = page === totalPages - 1;
  const displayPages: number[] = [];
  for (let p = chunkStart; p <= chunkEnd; p++) displayPages.push(p + 1);

  return (
    <div className="fcn-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '주요 소식 & 공지사항', onClick: () => navigate('/planner/notice') },
          { label: '뉴스' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcn-content">
        <PlannerPageHeader
          title="뉴스"
          subtitle="보험 관련 주요 뉴스를 모아 확인하세요."
        />

        {/* 카테고리 탭 (고객관리 fcdd-tabs 패턴) */}
        <div className="fcdd-tabs fcnews-tabs">
          {CATEGORY_TABS.map((t) => (
            <button
              key={t}
              type="button"
              className={`fcdd-tab${category === t ? ' active' : ''}`}
              onClick={() => setCategory(t)}
            >
              {t}
            </button>
          ))}
        </div>

        <div className="fcnews-list">
          {isLoading && <div className="fcnews-empty">불러오는 중...</div>}
          {!isLoading && error && <div className="fcnews-empty">{error}</div>}
          {!isLoading && !error && items.length === 0 && (
            <div className="fcnews-empty">표시할 뉴스가 없습니다.</div>
          )}
          {!isLoading && !error && items.map((item) => (
            <article
              key={item.id}
              className="fcnews-card"
              onClick={() => {
                if (item.externalUrl) {
                  window.open(item.externalUrl, '_blank', 'noopener,noreferrer');
                }
              }}
              style={item.externalUrl ? { cursor: 'pointer' } : undefined}
            >
              <div
                className="fcnews-thumb"
                style={
                  item.thumbnailUrl
                    ? { backgroundImage: `url(${item.thumbnailUrl})` }
                    : { background: 'linear-gradient(135deg, #e2e8f0, #cbd5e1)' }
                }
                aria-hidden="true"
              />
              <div className="fcnews-body">
                <div className="fcnews-meta">
                  {item.source && <span className="fcnews-source">{item.source}</span>}
                  <span className="fcnews-date">{formatDate(item.publishedAt ?? item.registeredAt)}</span>
                </div>
                <h3 className="fcnews-title">{item.title}</h3>
              </div>
            </article>
          ))}
        </div>

        {!isLoading && !error && totalPages > 1 && (
          <div className="fce-pagination">
            {showChunkNav && (
              <>
                <button
                  type="button"
                  className="fce-page-btn fce-page-btn--nav"
                  disabled={isFirstPage}
                  onClick={() => setPage(0)}
                  aria-label="첫 페이지"
                >
                  <DoubleChevronLeftIcon />
                </button>
                <button
                  type="button"
                  className="fce-page-btn fce-page-btn--nav"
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
                className={`fce-page-btn${p === currentPage1 ? ' fce-page-btn--active' : ''}`}
                onClick={() => setPage(p - 1)}
              >
                {p}
              </button>
            ))}
            {showChunkNav && (
              <>
                <button
                  type="button"
                  className="fce-page-btn fce-page-btn--nav"
                  disabled={!hasNextChunk}
                  onClick={() => setPage(chunkEnd + 1)}
                  aria-label="다음 10 페이지"
                >
                  <ChevronRightIcon />
                </button>
                <button
                  type="button"
                  className="fce-page-btn fce-page-btn--nav"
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
  );
}
