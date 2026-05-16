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
  title: '11월 핵심 판매 포인트 정리',
  desc: '핵심 보험 상품의 판매 포인트와 화법 가이드를 한눈에 정리했습니다.',
  badge: '소식',
};

const NEWS_LIST = [
  { tag: '공지', title: '11월 영업 평가 기준 안내' },
  { tag: '소식', title: '신상품 출시 — 메가케어 플러스' },
  { tag: '공지', title: '시스템 정기 점검 (11/20 02:00 ~ 06:00)' },
  { tag: '소식', title: '4분기 우수 FC 시상식 안내' },
];

const RECOMMENDED_VIDEOS = [
  { title: '거절 처리를 기회로 바꾸는 3단계 화법', duration: '12:34', tag: '베스트' },
  { title: '계약 마무리 마지막 5분의 기술', duration: '08:15', tag: '신규' },
];

const DB_RECOMMENDATIONS = [
  { name: '김철수', desc: '40대 / 가망 고객', points: '25,000 P', avatar: '/planner/av_1.png' },
  { name: '박지영', desc: '30대 / 자동차 관심', points: '18,000 P', avatar: '/planner/av_2.png' },
  { name: '이서연', desc: '50대 / 종신 가입자', points: '15,000 P', avatar: '/planner/av_1.png' },
  { name: '최도현', desc: '40대 / 가족력 있음', points: '22,000 P', avatar: '/planner/av_2.png' },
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
                <div className="pd-news-featured-badge">{NEWS_FEATURED.badge}</div>
                <div className="pd-news-featured-title">{NEWS_FEATURED.title}</div>
                <div className="pd-news-featured-desc">{NEWS_FEATURED.desc}</div>
              </div>
              <ul className="pd-news-list">
                {NEWS_LIST.map((item, i) => (
                  <li key={i} className="pd-news-item">
                    <span className={`pd-news-tag pd-news-tag--${item.tag === '공지' ? 'notice' : 'soft'}`}>{item.tag}</span>
                    <span className="pd-news-title">{item.title}</span>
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
              <svg viewBox="0 0 120 120" className="pd-donut-svg">
                <circle cx="60" cy="60" r="48" fill="none" stroke="#F1F1F1" strokeWidth="10" />
                <circle cx="60" cy="60" r="48" fill="none" stroke="#FF7033" strokeWidth="10"
                  strokeDasharray="301.59" strokeDashoffset="66.35"
                  strokeLinecap="round" transform="rotate(-90 60 60)" />
                <text x="60" y="58" textAnchor="middle" fontSize="26" fontWeight="700" fill="#1C1C1C">78%</text>
                <text x="60" y="76" textAnchor="middle" fontSize="11" fill="#989898">사용률</text>
              </svg>
              <div className="pd-db-stat">
                <span className="pd-db-stat-label">총 할당 DB</span>
                <span className="pd-db-stat-value"><strong>42</strong> 건</span>
              </div>
            </div>
          </div>

          {/* 추천 보장 상품 */}
          <div className="pd-card pd-card--prod pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
            <div className="pd-card-h">
              <span>이 달의 추천 보장 상품</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-prod-body">
              <div className="pd-prod-icon">
                <ShieldCrossIcon size={56} />
              </div>
              <div className="pd-prod-info">
                <div className="pd-prod-eyebrow">건강 보장 추천</div>
                <div className="pd-prod-title">Type A</div>
                <div className="pd-prod-desc">40대 직장인에게 최적화된 종합 건강 보장 패키지</div>
              </div>
            </div>
          </div>
        </section>

        {/* ── Row 4: 교육 영상 + DB 추천 ── */}
        <section className="pd-row pd-row--bottom">
          {/* 추천 교육 영상 */}
          <div className="pd-card pd-card--videos pd-card--clickable" onClick={() => navigate('/planner/education')}>
            <div className="pd-card-h">
              <span>이 달의 추천 교육 영상</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-video-grid">
              {RECOMMENDED_VIDEOS.map((video, i) => (
                <div key={i} className="pd-video-card">
                  <div className={`pd-video-thumb pd-video-thumb--${i === 0 ? 'a' : 'b'}`}>
                    <span className="pd-video-tag">{video.tag}</span>
                    <span className="pd-video-duration">{video.duration}</span>
                  </div>
                  <div className="pd-video-title">{video.title}</div>
                </div>
              ))}
            </div>
          </div>

          {/* DB 추천 */}
          <div className="pd-card pd-card--db-recom pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
            <div className="pd-card-h">
              <span>DB 추천</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <ul className="pd-recom-list">
              {DB_RECOMMENDATIONS.map((item, i) => (
                <li key={i} className="pd-recom-item">
                  <img className="pd-av-img" src={item.avatar} alt={item.name} />
                  <div className="pd-recom-info">
                    <div className="pd-recom-name">{item.name}</div>
                    <div className="pd-recom-desc">{item.desc}</div>
                  </div>
                  <div className="pd-recom-points">{item.points}</div>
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
