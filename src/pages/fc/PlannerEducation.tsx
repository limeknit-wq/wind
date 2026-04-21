import { useState } from 'react';

/* ── Types ── */
type Category = '전체' | '상품 교육' | '세무/법인' | '영업 스킬' | 'DB 활용법';
type Level = '입문' | '중급' | '고급' | '하급';
type PriceType = '유료 강의' | '무료 공개' | '기획특강';

interface PopularCourse {
  id: number;
  img: string;
  durationMin: number;
  categoryBadge: string;
  title: string;
  instructor: string;
  level: Level;
  price: PriceType;
}

interface MyLectureCourse {
  id: number;
  img: string;
  badge: string;
  title: string;
  instructor: string;
  difficulty: string;
}

/* ── Static Data ── */
const CATEGORIES: Category[] = ['전체', '상품 교육', '세무/법인', '영업 스킬', 'DB 활용법'];

const MY_LECTURES: MyLectureCourse[] = [
  {
    id: 1,
    img: '/education/edu_my_1.png',
    badge: '필수 추천',
    title: '보험 영업 첫걸음: 마인드셋과 기본기',
    instructor: '정멘탈',
    difficulty: '난이도: 하',
  },
  {
    id: 2,
    img: '/education/edu_my_2.png',
    badge: '영업 스킬',
    title: '고객 유형별 상담 스크립트 10선',
    instructor: '이영업',
    difficulty: '난이도: 하',
  },
  {
    id: 3,
    img: '/education/edu_my_3.png',
    badge: '약관 분석',
    title: '핵심 특약 분석 및 설계 실습',
    instructor: '박데이터',
    difficulty: '난이도: 하',
  },
];

const POPULAR_COURSES: PopularCourse[] = [
  {
    id: 1,
    img: '/education/edu_pop_1.png',
    durationMin: 50,
    categoryBadge: '상품 교육',
    title: '2024년 실손보험 개정 약관 완벽 분석',
    instructor: '이영업 강사',
    level: '중급',
    price: '유료 강의',
  },
  {
    id: 2,
    img: '/education/edu_pop_2.png',
    durationMin: 120,
    categoryBadge: '세무/법인',
    title: 'CEO 플랜 및 법인 컨설팅 심화과정',
    instructor: '최고수 전문가',
    level: '하급',
    price: '유료 강의',
  },
  {
    id: 3,
    img: '/education/edu_my_2.png',
    durationMin: 30,
    categoryBadge: 'DB 활용법',
    title: 'DB 효율 200% 높이는 컨택 노하우',
    instructor: '박데이터 팀장',
    level: '입문',
    price: '무료 공개',
  },
  {
    id: 4,
    img: '/education/edu_pop_3.png',
    durationMin: 60,
    categoryBadge: '영업 스킬',
    title: '거절 처리를 위한 마인드셋 & 화법',
    instructor: '정멘탈 코치',
    level: '중급',
    price: '유료 강의',
  },
  {
    id: 5,
    img: '/education/edu_pop_4.png',
    durationMin: 90,
    categoryBadge: '영업 스킬',
    title: 'SNS를 활용한 보험 마케팅 전략',
    instructor: '이마케팅 실장',
    level: '중급',
    price: '기획특강',
  },
  {
    id: 6,
    img: '/education/edu_my_1.png',
    durationMin: 40,
    categoryBadge: '상품 교육',
    title: '알기 쉬운 자동차 보험 보상 실무',
    instructor: '최보상 손해사정사',
    level: '입문',
    price: '유료 강의',
  },
  {
    id: 7,
    img: '/education/edu_pop_5.png',
    durationMin: 55,
    categoryBadge: '영업 스킬',
    title: '고객의 마음을 여는 스토리텔링 화법',
    instructor: '강화법 강사',
    level: '중급',
    price: '유료 강의',
  },
  {
    id: 8,
    img: '/education/edu_my_3.png',
    durationMin: 45,
    categoryBadge: '상품 교육',
    title: '변액보험 펀드 관리 기초',
    instructor: '김재무 설계사',
    level: '입문',
    price: '유료 강의',
  },
];

const MY_LEVEL_CHIPS = ['🌱 신입 입문', '🚀 경력 도약', '👑 고급 심화'] as const;

/* ── Inline SVG Icons ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  );
}

function BellIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
      <path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}

function PlayIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
      <polygon points="5 3 19 12 5 21 5 3" />
    </svg>
  );
}

function ClockIcon() {
  return (
    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="12" cy="12" r="10" />
      <polyline points="12 6 12 12 16 14" />
    </svg>
  );
}

function ChevronIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="6 9 12 15 18 9" />
    </svg>
  );
}

/* ── Level color helpers ── */
function getLevelClass(level: Level) {
  if (level === '입문' || level === '하급') return 'fce-level--easy';
  if (level === '중급') return 'fce-level--mid';
  return 'fce-level--hard';
}

function getPriceClass(price: PriceType) {
  if (price === '무료 공개') return 'fce-price--free';
  if (price === '기획특강') return 'fce-price--special';
  return 'fce-price--paid';
}

/* ── Popular Course Card ── */
function PopularCard({ course }: { course: PopularCourse }) {
  return (
    <div className="fce-pop-card">
      <div className="fce-pop-thumb">
        <img src={course.img} alt={course.title} className="fce-pop-thumb-img" />
        <div className="fce-pop-overlay" />
        <div className="fce-pop-badges">
          <span className="fce-pop-cat-badge">{course.categoryBadge}</span>
        </div>
        <div className="fce-pop-duration">
          <ClockIcon />
          <span>{course.durationMin}분</span>
        </div>
      </div>
      <div className="fce-pop-body">
        <h3 className="fce-pop-title">{course.title}</h3>
        <div className="fce-pop-meta">
          <span className="fce-pop-instructor">{course.instructor}</span>
          <span className="fce-pop-sep">|</span>
          <span className={`fce-level ${getLevelClass(course.level)}`}>{course.level}</span>
        </div>
      </div>
      <div className="fce-pop-footer">
        <span className={`fce-price ${getPriceClass(course.price)}`}>{course.price}</span>
        <button className="fce-enroll-btn">
          수강하기
          <span className="fce-enroll-arrow">›</span>
        </button>
      </div>
    </div>
  );
}

/* ── My Lecture Card ── */
function MyLectureCard({ course }: { course: MyLectureCourse }) {
  return (
    <div className="fce-my-card">
      <div className="fce-my-thumb-wrap">
        <img src={course.img} alt={course.title} className="fce-my-thumb-img" />
        <div className="fce-my-thumb-overlay" />
      </div>
      <div className="fce-my-body">
        <span className="fce-my-badge">{course.badge}</span>
        <h3 className="fce-my-title">{course.title}</h3>
        <div className="fce-my-meta">
          <span className="fce-my-instructor">{course.instructor}</span>
          <span className="fce-my-difficulty">{course.difficulty}</span>
        </div>
      </div>
    </div>
  );
}

/* ── Main Component ── */
export default function PlannerEducation() {
  const [activeCategory, setActiveCategory] = useState<Category>('전체');
  const [activeMyLevel, setActiveMyLevel] = useState<typeof MY_LEVEL_CHIPS[number]>(MY_LEVEL_CHIPS[0]);
  const [searchQuery, setSearchQuery] = useState('');
  const [sortOrder, setSortOrder] = useState('인기순');

  const filtered = POPULAR_COURSES.filter((c) => {
    const matchCat = activeCategory === '전체' || c.categoryBadge === activeCategory;
    const q = searchQuery.trim().toLowerCase();
    const matchSearch = q === '' || c.title.toLowerCase().includes(q) || c.instructor.toLowerCase().includes(q);
    return matchCat && matchSearch;
  });

  return (
    <div className="fce-page">
      {/* ── Top Header ── */}
      <div className="fce-topheader">
        <div className="fce-breadcrumb">
          <span className="fce-breadcrumb-home">홈</span>
          <span className="fce-breadcrumb-sep">/</span>
          <span className="fce-breadcrumb-current">교육 / 특강</span>
        </div>
        <div className="fce-topheader-right">
          <div className="fce-search-wrap">
            <span className="fce-search-icon"><SearchIcon /></span>
            <input type="text" className="fce-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fce-icon-btn" aria-label="알림"><BellIcon /></button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fce-content">

        {/* Page header */}
        <div className="fce-page-header">
          <div className="fce-page-header-left">
            <h1 className="fce-title">교육 / 특강</h1>
            <p className="fce-subtitle">보험 전문가를 위한 초격차 프리미엄 강의 콘텐츠</p>
          </div>
          <div className="fce-header-btns">
            <button className="fce-header-btn fce-header-btn--primary">나의 강의실</button>
            <button className="fce-header-btn">과정 신청</button>
          </div>
        </div>

        {/* ── Featured Banner ── */}
        <div className="fce-hero">
          <div className="fce-hero-text">
            <span className="fce-hero-badge">HOT TREND</span>
            <h2 className="fce-hero-title">2024년 하반기 보험 세법<br />완전 정복 마스터 클래스</h2>
            <p className="fce-hero-desc">
              복잡한 세법 개정안을 고객에게 쉽게 설명하는 화법부터,<br />
              법인 컨설팅 실전 사례까지 한 번에 정리해드립니다.
            </p>
            <div className="fce-hero-meta">
              <span className="fce-hero-meta-item">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                김세무사 직강
              </span>
              <span className="fce-hero-meta-item">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                총 12강 (5시간)
              </span>
            </div>
            <button className="fce-hero-btn">
              <PlayIcon />
              강의 바로가기
            </button>
          </div>
          <div className="fce-hero-img-wrap">
            <img src="/education/edu_hero.png" alt="추천 강의 썸네일" className="fce-hero-img" />
            <div className="fce-hero-img-overlay" />
            <div className="fce-hero-play-badge">
              <PlayIcon />
              <span>미리보기 재생</span>
            </div>
          </div>
        </div>

        {/* ── 나의 강의실 ── */}
        <div className="fce-my-section">
          <div className="fce-my-header">
            <div className="fce-my-header-left">
              <h2 className="fce-section-title">
                김설계님을 위한 맞춤 추천
                <span className="fce-section-title-icon">✨</span>
              </h2>
              <p className="fce-section-sub">나의 경력과 관심 분야에 딱 맞는 강의를 확인해보세요.</p>
            </div>
            <div className="fce-my-chips">
              {MY_LEVEL_CHIPS.map((chip) => (
                <button
                  key={chip}
                  className={`fce-my-chip${activeMyLevel === chip ? ' fce-my-chip--active' : ''}`}
                  onClick={() => setActiveMyLevel(chip)}
                >
                  {chip}
                </button>
              ))}
            </div>
          </div>
          <div className="fce-my-cards">
            {MY_LECTURES.map((c) => <MyLectureCard key={c.id} course={c} />)}
          </div>
        </div>

        {/* ── 인기 강의 ── */}
        <div className="fce-pop-section">
          <h2 className="fce-section-title">지금 뜨고 있는 인기 강의</h2>

          {/* Filter toolbar */}
          <div className="fce-pop-toolbar">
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
              <button className="fce-sort-btn">
                {sortOrder}
                <ChevronIcon />
              </button>
              <button className="fce-sort-btn" onClick={() => setSortOrder('수준별')}>
                수준별
                <ChevronIcon />
              </button>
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

          {/* Course grid */}
          {filtered.length > 0 ? (
            <div className="fce-pop-grid">
              {filtered.map((c) => <PopularCard key={c.id} course={c} />)}
            </div>
          ) : (
            <div className="fce-empty">
              <span className="fce-empty-icon">📚</span>
              <p>해당 조건에 맞는 강의가 없습니다.</p>
            </div>
          )}

          {/* Pagination */}
          <div className="fce-pagination">
            <button className="fce-page-btn fce-page-btn--nav">‹</button>
            {[1,2,3,'...',12].map((p, i) => (
              <button key={i} className={`fce-page-btn${p === 1 ? ' fce-page-btn--active' : ''}`}>
                {p}
              </button>
            ))}
            <button className="fce-page-btn fce-page-btn--nav">›</button>
          </div>
        </div>
      </div>
    </div>
  );
}
