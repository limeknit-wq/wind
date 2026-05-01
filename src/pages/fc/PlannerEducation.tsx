import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
type Category = '전체' | '상품 교육' | '세무/법인' | '영업 스킬' | 'DB 활용법';
type Level = '입문' | '중급' | '상급';

interface TagBadge {
  label: string;
  type: 'best' | 'new' | 'premium' | 'live' | 'special';
}

interface PopularCourse {
  id: number;
  img: string;
  tags: TagBadge[];
  title: string;
  instructor: string;
  level: Level;
  price: string;
  categoryBadge: string;
}

interface RecommendCourse {
  id: number;
  img: string;
  tag: string;
  tagType: 'class' | 'status';
  title: string;
  instructor: string;
  level: string;
}

/* ── Static Data ── */
const CATEGORIES: Category[] = ['전체', '상품 교육', '세무/법인', '영업 스킬', 'DB 활용법'];

const RECOMMEND_COURSES: RecommendCourse[] = [
  {
    id: 1,
    img: '/education/edu_my_1.png',
    tag: '필수 추천',
    tagType: 'class',
    title: '보험 영업 첫걸음: 마인드셋과 기본기',
    instructor: '정멘탈',
    level: '입문',
  },
  {
    id: 2,
    img: '/education/edu_my_2.png',
    tag: '화법 마스터',
    tagType: 'status',
    title: '고객 유형별 상담 스크립트 10선',
    instructor: '이영업',
    level: '입문',
  },
  {
    id: 3,
    img: '/education/edu_my_3.png',
    tag: '약관 분석',
    tagType: 'status',
    title: '핵심 특약 분석 및 설계 실습',
    instructor: '박데이터',
    level: '입문',
  },
];

const POPULAR_COURSES: PopularCourse[] = [
  {
    id: 1,
    img: '/education/edu_pop_1.png',
    tags: [
      { label: 'BEST', type: 'best' },
      { label: 'NEW', type: 'new' },
    ],
    title: '2024년 실손보험 개정 약관 완벽 분석',
    instructor: '이영업 강사',
    level: '중급',
    price: '49,500원',
    categoryBadge: '상품 교육',
  },
  {
    id: 2,
    img: '/education/edu_pop_2.png',
    tags: [{ label: 'PREMIUM', type: 'premium' }],
    title: 'CEO 플랜 및 법인 컨설팅 심화과정',
    instructor: '최고수 전문가',
    level: '상급',
    price: '49,500원',
    categoryBadge: '세무/법인',
  },
  {
    id: 3,
    img: '/education/edu_pop_3.png',
    tags: [{ label: 'LIVE', type: 'live' }],
    title: '거절 처리를 위한 마인드셋 & 화법',
    instructor: '박데이터 팀장',
    level: '입문',
    price: '49,500원',
    categoryBadge: '영업 스킬',
  },
  {
    id: 4,
    img: '/education/edu_pop_4.png',
    tags: [{ label: '기획특강', type: 'special' }],
    title: 'SNS를 활용한 보험 마케팅 전략',
    instructor: '이마케팅 실장',
    level: '중급',
    price: '49,500원',
    categoryBadge: '영업 스킬',
  },
  {
    id: 5,
    img: '/education/edu_my_1.png',
    tags: [],
    title: '알기 쉬운 자동차 보험 보상 실무',
    instructor: '최보상 손해사정사',
    level: '입문',
    price: '145,000원',
    categoryBadge: '상품 교육',
  },
  {
    id: 6,
    img: '/education/edu_pop_5.png',
    tags: [],
    title: '변액보험 펀드 관리 기초',
    instructor: '김재무 설계사',
    level: '입문',
    price: '69,000원',
    categoryBadge: '상품 교육',
  },
  {
    id: 7,
    img: '/education/edu_my_3.png',
    tags: [],
    title: '고객의 마음을 여는 스토리텔링 화법',
    instructor: '박데이터 팀장',
    level: '입문',
    price: '24,500원',
    categoryBadge: '영업 스킬',
  },
  {
    id: 8,
    img: '/education/edu_my_2.png',
    tags: [],
    title: 'DB 효율 200% 높이는 컨택 노하우',
    instructor: '박데이터 팀장',
    level: '입문',
    price: '무료',
    categoryBadge: 'DB 활용법',
  },
];

/* ── Inline SVG Icons (Figma filled style) ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
      <path d="M15.5 14h-.79l-.28-.27A6.47 6.47 0 0016 9.5 6.5 6.5 0 109.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z" />
    </svg>
  );
}

function PlayIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
      <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 14.5v-9l6 4.5-6 4.5z" />
    </svg>
  );
}

function ShieldCheckIcon() {
  return (
    <svg width="12" height="15" viewBox="0 0 24 30" fill="currentColor">
      <path d="M12 1L2 5.5v6.5c0 7.1 4.27 13.74 10 15 5.73-1.26 10-7.9 10-15V5.5L12 1zm-2 20l-5-5 1.41-1.41L10 18.17l7.59-7.58L19 12l-9 9z" />
    </svg>
  );
}

function ClockIcon() {
  return (
    <svg width="15" height="15" viewBox="0 0 20 20" fill="currentColor">
      <path d="M9.99 0C4.47 0 0 4.48 0 10s4.47 10 9.99 10C15.52 20 20 15.52 20 10S15.52 0 9.99 0zM10 18c-4.42 0-8-3.58-8-8s3.58-8 8-8 8 3.58 8 8-3.58 8-8 8zm.5-13H9v6l5.25 3.15.75-1.23-4.5-2.67V5z" />
    </svg>
  );
}

function ChevronIcon() {
  return (
    <svg width="21" height="21" viewBox="0 0 24 24" fill="currentColor">
      <path d="M7.41 8.59L12 13.17l4.59-4.58L18 10l-6 6-6-6 1.41-1.41z" />
    </svg>
  );
}

function ArrowRightIcon() {
  return (
    <svg width="11" height="11" viewBox="0 0 24 24" fill="currentColor">
      <path d="M12 4l-1.41 1.41L16.17 11H4v2h12.17l-5.58 5.59L12 20l8-8-8-8z" />
    </svg>
  );
}

function ChevronLeftIcon() {
  return (
    <svg width="6" height="10" viewBox="0 0 8 13" fill="currentColor">
      <path d="M7.41 1.41L6 0 0 6.5 6 13l1.41-1.41L2.83 6.5l4.58-5.09z" />
    </svg>
  );
}

function ChevronRightIcon() {
  return (
    <svg width="6" height="10" viewBox="0 0 8 13" fill="currentColor">
      <path d="M.59 11.59L2 13l6-6.5L2 0 .59 1.41 5.17 6.5.59 11.59z" />
    </svg>
  );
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
function PopularCard({ course, onClick }: { course: PopularCourse; onClick: () => void }) {
  return (
    <div className="fce-pop-card" onClick={onClick}>
      <div className="fce-pop-thumb">
        <img src={course.img} alt={course.title} className="fce-pop-thumb-img" />
        <div className="fce-pop-gradient" />
        {course.tags.length > 0 && (
          <div className="fce-pop-badges">
            {course.tags.map((t, i) => <TagBadgeEl key={i} tag={t} />)}
          </div>
        )}
      </div>
      <div className="fce-pop-body">
        <div className="fce-pop-info">
          <h3 className="fce-pop-title">{course.title}</h3>
          <div className="fce-pop-meta">
            <span className="fce-pop-instructor">{course.instructor}</span>
            <span className="fce-pop-sep">|</span>
            <span className="fce-pop-level">{course.level}</span>
          </div>
        </div>
        <div className="fce-pop-price-row">
          <span className="fce-pop-price">{course.price}</span>
        </div>
      </div>
    </div>
  );
}

/* ── Recommend Card ── */
function RecommendCard({ course }: { course: RecommendCourse }) {
  return (
    <div className="fce-rec-card">
      <div className="fce-rec-thumb">
        <img src={course.img} alt={course.title} className="fce-rec-thumb-img" />
        <div className="fce-rec-thumb-overlay" />
      </div>
      <div className="fce-rec-body">
        <div className="fce-rec-title-area">
          <span className={`fce-rec-tag fce-rec-tag--${course.tagType}`}>{course.tag}</span>
          <h3 className="fce-rec-title">{course.title}</h3>
        </div>
        <div className="fce-rec-meta-area">
          <div className="fce-rec-meta">
            <span className="fce-rec-instructor">{course.instructor}</span>
            <span className="fce-rec-sep">|</span>
            <span className="fce-rec-level">{course.level}</span>
          </div>
        </div>
      </div>
    </div>
  );
}

/* ── 수강권 등록 모달 ── */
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
  const [activeCategory, setActiveCategory] = useState<Category>('전체');
  const [searchQuery, setSearchQuery] = useState('');
  const [ticketOpen, setTicketOpen] = useState(false);

  const filtered = POPULAR_COURSES.filter((c) => {
    const matchCat = activeCategory === '전체' || c.categoryBadge === activeCategory;
    const q = searchQuery.trim().toLowerCase();
    const matchSearch = q === '' || c.title.toLowerCase().includes(q) || c.instructor.toLowerCase().includes(q);
    return matchCat && matchSearch;
  });

  return (
    <div className="fce-page">
      <TicketModal open={ticketOpen} onClose={() => setTicketOpen(false)} />
      <div className="fce-content">

        {/* Page header */}
        <div className="fce-page-header">
          <div className="fce-page-header-left">
            <h1 className="fce-title">
              교육 / 특강 <span className="fce-beta">BETA</span>
            </h1>
            <p className="fce-subtitle">보험 전문가를 위한 초격차 프리미엄 강의 콘텐츠</p>
          </div>
          <div className="fce-header-btns">
            <button className="fce-header-btn fce-header-btn--ghost" onClick={() => navigate('/planner/education/my-classroom')}>
              나의 강의실
            </button>
            <button className="fce-header-btn fce-header-btn--primary" onClick={() => setTicketOpen(true)}>
              수강권 등록
            </button>
          </div>
        </div>

        {/* ── Featured Banner ── */}
        <div className="fce-hero">
          <div className="fce-hero-text">
            <span className="fce-hero-badge">HOT TREND</span>
            <h2 className="fce-hero-title">
              2024년 하반기<br />
              보험 세법 완전 정복 마스터 클래스
            </h2>
            <p className="fce-hero-desc">
              복잡한 세법 개정안을 고객에게 쉽게 설명하는 화법부터,<br />
              법인 컨설팅 실전 사례까지 한 번에 정리해드립니다.
            </p>
            <div className="fce-hero-bottom">
              <div className="fce-hero-meta">
                <div className="fce-hero-meta-item">
                  <span className="fce-hero-meta-icon">
                    <ShieldCheckIcon />
                  </span>
                  <span>김세무사 직강</span>
                </div>
                <div className="fce-hero-meta-item">
                  <span className="fce-hero-meta-icon">
                    <ClockIcon />
                  </span>
                  <span>총 12강 (5시간)</span>
                </div>
              </div>
              <button className="fce-hero-btn">
                강의 바로가기
                <ArrowRightIcon />
              </button>
            </div>
          </div>
          <div className="fce-hero-img-wrap">
            <div className="fce-hero-media">
              <img src="/education/edu_hero.png" alt="추천 강의 썸네일" className="fce-hero-img" />
              <div className="fce-hero-img-overlay" />
              <div className="fce-hero-play-badge">
                <PlayIcon />
                <span>미리보기 재생</span>
              </div>
            </div>
          </div>
        </div>

        {/* ── 맞춤 추천 ── */}
        <div className="fce-rec-section">
          <div className="fce-rec-header">
            <h2 className="fce-section-title">김설계님을 위한 맞춤 추천</h2>
          </div>
          <div className="fce-rec-cards">
            {RECOMMEND_COURSES.map((c) => <RecommendCard key={c.id} course={c} />)}
          </div>
        </div>

        {/* ── 인기 강의 ── */}
        <div className="fce-pop-section">
          <h2 className="fce-section-title">지금 뜨고 있는 인기 강의</h2>

          {/* Filter toolbar */}
          <div className="fce-pop-toolbar">
            <div className="fce-pop-toolbar-inner">
              <div className="fce-cat-chips">
                {CATEGORIES.map((cat) => (
                  <button
                    key={cat}
                    className={`fce-cat-chip${activeCategory === cat ? ' fce-cat-chip--active' : ''}`}
                    onClick={() => setActiveCategory(cat)}
                  >
                    {cat}
                  </button>
                ))}
              </div>
              <div className="fce-pop-toolbar-right">
                <div className="fce-sort-btn">
                  <span>인기순</span>
                  <ChevronIcon />
                </div>
                <div className="fce-sort-btn">
                  <span>수준별</span>
                  <ChevronIcon />
                </div>
                <div className="fce-pop-search-wrap">
                  <SearchIcon />
                  <input
                    type="text"
                    className="fce-pop-search-input"
                    placeholder="강의명, 강사명 검색"
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Course grid */}
          {filtered.length > 0 ? (
            <div className="fce-pop-grid">
              {filtered.map((c) => (
                <PopularCard
                  key={c.id}
                  course={c}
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
          <div className="fce-pagination">
            <button className="fce-page-btn fce-page-btn--nav"><ChevronLeftIcon /></button>
            {[1, 2, 3, '...', 12].map((p, i) => (
              <button key={i} className={`fce-page-btn${p === 1 ? ' fce-page-btn--active' : ''}`}>
                {p}
              </button>
            ))}
            <button className="fce-page-btn fce-page-btn--nav"><ChevronRightIcon /></button>
          </div>
        </div>
      </div>
    </div>
  );
}
