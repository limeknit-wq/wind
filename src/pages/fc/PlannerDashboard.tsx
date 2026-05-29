import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import { ShieldCrossIcon } from '../../components/shared/icons';
import PlannerTopBar from '../../components/fc/PlannerTopBar';
import { plannerApi } from '../../api/100_planner';
import type { PlannerScheduleItem, PlannerScheduleType } from '../../types';

/* PlannerSchedule.tsx 와 동일 매핑 — 사이드바 필터 색 dot과 일치 */
type EventColor = 'gray' | 'blue' | 'purple' | 'green' | 'orange';
function typeToColor(t: PlannerScheduleType): EventColor {
  switch (t) {
    case '개인 일정': return 'gray';
    case '고객 미팅': return 'blue';
    case '교육': return 'purple';
    case '내부 일정': return 'green';
    case '기타': return 'orange';
  }
}

const RECENT_CONSULTS = [
  { name: '박은영', desc: '저축공제 보험', tag: '가입설계', tagTone: 'orange' as const, avatar: '/planner/av_2.png' },
  { name: '이지원', desc: '종신 보험', tag: '심사중', tagTone: 'blue' as const, avatar: '/planner/av_1.png' },
  { name: '김철수', desc: '자동차 보험', tag: '가입완료', tagTone: 'green' as const, avatar: '/planner/av_1.png' },
  { name: '최도현', desc: '운전자 보험', tag: '가입설계', tagTone: 'orange' as const, avatar: '/planner/av_2.png' },
];

const GOONGHAP = {
  matchScore: 82,
  partnerName: '이민수',
  myName: '김사라',
  traits: ['#데이터 중심', '#신중형'],
  productSuggestion: '종신보험, 건강보험',
  strategy: '수치 기반 제안+비교자료 제공',
  caution: '즉흥 제안/할인에 반응 낮음',
  stage: '가입설계',
  lastConsultDate: '2024.05.20',
};

const NEWS_FEATURED = {
  badge: '중요공지',
  title: '11월 보험 상품 개정 및 인수 기준 주요 변경 사항',
  desc: '개정된 실손보험 요율 조정과 함께 암보험 인수 기준…',
  date: '2023.10.23',
};

type NewsTag = '뉴스' | '교육' | '일반' | '이벤트' | '공지';
const NEWS_LIST: { tag: NewsTag; title: string; meta: string }[] = [
  { tag: '뉴스', title: '금융소비자보호법 주요 개정 사항 요약 (필...', meta: '컴플라이언스팀 • 2023.10.22' },
  { tag: '교육', title: '신규 설계사를 위한 화법 스킬업 과정 모집', meta: '교육지원팀 • 2023.10.20' },
  { tag: '일반', title: '10월 지점 회식 일정 및 장소 투표 요청', meta: '총무팀 • 2023.10.19' },
  { tag: '이벤트', title: '고객 감사 이벤트 당첨자 발표', meta: '마케팅팀 • 2023.10.18' },
];

const PRODUCT_CHIPS = ['전체', '암/건강', '운전자', '저축/연금'] as const;
type ProductChip = typeof PRODUCT_CHIPS[number];
interface FeaturedProduct { badge: string; title: string; desc: string; }

const FEATURED_PRODUCTS: Record<ProductChip, FeaturedProduct[]> = {
  '전체': [
    { badge: '판매 1위', title: '시그니처 암보험 (갱신형) Type A', desc: '표적항암 약물허가 치료비\n최대 1억 보장 및 진단비 즉시 지급' },
    { badge: '추천', title: '프리미엄 건강케어 종합플랜', desc: '주요 암 진단비·수술비·입원비 포괄\n+ 건강검진 쿠폰 제공' },
    { badge: '인기', title: '슈퍼드라이버 통합 운전자보험', desc: '교통사고 처리지원금 최대 5천만원\n+ 변호사·벌금·면허정지위로금' },
  ],
  '암/건강': [
    { badge: '추천', title: '프리미엄 건강케어 종합플랜', desc: '주요 암 진단비·수술비·입원비 포괄\n+ 건강검진 쿠폰 제공' },
    { badge: '신상품', title: '4세대 실손 슬림 Pro', desc: '비급여 본인부담 완화\n+ 통원 한도 최대 30만원' },
    { badge: '인기', title: '여성건강 토탈케어', desc: '여성 특화 질환 진단비 + 산모 보장\n+ 정기검진 패키지' },
  ],
  '운전자': [
    { badge: '신상품', title: '슈퍼드라이버 통합 운전자보험', desc: '교통사고 처리지원금 최대 5천만원\n+ 변호사·벌금·면허정지위로금' },
    { badge: '추천', title: '안전운전 ECO 운전자', desc: '무사고 갱신 시 보험료 할인\n+ 교통상해 사망/후유장해 보장' },
    { badge: '판매 1위', title: '프리미엄 자녀 운전자플랜', desc: '면허 1년 미만 자녀 가입 가능\n+ 부모 명의 합산 할인' },
  ],
  '저축/연금': [
    { badge: '인기', title: '평생연금 라이프 Plus', desc: '월납 보험료 100% 환급 + 연금\n전환 시 비과세 혜택 최대화' },
    { badge: '추천', title: '변액 골든타임 연금', desc: '시장 변동에 따른 수익률\n+ 최저보증 옵션 선택 가능' },
    { badge: '신상품', title: '단기납 저축보험 S', desc: '5년·7년 단기납 가입 가능\n+ 가입 5년차 이후 비과세 적용' },
  ],
};

const RECOMMENDED_VIDEOS = [
  {
    bg: 'linear-gradient(135deg, #FFE4D2 0%, #FFC597 100%)',
    posterEyebrow: '11월 개정 실손보험',
    posterHeadline: '핵심 판매 포인트\n정리',
    tags: ['상품교육', '중급'] as const,
    title: '11월 개정 실손보험 핵심 판매 포인트 정리',
    desc: '변경된 약관 상세 설명 및 고객 응대 시 주의해야 할 필수 체크리 …',
    instructor: '김태영 전문강사',
  },
  {
    bg: 'linear-gradient(135deg, #DDE7FE 0%, #B8C9FA 100%)',
    posterEyebrow: '영업 스킬',
    posterHeadline: '거절 처리\n3단계 화법',
    tags: ['영업스킬', '입문'] as const,
    title: '거절 처리를 기회로 바꾸는 3단계 화법',
    desc: '고객의 거절 유형별 대응 스크립트와 실제 상담 성공 사례 분석.',
    instructor: '이수진 마스터',
  },
];

type DBStoreTag = '신규입고' | '업데이트' | '추천' | '결제';
const DB_STORE_ITEMS: { tag?: DBStoreTag; title: string; desc: string; meta: string; logo: string }[] = [
  { tag: '신규입고', title: '다큐상조 DB', desc: '신규 입고 DB를 확인해보세요.', meta: '30분 전', logo: '/dbstore/logo_docu.png' },
  { tag: '업데이트', title: '차금차금 DB', desc: '새로운 DB 데이터가 추가되었습니다.', meta: '1시간 전', logo: '/dbstore/logo_cha.png' },
  { tag: '추천', title: '지문적성 DB', desc: '3040\n학부모 타겟팅', meta: '1일 전', logo: '/dbstore/logo_print.png' },
  { title: '메가케어 DB', desc: '결제완료 | 35,000원', meta: '12.01', logo: '/dbstore/logo_megacare.png' },
];

export default function PlannerDashboard() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const [activeProductChip, setActiveProductChip] = useState<ProductChip>('전체');
  const [productPage, setProductPage] = useState(0);
  const products = FEATURED_PRODUCTS[activeProductChip];

  /* 오늘의 일정 — plannerApi.schedule.getByDate() (서버 today 기본) */
  const [todaySchedules, setTodaySchedules] = useState<PlannerScheduleItem[] | null>(null);
  useEffect(() => {
    plannerApi.schedule.getByDate()
      .then((res) => setTodaySchedules(res.data))
      .catch(() => setTodaySchedules([]));
  }, []);

  /* 추천 상품 자동 회전 — 3초 간격 */
  useEffect(() => {
    if (products.length <= 1) return;
    const id = setInterval(() => {
      setProductPage((p) => (p + 1) % products.length);
    }, 3000);
    return () => clearInterval(id);
  }, [products.length, activeProductChip]);
  const userName = user?.name || '김사라';
  const today = new Date();
  const month = today.getMonth() + 1;
  const day = today.getDate();

  return (
    <div className="pd">
      <PlannerTopBar
        breadcrumb={[{ label: '대시보드' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="pd-body">
        {/* ── Hero strip ── */}
        <section className="pd-hero">
          <h1 className="pd-hero-title">반갑습니다, <strong>{userName} 님!</strong></h1>
          <p className="pd-hero-sub">
            오늘도 힘차게 시작하세요! <strong>{month}월 {day}일</strong> 업무 현황입니다.
          </p>

          <div className="pd-hero-stats">
            {/* 이번 달 목표 */}
            <div className="pd-hero-stat">
              <img className="pd-hero-stat-icon" src="/dashboard/stat-target.png" alt="" />
              <div className="pd-hero-stat-label">이번 달 목표</div>
              <div className="pd-hero-stat-value">
                <strong>8</strong>
                <span className="pd-hero-stat-suffix">/ 12건</span>
                <span className="pd-hero-stat-pct">(67%)</span>
              </div>
              <div className="pd-hero-stat-bar"><div className="pd-hero-stat-fill" style={{ width: '67%' }} /></div>
            </div>

            {/* 예상 정산금 */}
            <div className="pd-hero-stat">
              <img className="pd-hero-stat-icon" src="/dashboard/stat-revenue.png" alt="" />
              <div className="pd-hero-stat-label">예상 정산금</div>
              <div className="pd-hero-stat-value"><strong>1.25</strong> 억원</div>
              <div className="pd-hero-stat-sub pd-hero-stat-sub--row">
                <span className="pd-hero-stat-delta up">↗ 12%</span>
                <span className="pd-hero-stat-vs">전월 대비</span>
              </div>
            </div>

            {/* 서울시 가산동 */}
            <div className="pd-hero-stat pd-hero-stat--weather">
              <div className="pd-hero-stat-label">서울시 가산동</div>
              <div className="pd-weather-row">
                <span className="pd-weather-icon" aria-hidden>⛅</span>
                <div className="pd-weather-now">
                  <div className="pd-weather-temp">19.5°</div>
                  <div className="pd-weather-cond">맑음</div>
                </div>
                <div className="pd-weather-meta">
                  <div className="pd-weather-range">
                    <span className="pd-weather-low">10°</span>
                    <span className="pd-weather-sep">/</span>
                    <span className="pd-weather-high">20°</span>
                  </div>
                  <div className="pd-weather-air">
                    <span className="pd-weather-air-item">미세 <strong>좋음</strong></span>
                    <span className="pd-weather-air-item">초미세 <strong>좋음</strong></span>
                  </div>
                </div>
              </div>
            </div>

            {/* 오늘의 운세 */}
            <div className="pd-hero-stat pd-hero-stat--insight">
              <img className="pd-hero-stat-icon" src="/dashboard/stat-fortune.png" alt="" />
              <div className="pd-hero-stat-label">오늘의 운세</div>
              <div className="pd-hero-insight-text">
                <strong>김철수</strong> 님께 안부 연락
              </div>
              <div className="pd-hero-lucky">
                <span className="pd-hero-lucky-item">
                  <span className="pd-hero-lucky-label">행운의 색</span>
                  <span className="pd-hero-lucky-swatch" style={{ background: '#1683FF' }} />
                  <span className="pd-hero-lucky-value">파랑</span>
                </span>
                <span className="pd-hero-lucky-divider" />
                <span className="pd-hero-lucky-item">
                  <span className="pd-hero-lucky-label">행운의 숫자</span>
                  <span className="pd-hero-lucky-value">7</span>
                </span>
              </div>
            </div>
          </div>
        </section>

        {/* ── Row 2: 오늘의 일정 + 최근 상담 + 영업 활동 ── */}
        <section className="pd-row pd-row--3">
          {/* 오늘의 일정 — PlannerSchedule 우측 패널의 '오늘의 일정' 카드와 동일 마크업/스타일 */}
          <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/schedule')}>
            <div className="pd-card-h">
              <span>오늘의 일정</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="fcs-today-list pd-sched-today-list">
              {todaySchedules === null && (
                <div style={{ padding: '12px 16px', fontSize: 13, color: 'var(--text-muted)' }}>
                  불러오는 중...
                </div>
              )}
              {todaySchedules !== null && todaySchedules.length === 0 && (
                <div className="pd-sched-empty">
                  <span className="material-symbols-rounded pd-sched-empty-icon" aria-hidden="true">event_available</span>
                  <p className="pd-sched-empty-title">오늘 등록된 일정이 없어요</p>
                  <p className="pd-sched-empty-desc">새로운 일정을 등록하고 하루를 계획해보세요.</p>
                  <button
                    type="button"
                    className="pd-sched-empty-cta"
                    onClick={(e) => {
                      e.stopPropagation();
                      navigate('/planner/schedule', { state: { openCreate: true } });
                    }}
                  >
                    <span className="material-symbols-rounded" style={{ fontSize: 16 }}>add</span>
                    일정 등록하기
                  </button>
                </div>
              )}
              {todaySchedules?.map((it) => {
                const color = typeToColor(it.scheduleType);
                const timeLabel = it.allDay ? '종일' : (it.startTime ?? '--');
                const sub = [it.customerName, it.scheduleType].filter(Boolean).join(' • ');
                return (
                  <div
                    key={it.id}
                    className={`fcs-today-card fcs-ev-${color}`}
                    onClick={(e) => { e.stopPropagation(); navigate('/planner/schedule'); }}
                    style={{ cursor: 'pointer' }}
                  >
                    <div className="fcs-today-card-left">
                      <div className="fcs-today-card-time">
                        <span className="fcs-today-card-hour">{timeLabel}</span>
                      </div>
                      <div className="fcs-today-card-info">
                        <span className="fcs-today-card-title">{it.title}</span>
                        <span className="fcs-today-card-sub">{sub}</span>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>

          {/* 최근 상담 진행 내역 */}
          <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/customers')}>
            <div className="pd-card-h">
              <span>최근 상담 진행 내역</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <ul className="pd-list">
              {RECENT_CONSULTS.map((item, i) => (
                <li key={i} className="pd-list-item">
                  <img className="pd-av-img" src={item.avatar} alt={item.name} />
                  <div className="pd-list-info">
                    <div className="pd-list-name">{item.name}</div>
                    <div className="pd-list-desc">{item.desc}</div>
                  </div>
                  <span className={`pd-tag pd-tag--${item.tagTone}`}>{item.tag}</span>
                </li>
              ))}
            </ul>
          </div>

          {/* 영업궁합 */}
          <div className="pd-card pd-card--goonghap">
            <div className="pd-card-h">
              <span>영업궁합</span>
            </div>

            <div className="pd-goonghap-body">
              <div className="pd-goonghap-donut">
                <svg viewBox="0 0 120 120" className="pd-donut-svg">
                  <circle cx="60" cy="60" r="48" fill="none" stroke="#E8F5EC" strokeWidth="10" />
                  <circle cx="60" cy="60" r="48" fill="none" stroke="#22C584" strokeWidth="10"
                    strokeDasharray="301.59" strokeDashoffset="54.3"
                    strokeLinecap="round" transform="rotate(-90 60 60)" />
                </svg>
                <div className="pd-goonghap-donut-center">
                  <div className="pd-goonghap-donut-label">예상 성사율</div>
                  <div className="pd-goonghap-donut-value">{GOONGHAP.matchScore}%</div>
                </div>
              </div>

              <div className="pd-goonghap-info">
                <div className="pd-goonghap-name-row">
                  <span className="pd-goonghap-name"><strong>{GOONGHAP.partnerName}</strong> 님</span>
                  <button type="button" className="pd-goonghap-change">변경</button>
                </div>
                <div className="pd-goonghap-row">
                  <div className="pd-goonghap-row-label">고객 성향</div>
                  <div className="pd-goonghap-traits">
                    {GOONGHAP.traits.map((t) => (
                      <span key={t} className="pd-goonghap-trait">{t}</span>
                    ))}
                  </div>
                </div>
                <div className="pd-goonghap-row">
                  <div className="pd-goonghap-row-label">추천 상품군</div>
                  <div className="pd-goonghap-row-value">{GOONGHAP.productSuggestion}</div>
                </div>
              </div>

              <div className="pd-goonghap-strategy">
                <div className="pd-goonghap-headline">
                  {GOONGHAP.partnerName}님과 {GOONGHAP.myName}님과의 영업궁합 점수는 <strong>{GOONGHAP.matchScore}점</strong>입니다.
                </div>
                <div className="pd-goonghap-row">
                  <div className="pd-goonghap-row-label">추천 전략</div>
                  <div className="pd-goonghap-row-value">{GOONGHAP.strategy}</div>
                </div>
                <div className="pd-goonghap-row">
                  <div className="pd-goonghap-row-label">주의 포인트</div>
                  <div className="pd-goonghap-row-value">{GOONGHAP.caution}</div>
                </div>
              </div>
            </div>

            <div className="pd-goonghap-meta">
              <span className="pd-goonghap-meta-label">진행단계</span>
              <span className="pd-tag pd-tag--orange">{GOONGHAP.stage}</span>
              <span className="pd-goonghap-meta-divider" />
              <span className="pd-goonghap-meta-label">최근 상담일</span>
              <span className="pd-goonghap-meta-value">{GOONGHAP.lastConsultDate}</span>
            </div>
          </div>
        </section>

        {/* ── Row 3: 공지 + DB 사용 현황 + 추천 상품 ── */}
        <section className="pd-row pd-row--news">
          {/* 주요 소식 & 공지사항 */}
          <div className="pd-card pd-card--news pd-card--clickable" onClick={() => navigate('/planner/notice')}>
            <div className="pd-card-h">
              <span>주요 소식 & 공지사항</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-news-grid">
              <div className="pd-news-featured">
                <div className="pd-news-featured-thumb" aria-hidden="true">
                  <span className="pd-news-featured-badge">{NEWS_FEATURED.badge}</span>
                </div>
                <div className="pd-news-featured-body">
                  <div className="pd-news-featured-title">{NEWS_FEATURED.title}</div>
                  <div className="pd-news-featured-desc">{NEWS_FEATURED.desc}</div>
                  <div className="pd-news-featured-date">{NEWS_FEATURED.date}</div>
                </div>
              </div>
              <ul className="pd-news-list">
                {NEWS_LIST.map((item, i) => (
                  <li key={i} className="pd-news-item">
                    <div className="pd-news-item-top">
                      <span className={`pd-news-tag pd-news-tag--${item.tag === '뉴스' ? 'news' : item.tag === '교육' ? 'edu' : item.tag === '이벤트' ? 'event' : 'soft'}`}>{item.tag}</span>
                      <span className="pd-news-item-title">{item.title}</span>
                    </div>
                    <div className="pd-news-item-meta">{item.meta}</div>
                  </li>
                ))}
              </ul>
            </div>
          </div>

          {/* DB 사용 현황 */}
          <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
            <div className="pd-card-h">
              <span>DB 사용 현황</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-db-body">
              <div className="pd-db-donut">
                <svg viewBox="0 0 120 120" className="pd-donut-svg">
                  <circle cx="60" cy="60" r="48" fill="none" className="pd-db-donut-track" strokeWidth="10" />
                  <circle cx="60" cy="60" r="48" fill="none" className="pd-db-donut-fill" strokeWidth="10"
                    strokeDasharray="301.59" strokeDashoffset="66.35"
                    strokeLinecap="round" transform="rotate(-90 60 60)" />
                </svg>
                <div className="pd-db-donut-center">
                  <div className="pd-db-donut-label">상담률</div>
                  <div className="pd-db-donut-value">78%</div>
                </div>
              </div>
              <div className="pd-db-total">
                <span className="pd-db-total-label">총 할당 DB</span>
                <div className="pd-db-total-row">
                  <span className="pd-db-total-value">42</span>
                  <span className="pd-db-total-unit">건</span>
                  <span className="pd-db-total-delta">↗ +5 (신규)</span>
                </div>
              </div>
            </div>
            <div className="pd-db-foot">
              <div className="pd-db-foot-item">
                <span className="pd-db-foot-dot pd-db-foot-dot--orange" />
                <span className="pd-db-foot-label">진행중</span>
                <span className="pd-db-foot-value">32</span>
              </div>
              <div className="pd-db-foot-item">
                <span className="pd-db-foot-dot pd-db-foot-dot--gray" />
                <span className="pd-db-foot-label">대기/부재</span>
                <span className="pd-db-foot-value">10</span>
              </div>
            </div>
          </div>

          {/* 이 달의 추천 보험 상품 */}
          <div className="pd-card pd-card--prod pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
            <div className="pd-card-h">
              <span>이 달의 추천 보험 상품</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-prod-chips">
              {PRODUCT_CHIPS.map((c) => (
                <button
                  key={c}
                  type="button"
                  className={`pd-prod-chip${activeProductChip === c ? ' is-active' : ''}`}
                  onClick={(e) => { e.stopPropagation(); setActiveProductChip(c); setProductPage(0); }}
                >
                  {c}
                </button>
              ))}
            </div>
            <div className="pd-prod-viewport">
              <div
                className="pd-prod-track"
                style={{ transform: `translateX(calc(-${productPage} * (100% + 20px)))` }}
              >
                {products.map((p, i) => (
                  <div key={i} className="pd-prod-feature" aria-hidden={i !== productPage}>
                    <div className="pd-prod-feature-icon">
                      <ShieldCrossIcon size={96} />
                    </div>
                    <span className="pd-prod-feature-badge">{p.badge}</span>
                    <div className="pd-prod-feature-title">{p.title}</div>
                    <div className="pd-prod-feature-desc">{p.desc}</div>
                    <button type="button" className="pd-prod-feature-cta">상세 설계 확인 →</button>
                  </div>
                ))}
              </div>
            </div>
            <div className="pd-prod-dots" aria-label="페이지">
              {products.map((_, i) => (
                <button
                  key={i}
                  type="button"
                  aria-label={`${i + 1}번째 상품`}
                  className={`pd-prod-dot${productPage === i ? ' is-active' : ''}`}
                  onClick={(e) => { e.stopPropagation(); setProductPage(i); }}
                />
              ))}
            </div>
          </div>
        </section>

        {/* ── Row 4: 교육 영상 + DB 스토어 ── */}
        <section className="pd-row pd-row--bottom">
          {/* 이 달의 추천 교육 영상 */}
          <div className="pd-card pd-card--videos pd-card--clickable" onClick={() => navigate('/planner/education')}>
            <div className="pd-card-h">
              <span>이 달의 추천 교육 영상</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-video-grid">
              {RECOMMENDED_VIDEOS.map((video, i) => (
                <div key={i} className="pd-video-card">
                  <div className="pd-video-thumb" style={{ background: video.bg }}>
                    <div className="pd-video-poster-eyebrow">{video.posterEyebrow}</div>
                    <div className="pd-video-poster-headline">{video.posterHeadline}</div>
                  </div>
                  <div className="pd-video-info">
                    <div className="pd-video-tags">
                      {video.tags.map((t) => {
                        const tone =
                          t === '중급' ? 'green'
                          : t === '입문' ? 'gray'
                          : 'blue';
                        return (
                          <span key={t} className={`pd-video-tag-chip pd-video-tag-chip--${tone}`}>{t}</span>
                        );
                      })}
                    </div>
                    <div className="pd-video-title">{video.title}</div>
                    <div className="pd-video-desc">{video.desc}</div>
                    <div className="pd-video-instructor">{video.instructor}</div>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* DB 스토어 */}
          <div className="pd-card pd-card--db-store pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
            <div className="pd-card-h">
              <span>DB 스토어</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-dbs-point">
              <div className="pd-dbs-point-left">
                <span className="pd-dbs-point-label">보유 포인트</span>
                <span className="pd-dbs-point-value"><strong>25,000</strong> P</span>
              </div>
              <button type="button" className="pd-dbs-point-charge" onClick={(e) => { e.stopPropagation(); navigate('/planner/point-charge'); }}>충전</button>
            </div>
            <ul className="pd-dbs-list">
              {DB_STORE_ITEMS.map((item, i) => (
                <li key={i} className="pd-dbs-item">
                  <img className="pd-dbs-item-logo" src={item.logo} alt={item.title} />
                  <div className="pd-dbs-item-body">
                    <div className="pd-dbs-item-row">
                      <div className="pd-dbs-item-title">
                        {item.tag && <span className={`pd-dbs-item-tag pd-dbs-item-tag--${item.tag === '신규입고' ? 'new' : item.tag === '업데이트' ? 'update' : 'reco'}`}>[{item.tag}]</span>}
                        <span>{item.title}</span>
                      </div>
                      <span className="pd-dbs-item-meta">{item.meta}</span>
                    </div>
                    <div className="pd-dbs-item-desc">{item.desc}</div>
                  </div>
                </li>
              ))}
            </ul>
          </div>
        </section>

        {/* Chatbot FAB */}
        <button className="pd-chatbot-fab" aria-label="챗봇 열기">
          <img src="/dashboard/chatbot.png" alt="" />
        </button>
      </div>
    </div>
  );
}
