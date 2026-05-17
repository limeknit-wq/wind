import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import { ShieldCrossIcon } from '../../components/shared/icons';
import PlannerTopBar from '../../components/fc/PlannerTopBar';

/* ── Mock 데이터 ── */
const TODAY_SCHEDULE = [
  { time: '09:30', title: '보장 분석: 종신보험', desc: '고객: 이민수 · Zoom 화상', tone: 'blue' as const },
  { time: '11:00', title: '신규 고객 상담', desc: '소개: 김철수 팀장님', tone: 'blue' as const },
  { time: '14:00', title: '지점 전략 회의', desc: '11월 목표 달성 전략 공유', tone: 'purple' as const },
  { time: '15:30', title: '자녀보험 견적 미팅', desc: '고객: 박은영 · 대면 상담', tone: 'blue' as const },
  { time: '17:00', title: '제휴사 콜백', desc: '메가케어 11월 캠페인 일정 조율', tone: 'purple' as const },
];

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
  title: '11월 보험 상품 개정 및\n인수 기준 주요 변경 사항',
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
const FEATURED_PRODUCT = {
  badge: '판매 1위',
  title: '시그니처 암보험 (갱신형) Type A',
  desc: '표적항암 약물허가 치료비\n최대 1억 보장 및 진단비 즉시 지급',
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
const DB_STORE_ITEMS: { tag?: DBStoreTag; title: string; desc: string; meta: string }[] = [
  { tag: '신규입고', title: '다큐상조 DB', desc: '신규 입고 DB를 확인해보세요.', meta: '30분 전' },
  { tag: '업데이트', title: '차금차금 DB', desc: '새로운 DB 데이터가 추가되었습니다.', meta: '1시간 전' },
  { tag: '추천', title: '지문적성 DB', desc: '3040\n학부모 타겟팅', meta: '1일 전' },
  { title: '메가케어 DB', desc: '결제완료 | 35,000원', meta: '12.01' },
];

export default function PlannerDashboard() {
  const navigate = useNavigate();
  const { user } = useAuth();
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
            <div className="pd-hero-stat">
              <div className="pd-hero-stat-label">서울시 가산동</div>
              <div className="pd-hero-stat-value">
                <span className="pd-hero-weather-icon">☀️</span>
                <strong>19.5°</strong>
                <span className="pd-hero-weather-range">12° / 22°</span>
              </div>
              <div className="pd-hero-weather-air">
                <span className="pd-hero-weather-air-item">미세 <strong>좋음</strong></span>
                <span className="pd-hero-lucky-divider" />
                <span className="pd-hero-weather-air-item">초미세 <strong>좋음</strong></span>
              </div>
            </div>

            {/* 오늘의 운세 */}
            <div className="pd-hero-stat pd-hero-stat--insight">
              <img className="pd-hero-stat-icon" src="/dashboard/stat-fortune.png" alt="" />
              <div className="pd-hero-stat-label">오늘의 운세</div>
              <div className="pd-hero-insight-text">
                오늘 <strong>김철수</strong> 님 등의 안부 전화를 하기 좋은 날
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
          {/* 오늘의 일정 */}
          <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/schedule')}>
            <div className="pd-card-h">
              <span>오늘의 일정</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <ul className="pd-sched-list">
              {TODAY_SCHEDULE.map((item, i) => (
                <li key={i} className={`pd-sched-item pd-sched-item--${item.tone}`}>
                  <span className="pd-sched-time">{item.time}</span>
                  <div className="pd-sched-info">
                    <div className="pd-sched-title">{item.title}</div>
                    <div className="pd-sched-desc">{item.desc}</div>
                  </div>
                </li>
              ))}
            </ul>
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
                  <text x="60" y="55" textAnchor="middle" fontSize="11" fill="#696969">예상 성사율</text>
                  <text x="60" y="78" textAnchor="middle" fontSize="22" fontWeight="700" fill="#1C1C1C">{GOONGHAP.matchScore}%</text>
                </svg>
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
                    <span className={`pd-news-tag pd-news-tag--${item.tag === '뉴스' ? 'news' : item.tag === '교육' ? 'edu' : item.tag === '이벤트' ? 'event' : 'soft'}`}>{item.tag}</span>
                    <div className="pd-news-item-body">
                      <div className="pd-news-item-title">{item.title}</div>
                      <div className="pd-news-item-meta">{item.meta}</div>
                    </div>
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
              <svg viewBox="0 0 140 140" className="pd-donut-svg">
                <circle cx="70" cy="70" r="56" fill="none" stroke="#F1F1F1" strokeWidth="12" />
                <circle cx="70" cy="70" r="56" fill="none" stroke="#FF7033" strokeWidth="12"
                  strokeDasharray="351.86" strokeDashoffset="77.4"
                  strokeLinecap="round" transform="rotate(-90 70 70)" />
                <text x="70" y="66" textAnchor="middle" fontSize="13" fill="#989898">상담률</text>
                <text x="70" y="92" textAnchor="middle" fontSize="24" fontWeight="700" fill="#1C1C1C">78%</text>
              </svg>
              <div className="pd-db-total">
                <span className="pd-db-total-label">총 할당 DB</span>
                <div className="pd-db-total-row">
                  <span className="pd-db-total-value">42</span>
                  <span className="pd-db-total-unit">건</span>
                  <span className="pd-db-total-delta">+5 (신규)</span>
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
              {PRODUCT_CHIPS.map((c, i) => (
                <span key={c} className={`pd-prod-chip${i === 0 ? ' is-active' : ''}`}>{c}</span>
              ))}
            </div>
            <div className="pd-prod-feature">
              <div className="pd-prod-feature-icon">
                <ShieldCrossIcon size={96} />
              </div>
              <span className="pd-prod-feature-badge">{FEATURED_PRODUCT.badge}</span>
              <div className="pd-prod-feature-title">{FEATURED_PRODUCT.title}</div>
              <div className="pd-prod-feature-desc">{FEATURED_PRODUCT.desc}</div>
              <button type="button" className="pd-prod-feature-cta">상세 설계 확인</button>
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
                      {video.tags.map((t) => (
                        <span key={t} className="pd-video-tag-chip">{t}</span>
                      ))}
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
                  <div className="pd-dbs-item-row">
                    <div className="pd-dbs-item-title">
                      {item.tag && <span className={`pd-dbs-item-tag pd-dbs-item-tag--${item.tag === '신규입고' ? 'new' : item.tag === '업데이트' ? 'update' : 'reco'}`}>[{item.tag}]</span>}
                      <span>{item.title}</span>
                    </div>
                    <span className="pd-dbs-item-meta">{item.meta}</span>
                  </div>
                  <div className="pd-dbs-item-desc">{item.desc}</div>
                </li>
              ))}
            </ul>
          </div>
        </section>

        {/* Chatbot FAB */}
        <button className="pd-chatbot-fab" aria-label="챗봇 열기">
          <span className="material-symbols-rounded">smart_toy</span>
        </button>
      </div>
    </div>
  );
}
