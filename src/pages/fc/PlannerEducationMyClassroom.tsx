import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ChevronDownIcon, SearchIcon } from '../../components/shared/icons';
import { PlannerPageHeader } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import type { PlannerEducationMyPurchase } from '../../types';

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

function dday(accessEndsAt: string | null): string {
  if (!accessEndsAt) return '무제한';
  const end = new Date(accessEndsAt.replace(' ', 'T'));
  const days = Math.ceil((end.getTime() - Date.now()) / 86400000);
  if (days < 0) return '만료';
  if (days === 0) return 'D-day';
  return `D-${days}`;
}

export default function PlannerEducationMyClassroom() {
  const navigate = useNavigate();
  const [tab, setTab] = useState<MyTab>('수강 중인 강의');
  const [sortLabel] = useState('최근 수강 순');
  const [query, setQuery] = useState('');
  const [purchases, setPurchases] = useState<PlannerEducationMyPurchase[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    plannerApi.education.myPurchases()
      .then((res) => setPurchases(res.data))
      .catch(() => setPurchases([]))
      .finally(() => setLoading(false));
  }, []);

  // KPI 통계
  const inProgressCount = purchases.filter((p) => Number(p.progressPercent) < 100).length;
  const completedCount = purchases.filter((p) => Number(p.progressPercent) >= 100).length;
  const avgProgress = purchases.length === 0 ? 0
    : Math.round(purchases.reduce((s, p) => s + Number(p.progressPercent), 0) / purchases.length);

  // 탭별 필터
  const tabFiltered = useMemo(() => {
    if (tab === '완강한 강의') return purchases.filter((p) => Number(p.progressPercent) >= 100);
    if (tab === '수강 중인 강의') return purchases.filter((p) => Number(p.progressPercent) < 100);
    return [];  // 찜한·노트·문의는 미구현
  }, [purchases, tab]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return tabFiltered;
    return tabFiltered.filter((p) =>
      p.title.toLowerCase().includes(q) ||
      (p.instructor ?? '').toLowerCase().includes(q));
  }, [tabFiltered, query]);
  void MY_COURSES; // 옛 mock 보존(향후 노트/문의 탭 구현 시 참고)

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
                <span className="fcm-kpi-num">{inProgressCount}</span>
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
                <span className="fcm-kpi-num">{completedCount}</span>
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
                <span className="fcm-kpi-num">{avgProgress}</span>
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
                    {t === '수강 중인 강의' && inProgressCount > 0 && <span className="fcm-tab-badge">{inProgressCount}</span>}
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
            {loading && (
              <div className="fcm-empty">
                <p className="fcm-empty-title">불러오는 중...</p>
              </div>
            )}
            {!loading && filtered.length === 0 && (() => {
              const isComing = tab !== '수강 중인 강의' && tab !== '완강한 강의';
              const icon = isComing ? 'construction' : 'school';
              const title = tab === '수강 중인 강의' ? '아직 수강 중인 강의가 없어요'
                : tab === '완강한 강의' ? '완강한 강의가 아직 없어요'
                : '준비 중인 메뉴예요';
              const desc = tab === '수강 중인 강의'
                ? '전체 강의에서 마음에 드는 강의를 골라보세요.'
                : tab === '완강한 강의'
                ? '강의를 끝까지 들으면 여기에 표시됩니다.'
                : '곧 이용하실 수 있도록 준비하고 있어요.';
              return (
                <div className="fcm-empty">
                  <span className="material-symbols-rounded fcm-empty-icon" aria-hidden="true">{icon}</span>
                  <p className="fcm-empty-title">{title}</p>
                  <p className="fcm-empty-desc">{desc}</p>
                </div>
              );
            })()}
            {!loading && filtered.map((p) => {
              const pct = Number(p.progressPercent);
              const total = p.totalLessons ?? 0;
              const currentLesson = Math.ceil((pct / 100) * total);
              return (
              <div key={p.id} className="fcm-card">
                <div className="fcm-card-top">
                  <div className="fcm-thumb">
                    {p.thumbnailUrl
                      ? <img className="fcm-thumb-img" src={p.thumbnailUrl} alt="" />
                      : <div className="fcm-thumb-img" style={{ background: 'var(--bg-tertiary)' }} />}
                    <div className="fcm-thumb-d">{dday(p.accessEndsAt)}</div>
                  </div>

                  <div className="fcm-info">
                    <div className="fcm-title-row">
                      <span className="fcm-period">
                        수강기간: {p.purchasedAt} ~ {p.accessEndsAt ?? '무제한'}
                      </span>
                    </div>
                    <div className="fcm-course-title">{p.title}</div>
                    <div className="fcm-meta">
                      {p.instructor && <span>{p.instructor}</span>}
                      {p.instructor && <span className="fcm-meta-sep" aria-hidden="true" />}
                      <span>총 {total}강</span>
                    </div>

                    <div className="fcm-progress">
                      <div className="fcm-progress-top">
                        <span className="fcm-progress-count">
                          <strong className="fcm-progress-num">{currentLesson} / {total}</strong>
                          <span className="fcm-progress-pct">({pct}%)</span>
                        </span>
                        <span className="fcm-last">{p.lastStudiedAt ? `최근 학습: ${p.lastStudiedAt}` : '미시작'}</span>
                      </div>
                      <div className="fcm-bar">
                        <div className="fcm-bar-fill" style={{ width: `${pct}%` }} />
                      </div>
                    </div>
                  </div>
                </div>

                <div className="fcm-card-bottom">
                  <button type="button" className="fcm-cta fcm-cta--primary fcm-cta--full"
                    onClick={() => navigate(`/planner/education/${p.educationProductId}/play?purchaseId=${p.id}`)}>
                    <span className="material-symbols-rounded" style={{ fontSize: 18 }}>play_circle</span>
                    {p.lastStudiedAt ? '이어서 학습하기' : '학습 시작하기'}
                  </button>
                </div>
              </div>
              );
            })}
          </div>

        </div>

      </div>
    </div>
  );
}

