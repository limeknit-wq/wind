import { useMemo, useState } from 'react';
import { ChevronDownIcon, ChevronLeftIcon, ChevronRightIcon, SearchIcon } from '../../components/shared/icons';
import { PlannerPageHeader } from '../../components/fc';

type MyTab = '수강 중인 강의' | '완강한 강의' | '찜한 강의' | '강의 노트' | '문의 내역';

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

const TABS: MyTab[] = ['수강 중인 강의', '완강한 강의', '찜한 강의', '강의 노트', '문의 내역'];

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

export default function PlannerEducationMyClassroom() {
  const [tab, setTab] = useState<MyTab>('수강 중인 강의');
  const [sortLabel] = useState('최근 수강 순');
  const [query, setQuery] = useState('');

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return MY_COURSES;
    return MY_COURSES.filter((c) => c.title.toLowerCase().includes(q) || c.instructor.toLowerCase().includes(q));
  }, [query]);

  return (
    <div className="fcm-page">
      <div className="fcm-content">
        <PlannerPageHeader
          title="나의 강의실"
          subtitle="학습 진행 현황을 확인하고 목표를 달성하세요."
        />


        <div className="fcm-kpis">
          <div className="fcm-kpi">
            <div className="fcm-kpi-left">
              <div className="fcm-kpi-label">수강 중인 강의</div>
              <div className="fcm-kpi-value">
                <span className="fcm-kpi-num">3</span>
                <span className="fcm-kpi-unit">개</span>
              </div>
            </div>
            <div className="fcm-kpi-ico">
              <img src="/education/edu_ing.png" alt="" width={52} height={52} />
            </div>
          </div>
          <div className="fcm-kpi">
            <div className="fcm-kpi-left">
              <div className="fcm-kpi-label">완강한 강의</div>
              <div className="fcm-kpi-value">
                <span className="fcm-kpi-num">12</span>
                <span className="fcm-kpi-unit">개</span>
              </div>
            </div>
            <div className="fcm-kpi-ico">
              <img src="/education/edu_complete.png" alt="" width={52} height={52} />
            </div>
          </div>
          <div className="fcm-kpi">
            <div className="fcm-kpi-left">
              <div className="fcm-kpi-label">평균 진도율</div>
              <div className="fcm-kpi-value">
                <span className="fcm-kpi-num">68</span>
                <span className="fcm-kpi-unit">%</span>
              </div>
            </div>
            <div className="fcm-kpi-ico">
              <img src="/education/edu_average.png" alt="" width={52} height={52} />
            </div>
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
                <ChevronDownIcon size={14} />
              </button>
              <div className="fcm-search">
                <SearchIcon size={16} />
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
            {filtered.map((c) => {
              const currentLesson = Math.ceil((c.progressPct / 100) * c.totalLessons);
              return (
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
                      <span className="fcm-meta-sep" aria-hidden="true" />
                      <span>총 {c.totalLessons}강</span>
                    </div>

                    <div className="fcm-progress">
                      <div className="fcm-progress-top">
                        <span className="fcm-progress-count">
                          <strong className="fcm-progress-num">{currentLesson} / {c.totalLessons}</strong>
                          <span className="fcm-progress-pct">({c.progressPct}%)</span>
                        </span>
                        <span className="fcm-last">{c.lastStudyAt}</span>
                      </div>
                      <div className="fcm-bar">
                        <div className="fcm-bar-fill" style={{ width: `${c.progressPct}%` }} />
                      </div>
                    </div>
                  </div>
                </div>

                <div className="fcm-card-bottom">
                  <button type="button" className="fcm-cta fcm-cta--ghost">수강평 작성</button>
                  <button type="button" className="fcm-cta fcm-cta--primary">
                    <span className="material-symbols-rounded" style={{ fontSize: 18 }}>play_circle</span>
                    이어서 학습하기
                  </button>
                </div>
              </div>
              );
            })}
          </div>

          <div className="fcm-pagination">
            <button className="fcm-page-btn fcm-page-btn--nav"><ChevronLeftIcon /></button>
            <button className="fcm-page-btn fcm-page-btn--active">1</button>
            <button className="fcm-page-btn fcm-page-btn--nav"><ChevronRightIcon /></button>
          </div>
        </div>

      </div>
    </div>
  );
}

