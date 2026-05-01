import { useMemo, useState } from 'react';

type MyTab = '수강 중인 강의' | '완료한 강의' | '찜한 강의' | '문의 내역';

type MyCourseStatus = 'in_progress' | 'completed' | 'locked_reward';

interface MyCourse {
  id: string;
  thumb: string;
  dday: string;
  category: string;
  period: string;
  title: string;
  instructor: string;
  totalLessons: number;
  lastStudyAt: string;
  progressPct: number;
  status: MyCourseStatus;
}

interface RecommendCourse {
  id: string;
  thumb: string;
  category: string;
  title: string;
  instructor: string;
  price: '무료' | '유료';
}

function KpiPlayIcon() {
  // Figma node: 108:633 (exported)
  return (
    <svg width="72" height="72" viewBox="0 0 72 72" fill="none" aria-hidden="true">
      <path
        d="M36 6C19.431 6 6 19.431 6 36s13.431 30 30 30 30-13.431 30-30S52.569 6 36 6Z"
        stroke="#8CB7FF"
        strokeWidth="8"
      />
      <path d="M31 25.5v21L49.5 36 31 25.5Z" fill="#8CB7FF" />
    </svg>
  );
}

function KpiCheckIcon() {
  // Figma node: 108:641 (exported)
  return (
    <svg width="72" height="72" viewBox="0 0 72 72" fill="none" aria-hidden="true">
      <circle
        cx="36"
        cy="36"
        r="26"
        stroke="#2F8B60"
        strokeWidth="10"
        strokeLinecap="round"
        strokeDasharray="6 12"
      />
      <path
        d="M27 37.5l6.5 6.5L46.5 30"
        stroke="#2F8B60"
        strokeWidth="8"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}

function KpiChartIcon() {
  // Figma node: 108:649 (exported)
  return (
    <svg width="72" height="72" viewBox="0 0 72 72" fill="none" aria-hidden="true">
      <path
        d="M12 50c0-6.627 5.373-12 12-12h6v24H24c-6.627 0-12-5.373-12-12Zm24-20c0-6.627 5.373-12 12-12h12v44H48c-6.627 0-12-5.373-12-12V30Z"
        fill="#B14A58"
      />
    </svg>
  );
}

function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
      <path d="M15.5 14h-.79l-.28-.27A6.47 6.47 0 0016 9.5 6.5 6.5 0 109.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z" />
    </svg>
  );
}

function ChevronDownIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M7.41 8.59L12 13.17l4.59-4.58L18 10l-6 6-6-6 1.41-1.41z" />
    </svg>
  );
}

const TABS: MyTab[] = ['수강 중인 강의', '완료한 강의', '찜한 강의', '문의 내역'];

const MY_COURSES: MyCourse[] = [
  {
    id: 'c1',
    thumb: '/education/edu_my_2.png',
    dday: 'D-15',
    category: '상품 교육',
    period: '수강기간: 2023.10.01 ~ 2023.10.30',
    title: '2024년 실손보험 개정 약관 완벽 분석',
    instructor: '이영업 강사',
    totalLessons: 15,
    lastStudyAt: '최근 학습일: 2023.10.15',
    progressPct: 75,
    status: 'in_progress',
  },
  {
    id: 'c2',
    thumb: '/education/edu_pop_2.png',
    dday: 'D-15',
    category: '세무/법인',
    period: '수강기간: 2023.10.01 ~ 2023.10.30',
    title: '2024년 실손보험 개정 약관 완벽 분석',
    instructor: '이영업 강사',
    totalLessons: 15,
    lastStudyAt: '최근 학습일: 2023.10.15',
    progressPct: 30,
    status: 'locked_reward',
  },
  {
    id: 'c3',
    thumb: '/education/edu_pop_1.png',
    dday: 'D-15',
    category: '상품 교육',
    period: '수강기간: 2023.10.01 ~ 2023.10.30',
    title: '2024년 실손보험 개정 약관 완벽 분석',
    instructor: '이영업 강사',
    totalLessons: 15,
    lastStudyAt: '최근 학습일: 2023.10.15',
    progressPct: 95,
    status: 'completed',
  },
];

const RECOMMENDS: RecommendCourse[] = [
  { id: 'r1', thumb: '/education/edu_pop_3.png', category: 'DB 활용법', title: 'DB 효율 200% 높이는 컨택 노하우', instructor: '박데이터 팀장', price: '무료' },
  { id: 'r2', thumb: '/education/edu_pop_5.png', category: '상품 교육', title: '변액보험 펀드 관리 기초', instructor: '김재무 설계사', price: '유료' },
  { id: 'r3', thumb: '/education/edu_pop_4.png', category: '영업 스킬', title: 'SNS를 활용한 보험 마케팅 전략', instructor: '이마케팅 실장', price: '유료' },
];

export default function PlannerEducationMyClassroom() {
  const [tab, setTab] = useState<MyTab>('수강 중인 강의');
  const [sortLabel] = useState('최신순');
  const [query, setQuery] = useState('');

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return MY_COURSES;
    return MY_COURSES.filter((c) => c.title.toLowerCase().includes(q) || c.instructor.toLowerCase().includes(q));
  }, [query]);

  return (
    <div className="fcm-page">
      <div className="fcm-content">
        <div className="fcm-header">
          <div className="fcm-title">나의 강의실</div>
          <div className="fcm-subtitle">학습 진행 현황을 확인하고 목표를 달성하세요.</div>
        </div>

        <div className="fcm-kpis">
          <div className="fcm-kpi">
            <div className="fcm-kpi-left">
              <div className="fcm-kpi-label">수강 중인 강의</div>
              <div className="fcm-kpi-value">3 개</div>
            </div>
            <div className="fcm-kpi-ico"><KpiPlayIcon /></div>
          </div>
          <div className="fcm-kpi">
            <div className="fcm-kpi-left">
              <div className="fcm-kpi-label">완강한 강의</div>
              <div className="fcm-kpi-value">12 개</div>
            </div>
            <div className="fcm-kpi-ico"><KpiCheckIcon /></div>
          </div>
          <div className="fcm-kpi">
            <div className="fcm-kpi-left">
              <div className="fcm-kpi-label">평균 진도율</div>
              <div className="fcm-kpi-value">68%</div>
            </div>
            <div className="fcm-kpi-ico"><KpiChartIcon /></div>
          </div>
        </div>

        <div className="fcm-main">
          <div className="fcm-toprow">
            <div className="fcm-tabrow">
              {TABS.map((t) => {
                const active = t === tab;
                return (
                  <button key={t} className={`fcm-tab${active ? ' fcm-tab--active' : ''}`} onClick={() => setTab(t)}>
                    <span className="fcm-tab-label">{t}</span>
                    {t === '수강 중인 강의' && <span className="fcm-tab-badge">3</span>}
                  </button>
                );
              })}
            </div>

            <div className="fcm-toolbar">
              <button className="fcm-sort">
                {sortLabel}
                <ChevronDownIcon />
              </button>
              <div className="fcm-search">
                <SearchIcon />
                <input
                  className="fcm-search-input"
                  value={query}
                  onChange={(e) => setQuery(e.target.value)}
                  placeholder="강의명, 강사명 검색"
                />
              </div>
            </div>
          </div>

          <div className="fcm-grid">
            {filtered.map((c) => (
              <div key={c.id} className="fcm-card">
                <div className="fcm-card-top">
                  <div className="fcm-thumb">
                    <img className="fcm-thumb-img" src={c.thumb} alt="" />
                    <div className="fcm-thumb-d">{c.dday}</div>
                  </div>

                  <div className="fcm-info">
                    <div className="fcm-title-row">
                      <span className="fcm-cat">{c.category}</span>
                      <span className="fcm-period">{c.period}</span>
                    </div>
                    <div className="fcm-course-title">{c.title}</div>
                    <div className="fcm-meta">
                      <span>{c.instructor}</span>
                      <span className="fcm-meta-sep">•</span>
                      <span>총 {c.totalLessons}강</span>
                    </div>

                    <div className="fcm-progress">
                      <div className="fcm-bar">
                        <div className="fcm-bar-fill" style={{ width: `${c.progressPct}%` }} />
                      </div>
                      <div className="fcm-progress-top">
                        <span className="fcm-last">{c.lastStudyAt}</span>
                        <span className="fcm-pct">{c.progressPct}%</span>
                      </div>
                    </div>
                  </div>
                </div>

                <div className="fcm-card-bottom">
                  <div className="fcm-reward">
                    {c.status === 'in_progress' && (
                      <>
                        <span className="fcm-emoji">🏆</span>
                        <span className="fcm-reward-title">완강 도전 중</span>
                        <span className="fcm-reward-sep">|</span>
                        <span className="fcm-reward-sub">완강 시 뱃지 획득</span>
                      </>
                    )}
                    {c.status === 'locked_reward' && (
                      <>
                        <span className="fcm-emoji">🔒</span>
                        <span className="fcm-reward-title">보상 잠김</span>
                        <span className="fcm-reward-sep">|</span>
                        <span className="fcm-reward-sub">진도율 80% 달성 시</span>
                      </>
                    )}
                    {c.status === 'completed' && (
                      <>
                        <span className="fcm-emoji">✅</span>
                        <span className="fcm-reward-title">완강 임박</span>
                        <span className="fcm-reward-sep">|</span>
                        <span className="fcm-reward-sub">조금만 더 힘내세요!</span>
                      </>
                    )}
                  </div>

                  <button className="fcm-cta">이어서 학습하기</button>
                </div>
              </div>
            ))}
          </div>

          <div className="fcm-pagination">
            <button className="fcm-page-btn">‹</button>
            <button className="fcm-page-btn fcm-page-btn--active">1</button>
            <button className="fcm-page-btn">›</button>
          </div>
        </div>

        <div className="fcm-reco">
          <div className="fcm-reco-head">
            <div className="fcm-reco-title">회원님이 좋아할 만한 강의</div>
            <button className="fcm-reco-more">더보기</button>
          </div>
          <div className="fcm-reco-row">
            {RECOMMENDS.map((r) => (
              <div key={r.id} className="fcm-reco-card">
                <div className="fcm-reco-thumb">
                  <img src={r.thumb} alt="" />
                  <div className="fcm-reco-overlay" />
                </div>
                <div className="fcm-reco-body">
                  <div className="fcm-reco-cat">{r.category}</div>
                  <div className="fcm-reco-name">{r.title}</div>
                  <div className="fcm-reco-foot">
                    <span className="fcm-reco-inst">{r.instructor}</span>
                    <span className={`fcm-reco-price${r.price === '무료' ? ' is-free' : ''}`}>{r.price}</span>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

