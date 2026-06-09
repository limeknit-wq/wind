import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronDownIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  SearchIcon,
} from '../../components/shared/icons';
import { PlannerPageHeader } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerEducationProductListItem,
  PlannerEducationType,
} from '../../types';

/* ── Types ── */
interface TagBadge {
  label: string;
  type: 'best' | 'new' | 'premium' | 'live' | 'special';
}

const PAGE_SIZE = 8;

/* 태그 문자열 → 뱃지 타입 매핑 (대소문자 무시). 알려진 라벨 외에는 special 로. */
function mapTagToBadge(raw: string): TagBadge {
  const k = raw.trim().toLowerCase();
  if (k === 'best' || k === '베스트') return { label: 'BEST', type: 'best' };
  if (k === 'new' || k === '신규') return { label: 'NEW', type: 'new' };
  if (k === 'premium' || k === '프리미엄') return { label: 'PREMIUM', type: 'premium' };
  if (k === 'live' || k === '라이브') return { label: 'LIVE', type: 'live' };
  return { label: raw, type: 'special' };
}

function formatPrice(item: PlannerEducationProductListItem): string {
  const p = item.discountPrice ?? item.originalPrice;
  if (p == null || p === 0) return '무료';
  return `${p.toLocaleString('ko-KR')}원`;
}

/* ── Tag Badge Component ── */
function TagBadgeEl({ tag }: { tag: TagBadge }) {
  return (
    <span className={`fce-tag fce-tag--${tag.type}`}>
      {(tag.type === 'best' || tag.type === 'live') && (
        <span className="fce-tag-dot" />
      )}
      {tag.label}
    </span>
  );
}

/* ── Popular Course Card ── */
function PopularCard({
  item,
  badges,
  typeLabel,
  onClick,
}: {
  item: PlannerEducationProductListItem;
  badges: TagBadge[];
  typeLabel?: string;
  onClick: () => void;
}) {
  const thumb = item.thumbnailUrl || '/education/edu_pop_1.png';
  const current = item.discountPrice ?? item.originalPrice ?? 0;
  const hasDiscount = item.originalPrice != null
    && item.discountPrice != null
    && item.originalPrice > item.discountPrice;
  const discountPercent = hasDiscount
    ? Math.round(((item.originalPrice! - item.discountPrice!) / item.originalPrice!) * 100)
    : null;
  return (
    <div className="fce-pop-card" onClick={onClick}>
      <div className="fce-pop-thumb">
        <img src={thumb} alt={item.title} className="fce-pop-thumb-img" />
        <div className="fce-pop-gradient" />
        {badges.length > 0 && (
          <div className="fce-pop-badges">
            {badges.map((t, i) => <TagBadgeEl key={i} tag={t} />)}
          </div>
        )}
      </div>
      <div className="fce-pop-body">
        <div className="fce-pop-info">
          <h3 className="fce-pop-title">{item.title}</h3>
          <div className="fce-pop-meta">
            {typeLabel && <span className="fce-pop-instructor">{typeLabel}</span>}
            {typeLabel && item.level && <span className="fce-pop-sep" />}
            {item.level && <span className="fce-pop-level">{item.level}</span>}
          </div>
        </div>
        <div className="fce-pop-price-row">
          {hasDiscount && (
            <div className="fce-pop-price-original">
              <span className="fce-pop-discount">{discountPercent}%</span>
              <span className="fce-pop-original-amount">
                {item.originalPrice!.toLocaleString('ko-KR')}원
              </span>
            </div>
          )}
          <span className="fce-pop-price">
            {current === 0 ? '무료' : `${current.toLocaleString('ko-KR')}원`}
          </span>
        </div>
      </div>
    </div>
  );
}

/* ── Recommend Card (현재는 카탈로그 상위 3건을 추천으로 노출) ── */
function RecommendCard({
  item,
  typeLabel,
  onClick,
}: {
  item: PlannerEducationProductListItem;
  typeLabel?: string;
  onClick: () => void;
}) {
  const thumb = item.thumbnailUrl || '/education/edu_my_1.png';
  const firstTag = item.tags?.[0];
  return (
    <div className="fce-rec-card" onClick={onClick} style={{ cursor: 'pointer' }}>
      <div className="fce-rec-thumb">
        <img src={thumb} alt={item.title} className="fce-rec-thumb-img" />
        <div className="fce-rec-thumb-overlay" />
      </div>
      <div className="fce-rec-body">
        <div className="fce-rec-title-area">
          {firstTag && <TagBadgeEl tag={mapTagToBadge(firstTag)} />}
          <h3 className="fce-rec-title">{item.title}</h3>
        </div>
        <div className="fce-rec-meta-area">
          <div className="fce-rec-meta">
            {typeLabel && <span className="fce-rec-instructor">{typeLabel}</span>}
            {typeLabel && item.level && <span className="fce-rec-sep">·</span>}
            {item.level && <span className="fce-rec-level">{item.level}</span>}
          </div>
        </div>
      </div>
    </div>
  );
}

/* ── 수강권 등록 모달 (수강권 기능은 백엔드 미구현, mock 유지) ── */
interface Ticket {
  id: string;
  code: string;
  type: string;
  expiresAt: string;
  status: '활성' | '만료' | '사용완료';
}

function TicketModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const [ticketCode, setTicketCode] = useState('');
  const [tickets] = useState<Ticket[]>([
    { id: '1', code: 'EDU-2024-A001', type: '개인 수강권', expiresAt: '2025-06-30', status: '활성' },
    { id: '2', code: 'EDU-2024-B010', type: '단체 수강권', expiresAt: '2025-03-15', status: '만료' },
  ]);

  if (!open) return null;

  return (
    <div
      className="fce-ticket-modal-overlay"
      onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}
    >
      <div className="fce-ticket-modal">
        <div className="fce-ticket-modal-header">
          <h3>수강권 등록</h3>
          <button className="fce-ticket-modal-close" onClick={onClose} aria-label="닫기">
            <span className="material-symbols-rounded" style={{ fontSize: 20 }}>close</span>
          </button>
        </div>

        <div className="fce-ticket-input-row">
          <input
            className="fce-ticket-input"
            type="text"
            placeholder="수강권 코드를 입력하세요"
            value={ticketCode}
            onChange={(e) => setTicketCode(e.target.value)}
          />
          <button className="fce-ticket-register-btn">등록하기</button>
        </div>

        <div className="fce-ticket-list">
          <div className="fce-ticket-list-header">
            <span>코드</span>
            <span>유형</span>
            <span>만료일</span>
            <span>상태</span>
          </div>
          {tickets.map((t) => (
            <div key={t.id} className="fce-ticket-list-row">
              <span className="fce-ticket-code">{t.code}</span>
              <span>{t.type}</span>
              <span>{t.expiresAt}</span>
              <span className={`fce-ticket-status fce-ticket-status--${t.status === '활성' ? 'active' : 'expired'}`}>{t.status}</span>
            </div>
          ))}
        </div>

        <div className="fce-ticket-modal-footer">
          <button className="fce-ticket-close-btn" onClick={onClose}>닫기</button>
        </div>
      </div>
    </div>
  );
}

/* ── Main Component ── */
export default function PlannerEducation() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const userName = user?.name || '회원';
  const [types, setTypes] = useState<PlannerEducationType[]>([]);
  const [activeTypeCode, setActiveTypeCode] = useState<string>(''); // '' = 전체
  const [searchQuery, setSearchQuery] = useState('');
  const [searchKeyword, setSearchKeyword] = useState(''); // 서버 전송용 (Enter 시 갱신)
  const [ticketOpen, setTicketOpen] = useState(false);
  const [recommends, setRecommends] = useState<PlannerEducationProductListItem[]>([]);
  const [banners, setBanners] = useState<PlannerEducationProductListItem[]>([]);
  const [bannerIdx, setBannerIdx] = useState(0);
  const [items, setItems] = useState<PlannerEducationProductListItem[]>([]);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // 카테고리 로드
  useEffect(() => {
    plannerApi.education.listTypes()
      .then((res) => setTypes(res.data))
      .catch(() => setTypes([]));
  }, []);

  // 카탈로그 로드 (typeCode/keyword/page 변경 시)
  useEffect(() => {
    setLoading(true);
    setError(null);
    plannerApi.education.list({
      typeCode: activeTypeCode || undefined,
      keyword: searchKeyword || undefined,
      page: currentPage,
      size: PAGE_SIZE,
    })
      .then((res) => {
        setItems(res.data.content);
        setTotalPages(res.data.totalPages);
      })
      .catch((e) => setError(e instanceof Error ? e.message : '강의 목록을 불러오지 못했습니다.'))
      .finally(() => setLoading(false));
  }, [activeTypeCode, searchKeyword, currentPage]);

  // 추천: 첫 페이지 상위 3건 (필터 없는 카탈로그 기준)
  useEffect(() => {
    plannerApi.education.list({ page: 0, size: 3 })
      .then((res) => setRecommends(res.data.content))
      .catch(() => setRecommends([]));
  }, []);

  // 배너: 전체 카탈로그에서 bannerVisible='T' + bannerUrl 있는 코스만 추림
  useEffect(() => {
    plannerApi.education.list({ page: 0, size: 100 })
      .then((res) => {
        const list = res.data.content.filter(
          (c) => c.bannerVisible === 'T' && c.bannerUrl && c.bannerUrl.length > 0,
        );
        setBanners(list);
        setBannerIdx(0);
      })
      .catch(() => setBanners([]));
  }, []);

  // 자동 회전 (5초). 단일 배너면 회전 안 함.
  useEffect(() => {
    if (banners.length <= 1) return;
    const timer = setInterval(() => {
      setBannerIdx((i) => (i + 1) % banners.length);
    }, 5000);
    return () => clearInterval(timer);
  }, [banners.length]);

  const handleCategoryClick = (code: string) => {
    setActiveTypeCode(code);
    setCurrentPage(0);
  };

  const handleSearchSubmit = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      setSearchKeyword(searchQuery.trim());
      setCurrentPage(0);
    }
  };

  // 페이지네이션 버튼 목록 (간단 — 현재±2 + 처음/끝)
  const pageButtons = useMemo<(number | string)[]>(() => {
    if (totalPages <= 1) return [];
    const out: (number | string)[] = [];
    const last = totalPages - 1;
    const win = 2;
    for (let i = 0; i <= last; i++) {
      if (i === 0 || i === last || (i >= currentPage - win && i <= currentPage + win)) {
        out.push(i);
      } else if (out[out.length - 1] !== '...') {
        out.push('...');
      }
    }
    return out;
  }, [totalPages, currentPage]);

  return (
    <div className="fce-page">
      <TicketModal open={ticketOpen} onClose={() => setTicketOpen(false)} />

      <div className="fce-content">
        <PlannerPageHeader
          title={<>교육 / 특강 <span className="fce-beta">BETA</span></>}
          subtitle="보험 전문가를 위한 초격차 프리미엄 강의 콘텐츠"
          rightAction={
            <div className="fce-header-btns">
              <button className="fce-classroom-btn" onClick={() => navigate('/planner/education/my-classroom')}>
                <img className="fce-classroom-btn-icon" src="/education/my_class.svg" alt="" />
                나의 강의실
              </button>
              <button className="fcc-register-btn" onClick={() => setTicketOpen(true)}>
                <span className="fcc-register-btn-plus">+</span>
                수강권 등록
              </button>
            </div>
          }
        />

        {/* ── Featured Banner (배너 노출 ON 인 코스만 carousel) ── */}
        {banners.length > 0 && (
          <div className="fce-banner-wrap" style={{ position: 'relative' }}>
            <button
              type="button"
              className="fce-banner"
              aria-label={banners[bannerIdx].title}
              onClick={() => navigate(`/planner/education/${banners[bannerIdx].id}`)}
            >
              <img
                className="fce-banner-img"
                src={banners[bannerIdx].bannerUrl ?? ''}
                alt={banners[bannerIdx].title}
              />
            </button>
            {banners.length > 1 && (
              <div
                style={{
                  position: 'absolute',
                  bottom: 12,
                  left: 0,
                  right: 0,
                  display: 'flex',
                  justifyContent: 'center',
                  gap: 6,
                  pointerEvents: 'none',
                }}
              >
                {banners.map((_, i) => (
                  <button
                    key={i}
                    type="button"
                    aria-label={`배너 ${i + 1}`}
                    onClick={() => setBannerIdx(i)}
                    style={{
                      width: i === bannerIdx ? 18 : 8,
                      height: 8,
                      borderRadius: 4,
                      background: i === bannerIdx ? 'rgba(255,255,255,0.95)' : 'rgba(255,255,255,0.5)',
                      border: 'none',
                      cursor: 'pointer',
                      transition: 'width 0.2s',
                      pointerEvents: 'auto',
                    }}
                  />
                ))}
              </div>
            )}
          </div>
        )}

        {/* ── 맞춤 추천 ── */}
        {recommends.length > 0 && (
          <div className="fce-rec-section">
            <div className="fce-rec-header">
              <h2 className="fce-section-title">
                <img className="fce-rec-star" src="/education/star.svg" alt="" />
                {userName}님을 위한 맞춤 추천
              </h2>
            </div>
            <div className="fce-rec-cards">
              {recommends.map((c) => (
                <RecommendCard
                  key={c.id}
                  item={c}
                  typeLabel={types.find((t) => t.code === c.typeCode)?.label}
                  onClick={() => navigate(`/planner/education/${c.id}`)}
                />
              ))}
            </div>
          </div>
        )}

        {/* ── 전체 강의 ── */}
        <div className="fce-pop-section">
          <h2 className="fce-section-title">전체 강의</h2>

          {/* Filter toolbar */}
          <div className="fce-pop-toolbar">
            <div className="fce-pop-toolbar-inner">
              <div className="fce-cat-chips">
                <button
                  className={`fce-cat-chip${activeTypeCode === '' ? ' fce-cat-chip--active' : ''}`}
                  onClick={() => handleCategoryClick('')}
                >
                  전체
                </button>
                {types.map((t) => (
                  <button
                    key={t.code}
                    className={`fce-cat-chip${activeTypeCode === t.code ? ' fce-cat-chip--active' : ''}`}
                    onClick={() => handleCategoryClick(t.code)}
                  >
                    {t.label}
                  </button>
                ))}
              </div>
              <div className="fce-pop-toolbar-right">
                <div className="fce-sort-btn">
                  <span>인기순</span>
                  <ChevronDownIcon size={21} />
                </div>
                <div className="fce-sort-btn">
                  <span>수준별</span>
                  <ChevronDownIcon size={21} />
                </div>
                <div className="fce-pop-search-wrap">
                  <SearchIcon />
                  <input
                    type="text"
                    className="fce-pop-search-input"
                    placeholder="강의명, 강사명 검색 (Enter)"
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    onKeyDown={handleSearchSubmit}
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Course grid */}
          {loading ? (
            <div className="fce-empty">
              <p>강의 목록을 불러오는 중...</p>
            </div>
          ) : error ? (
            <div className="fce-empty">
              <p style={{ color: 'var(--color-danger)' }}>{error}</p>
            </div>
          ) : items.length > 0 ? (
            <div className="fce-pop-grid">
              {items.map((c) => (
                <PopularCard
                  key={c.id}
                  item={c}
                  badges={c.tags.map(mapTagToBadge)}
                  typeLabel={types.find((t) => t.code === c.typeCode)?.label}
                  onClick={() => navigate(`/planner/education/${c.id}`)}
                />
              ))}
            </div>
          ) : (
            <div className="fce-empty">
              <p>해당 조건에 맞는 강의가 없습니다.</p>
            </div>
          )}

          {/* Pagination */}
          {pageButtons.length > 0 && (
            <div className="fce-pagination">
              <button
                className="fce-page-btn fce-page-btn--nav"
                onClick={() => currentPage > 0 && setCurrentPage(currentPage - 1)}
                disabled={currentPage === 0}
              >
                <ChevronLeftIcon />
              </button>
              {pageButtons.map((p, i) =>
                typeof p === 'number' ? (
                  <button
                    key={i}
                    className={`fce-page-btn${p === currentPage ? ' fce-page-btn--active' : ''}`}
                    onClick={() => setCurrentPage(p)}
                  >
                    {p + 1}
                  </button>
                ) : (
                  <span key={i} className="fce-page-btn fce-page-btn--ellipsis">...</span>
                )
              )}
              <button
                className="fce-page-btn fce-page-btn--nav"
                onClick={() => currentPage < totalPages - 1 && setCurrentPage(currentPage + 1)}
                disabled={currentPage >= totalPages - 1}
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
