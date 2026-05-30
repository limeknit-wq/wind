import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import { ShieldCrossIcon } from '../../components/shared/icons';
import PlannerTopBar from '../../components/fc/PlannerTopBar';
import { plannerApi } from '../../api/100_planner';
import { PlannerCustomerPickerModal, PaymentDetailModal } from '../../components/fc';
import type {
  PlannerCustomerListItem,
  PlannerCustomerProgressStatus,
  PlannerCustomerStatusCounts,
  PlannerEducationProductListItem,
  PlannerEducationType,
  PlannerFortuneDetail,
  PlannerMatchDetail,
  PlannerMonthlyGoalDetail,
  PlannerNewsListItem,
  PlannerNoticeListItem,
  PlannerPaymentListItem,
  PlannerPaymentStatus,
  PlannerPointBalance,
  PlannerScheduleItem,
  PlannerScheduleType,
  PlannerWeatherDetail,
} from '../../types';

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

/** PlannerCustomers 의 fcc-status-badge 와 동일 매핑. */
function statusToBadgeKey(s: PlannerCustomerProgressStatus): 'wait' | 'progress' | 'contract' | 'cancel' {
  switch (s) {
    case '대기': return 'wait';
    case '진행': return 'progress';
    case '계약': return 'contract';
    case '취소': return 'cancel';
  }
}

/** 영업궁합 도넛 stroke-dashoffset 계산 (반지름 48 기준 원주 ≈ 301.59). */
const GOONGHAP_CIRCUMFERENCE = 301.59;
function goonghapDashOffset(percent: number | null | undefined): number {
  if (percent == null || percent < 0) return GOONGHAP_CIRCUMFERENCE;
  const clamped = Math.max(0, Math.min(100, percent));
  return GOONGHAP_CIRCUMFERENCE * (1 - clamped / 100);
}

/** 공지 카테고리 → 태그 톤 매핑 (.pd-news-tag--* 재사용) */
function noticeCategoryToToneKey(c: string): 'notice' | 'news' | 'edu' | 'event' | 'soft' {
  switch (c) {
    case '공지사항': return 'notice';
    case '보도자료': return 'news';
    case '영업자료': return 'edu';
    case '이벤트': return 'event';
    default: return 'soft';
  }
}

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

/** OpenWeather icon code → emoji. 야간(n) 도 일단 day 와 동일 표시 (대시보드는 낮 위주 사용). */
function weatherIconToEmoji(code: string | null): string {
  if (!code) return '⛅';
  const k = code.slice(0, 2);  // 01d → 01, drop d/n suffix
  switch (k) {
    case '01': return code.endsWith('n') ? '🌙' : '☀️';
    case '02': return '🌤️';
    case '03': return '⛅';
    case '04': return '☁️';
    case '09': return '🌧️';
    case '10': return '🌦️';
    case '11': return '⛈️';
    case '13': return '❄️';
    case '50': return '🌫️';
    default: return '⛅';
  }
}

/** "서울특별시 중구 명동" → "중구 명동" (라벨 공간 절약). region1(시도) 제거. */
function shortenLocation(raw: string | null): string {
  if (!raw) return '';
  const parts = raw.trim().split(/\s+/);
  if (parts.length <= 1) return raw;
  return parts.slice(1).join(' ');
}

/** 강의 태그 — 교육특강 카탈로그(.fce-tag) 와 동일 매핑. 알 수 없는 태그는 special 색. */
type EduTagBadge = { label: string; type: 'best' | 'new' | 'premium' | 'live' | 'special' };
function mapEduTag(raw: string): EduTagBadge {
  const k = raw.trim().toLowerCase();
  if (k === 'best' || k === '베스트') return { label: 'BEST', type: 'best' };
  if (k === 'new' || k === '신규') return { label: 'NEW', type: 'new' };
  if (k === 'premium' || k === '프리미엄') return { label: 'PREMIUM', type: 'premium' };
  if (k === 'live' || k === '라이브') return { label: 'LIVE', type: 'live' };
  return { label: raw, type: 'special' };
}

/** 결제 상품명 키워드 → 로고 매핑. 매칭 실패 시 default 로고. */
function dbStoreLogoFor(orderName: string): string {
  if (orderName.includes('메가케어')) return '/dbstore/logo_megacare.png';
  if (orderName.includes('다큐상조')) return '/dbstore/logo_docu.png';
  if (orderName.includes('차금차금')) return '/dbstore/logo_cha.png';
  if (orderName.includes('지문적성')) return '/dbstore/logo_print.png';
  if (orderName.includes('환급금')) return '/dbstore/logo_re.png';
  return '/dbstore/logo_default.png';
}

/** PlannerPaymentStatus → 카드 한글 라벨 + 색 키. */
function dbStoreStatusLabel(s: PlannerPaymentStatus): { label: string; tone: 'done' | 'cancel' | 'pending' } {
  switch (s) {
    case 'DONE': return { label: '결제완료', tone: 'done' };
    case 'CANCELED': return { label: '취소', tone: 'cancel' };
    case 'PARTIAL_CANCELED': return { label: '부분취소', tone: 'cancel' };
    case 'WAITING_FOR_DEPOSIT': return { label: '입금대기', tone: 'pending' };
    case 'IN_PROGRESS':
    case 'READY': return { label: '진행중', tone: 'pending' };
    case 'ABORTED':
    case 'EXPIRED':
    case 'FAILED': return { label: '실패', tone: 'cancel' };
    default: return { label: s, tone: 'pending' };
  }
}

/** "2026-05-30 12:30" 또는 yyyy-MM-dd... → "MM.DD". 파싱 실패 시 원본. */
function formatDbStoreMeta(s: string | null): string {
  if (!s) return '';
  const m = s.match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (!m) return s;
  return `${m[2]}.${m[3]}`;
}

export default function PlannerDashboard() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const [activeProductChip, setActiveProductChip] = useState<ProductChip>('전체');
  const [productPage, setProductPage] = useState(0);
  const products = FEATURED_PRODUCTS[activeProductChip];

  /* 오늘의 운세 — Gemini lazy 생성. pending 응답이면 3초 폴링, ready/failed 면 중단. */
  const [fortune, setFortune] = useState<PlannerFortuneDetail | null>(null);
  const [fortuneOpen, setFortuneOpen] = useState(false);
  const fortunePollRef = useRef<number | null>(null);

  const fetchFortune = async () => {
    try {
      const res = await plannerApi.fortune.getToday();
      const data = res.data;
      if (data && !Array.isArray(data)) setFortune(data);
    } catch { /* 무시 — 다음 폴링/마운트에서 재시도 */ }
  };
  const retryFortune = async () => {
    try {
      const res = await plannerApi.fortune.retry();
      const data = res.data;
      if (data && !Array.isArray(data)) setFortune(data);
    } catch { /* 무시 */ }
  };

  useEffect(() => {
    fetchFortune();
    return () => { if (fortunePollRef.current) window.clearInterval(fortunePollRef.current); };
  }, []);

  // pending 일 때만 3초 폴링. ready/failed 도달 시 자동 중단.
  useEffect(() => {
    if (fortune?.status !== 'pending') {
      if (fortunePollRef.current) {
        window.clearInterval(fortunePollRef.current);
        fortunePollRef.current = null;
      }
      return;
    }
    if (fortunePollRef.current) return;  // 이미 폴링 중
    fortunePollRef.current = window.setInterval(fetchFortune, 3000);
    return () => {
      if (fortunePollRef.current) {
        window.clearInterval(fortunePollRef.current);
        fortunePollRef.current = null;
      }
    };
  }, [fortune?.status]);

  /* 이번 달 목표 — plannerApi.goal.getCurrent(). 실적(달성 건수) 은 별도 API 미구현이라 0 고정. */
  const [monthlyGoal, setMonthlyGoal] = useState<PlannerMonthlyGoalDetail | null>(null);
  useEffect(() => {
    plannerApi.goal.getCurrent()
      .then((res) => {
        const data = res.data;
        // 인터셉터가 content:null 을 [] 로 변환할 수 있어 array 체크
        setMonthlyGoal(data && !Array.isArray(data) ? data : null);
      })
      .catch(() => setMonthlyGoal(null));
  }, []);
  const achievedContracts = 0;  // TODO: 본인 계약 달성 카운트 API 만들면 교체
  const goalContracts = monthlyGoal?.goalContracts ?? 0;
  const goalPercent = goalContracts > 0
    ? Math.min(100, Math.round((achievedContracts / goalContracts) * 100))
    : 0;

  /* 오늘의 일정 — plannerApi.schedule.getByDate() (서버 today 기본) */
  const [todaySchedules, setTodaySchedules] = useState<PlannerScheduleItem[] | null>(null);
  useEffect(() => {
    plannerApi.schedule.getByDate()
      .then((res) => setTodaySchedules(res.data))
      .catch(() => setTodaySchedules([]));
  }, []);

  /* 최근 상담 진행 내역 + DB 사용 현황 — 같은 호출에서 statusCounts 도 받아 둘 다 채움 */
  const [recentCustomers, setRecentCustomers] = useState<PlannerCustomerListItem[] | null>(null);
  const [customerStatusCounts, setCustomerStatusCounts] = useState<PlannerCustomerStatusCounts | null>(null);
  useEffect(() => {
    plannerApi.customer.getList({ sort: '최근 접촉일순', size: 10, page: 0 })
      .then((res) => {
        setRecentCustomers(res.data.content);
        setCustomerStatusCounts(res.data.statusCounts ?? null);
      })
      .catch(() => { setRecentCustomers([]); setCustomerStatusCounts(null); });
  }, []);

  /* DB 스토어 카드 — 보유 포인트 + 본인 DB 상품 결제 최근 4건. */
  const [pointBalance, setPointBalance] = useState<PlannerPointBalance | null>(null);
  const [dbPayments, setDbPayments] = useState<PlannerPaymentListItem[] | null>(null);
  const [dbPaymentDetailOrderId, setDbPaymentDetailOrderId] = useState<string | null>(null);
  const [dbPaymentsReloadTick, setDbPaymentsReloadTick] = useState(0);
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => {
        const data = res.data;
        if (data && !Array.isArray(data)) setPointBalance(data);
      })
      .catch(() => setPointBalance(null));
    plannerApi.payment.getList({ purpose: 'DB_PURCHASE', page: 0, size: 4 })
      .then((res) => setDbPayments(res.data.content))
      .catch(() => setDbPayments([]));
  }, [dbPaymentsReloadTick]);

  /** DB 사용 현황 카드용 파생값 — 상담률 = (대기 빼고 전부)/전체 (취소 포함). */
  const dbTotal = customerStatusCounts?.['전체'] ?? 0;
  const dbWaiting = customerStatusCounts?.['대기'] ?? 0;
  const dbCompleted = Math.max(0, dbTotal - dbWaiting);  // 상담완료 = 진행+계약+취소
  const dbConsultRate = dbTotal > 0 ? Math.round((dbCompleted / dbTotal) * 100) : 0;
  const dbDonutOffset = GOONGHAP_CIRCUMFERENCE * (1 - dbConsultRate / 100);

  /* 추천 교육 영상 — 인기순(BEST 태그) 우선 2건, 부족하면 최신 등록순으로 fill. types 도 한 번만 fetch. */
  const [recommendedEdus, setRecommendedEdus] = useState<PlannerEducationProductListItem[] | null>(null);
  const [eduTypes, setEduTypes] = useState<PlannerEducationType[]>([]);
  useEffect(() => {
    plannerApi.education.listTypes().then((r) => setEduTypes(r.data)).catch(() => setEduTypes([]));
    (async () => {
      try {
        const popular = await plannerApi.education.list({ tag: 'BEST', page: 0, size: 2 });
        const items: PlannerEducationProductListItem[] = popular.data.content.slice(0, 2);
        if (items.length < 2) {
          const latest = await plannerApi.education.list({ page: 0, size: 2 + items.length });
          const ownedIds = new Set(items.map((x) => x.id));
          for (const it of latest.data.content) {
            if (items.length >= 2) break;
            if (!ownedIds.has(it.id)) items.push(it);
          }
        }
        setRecommendedEdus(items);
      } catch { setRecommendedEdus([]); }
    })();
  }, []);
  /** typeCode → label (예: "db활용법" → "DB 활용법") */
  const eduTypeLabel = (code: string) =>
    eduTypes.find((t) => t.code === code)?.label ?? code;

  /* 주요 소식: 왼쪽 featured = 가장 최근 뉴스 1건, 오른쪽 list = 공지 4건 */
  const [featuredNews, setFeaturedNews] = useState<PlannerNewsListItem | null | undefined>(undefined);  // undefined=loading
  const [recentNotices, setRecentNotices] = useState<PlannerNoticeListItem[] | null>(null);
  useEffect(() => {
    plannerApi.news.getList({ page: 0, size: 1, keyword: '보험' })
      .then((res) => setFeaturedNews(res.data.content[0] ?? null))
      .catch(() => setFeaturedNews(null));
    plannerApi.notice.getList({ page: 0, size: 4 })
      .then((res) => setRecentNotices(res.data.content))
      .catch(() => setRecentNotices([]));
  }, []);

  /* 영업궁합 — Gemini lazy. PENDING 시 3초 폴링. 변경 모달로 다른 고객 선택 가능. */
  const [match, setMatch] = useState<PlannerMatchDetail | null>(null);
  const [matchPickerOpen, setMatchPickerOpen] = useState(false);
  const matchPollRef = useRef<number | null>(null);

  const fetchMatch = async () => {
    try {
      const res = await plannerApi.match.getToday();
      const data = res.data;
      if (data && !Array.isArray(data)) setMatch(data);
    } catch { /* 무시 — 다음 폴링/마운트에서 재시도 */ }
  };
  const retryMatch = async () => {
    try {
      const res = await plannerApi.match.retry();
      const data = res.data;
      if (data && !Array.isArray(data)) setMatch(data);
    } catch { /* 무시 */ }
  };
  const changeMatchCustomer = async (customerId: number) => {
    try {
      const res = await plannerApi.match.change(customerId);
      const data = res.data;
      if (data && !Array.isArray(data)) setMatch(data);
    } catch { /* 무시 */ }
  };

  useEffect(() => {
    fetchMatch();
    return () => { if (matchPollRef.current) window.clearInterval(matchPollRef.current); };
  }, []);

  useEffect(() => {
    if (match?.status !== 'pending') {
      if (matchPollRef.current) {
        window.clearInterval(matchPollRef.current);
        matchPollRef.current = null;
      }
      return;
    }
    if (matchPollRef.current) return;
    matchPollRef.current = window.setInterval(fetchMatch, 3000);
    return () => {
      if (matchPollRef.current) {
        window.clearInterval(matchPollRef.current);
        matchPollRef.current = null;
      }
    };
  }, [match?.status]);

  /* 날씨 — 브라우저 geolocation → API. 권한 거부/실패 시 서울시청 폴백. 카드 클릭 시 상세 모달. */
  const [weather, setWeather] = useState<PlannerWeatherDetail | null | undefined>(undefined);  // undefined=loading
  const [weatherOpen, setWeatherOpen] = useState(false);
  useEffect(() => {
    const SEOUL_FALLBACK = { lat: 37.5665, lon: 126.9780 };
    const fetchWeather = (lat: number, lon: number) => {
      plannerApi.weather.getCurrent(lat, lon)
        .then((res) => setWeather(res.data))
        .catch(() => setWeather(null));
    };
    if (!navigator.geolocation) {
      fetchWeather(SEOUL_FALLBACK.lat, SEOUL_FALLBACK.lon);
      return;
    }
    navigator.geolocation.getCurrentPosition(
      (pos) => fetchWeather(pos.coords.latitude, pos.coords.longitude),
      () => fetchWeather(SEOUL_FALLBACK.lat, SEOUL_FALLBACK.lon),
      { timeout: 5000, maximumAge: 30 * 60 * 1000 },
    );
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
            {/* 이번 달 목표 — 클릭 시 실적 리포트로 이동 */}
            <div
              className="pd-hero-stat pd-hero-stat--clickable"
              role="button"
              tabIndex={0}
              onClick={() => navigate('/planner/report')}
              onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') navigate('/planner/report'); }}
            >
              <img className="pd-hero-stat-icon" src="/dashboard/stat-target.png" alt="" />
              <div className="pd-hero-stat-label">이번 달 목표</div>
              <div className="pd-hero-stat-value">
                <strong>{achievedContracts}</strong>
                <span className="pd-hero-stat-suffix">/ {goalContracts}건</span>
                <span className="pd-hero-stat-pct">({goalPercent}%)</span>
              </div>
              <div className="pd-hero-stat-bar"><div className="pd-hero-stat-fill" style={{ width: `${goalPercent}%` }} /></div>
            </div>

            {/* 예상 정산금 — 클릭 시 실적 리포트로 이동 */}
            <div
              className="pd-hero-stat pd-hero-stat--clickable"
              role="button"
              tabIndex={0}
              onClick={() => navigate('/planner/report')}
              onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') navigate('/planner/report'); }}
            >
              <img className="pd-hero-stat-icon" src="/dashboard/stat-revenue.png" alt="" />
              <div className="pd-hero-stat-label">예상 정산금</div>
              <div className="pd-hero-stat-value"><strong>1.25</strong> 억원</div>
              <div className="pd-hero-stat-sub pd-hero-stat-sub--row">
                <span className="pd-hero-stat-delta up">↗ 12%</span>
                <span className="pd-hero-stat-vs">전월 대비</span>
              </div>
            </div>

            {/* 날씨 — 좌표→OpenWeather + Kakao reverse. 위치 권한 거부 시 서울시청 폴백. 클릭 시 상세 모달. */}
            <div
              className={`pd-hero-stat pd-hero-stat--weather${weather ? ' pd-hero-stat--clickable' : ''}`}
              role={weather ? 'button' : undefined}
              tabIndex={weather ? 0 : -1}
              onClick={() => { if (weather) setWeatherOpen(true); }}
              onKeyDown={(e) => {
                if (weather && (e.key === 'Enter' || e.key === ' ')) setWeatherOpen(true);
              }}
            >
              <div className="pd-hero-stat-label">
                {weather === undefined ? '날씨 불러오는 중…' : (shortenLocation(weather?.location ?? null) || '위치 정보 없음')}
              </div>
              <div className="pd-weather-row">
                <span className="pd-weather-icon" aria-hidden>{weatherIconToEmoji(weather?.iconCode ?? null)}</span>
                <div className="pd-weather-now">
                  <div className="pd-weather-temp">
                    {weather?.temperature != null ? `${Math.round(weather.temperature)}°` : '--°'}
                  </div>
                  <div className="pd-weather-cond">{weather?.description ?? '-'}</div>
                </div>
                <div className="pd-weather-meta">
                  <div className="pd-weather-range">
                    <span className="pd-weather-low">{weather?.minTemp != null ? `${Math.round(weather.minTemp)}°` : '--°'}</span>
                    <span className="pd-weather-sep">/</span>
                    <span className="pd-weather-high">{weather?.maxTemp != null ? `${Math.round(weather.maxTemp)}°` : '--°'}</span>
                  </div>
                  <div className="pd-weather-air">
                    <span className="pd-weather-air-item">미세 <strong>{weather?.pm10Grade ?? '-'}</strong></span>
                    <span className="pd-weather-air-item">초미세 <strong>{weather?.pm25Grade ?? '-'}</strong></span>
                  </div>
                </div>
              </div>
            </div>

            {/* 오늘의 운세 — Gemini lazy. status 별 분기. */}
            <div
              className={`pd-hero-stat pd-hero-stat--insight${
                fortune?.status === 'ready' ? ' pd-hero-stat--clickable' : ''
              }`}
              role={fortune?.status === 'ready' ? 'button' : undefined}
              tabIndex={fortune?.status === 'ready' ? 0 : -1}
              onClick={() => { if (fortune?.status === 'ready') setFortuneOpen(true); }}
              onKeyDown={(e) => {
                if (fortune?.status === 'ready' && (e.key === 'Enter' || e.key === ' ')) setFortuneOpen(true);
              }}
            >
              <img className="pd-hero-stat-icon" src="/dashboard/stat-fortune.png" alt="" />
              <div className="pd-hero-stat-label">오늘의 운세</div>

              {(!fortune || fortune.status === 'pending') && (
                <div className="pd-fortune-skeleton" aria-label="운세 불러오는 중">
                  <div className="pd-fortune-skel-line pd-fortune-skel-line--lg" />
                  <div className="pd-fortune-skel-row">
                    <div className="pd-fortune-skel-chip" />
                    <div className="pd-fortune-skel-chip pd-fortune-skel-chip--sm" />
                  </div>
                </div>
              )}

              {fortune?.status === 'failed' && (
                <>
                  <div className="pd-hero-insight-text pd-fortune-failed">
                    운세 가져오기에 실패했어요
                  </div>
                  <button
                    type="button"
                    className="pd-fortune-retry-btn"
                    onClick={(e) => { e.stopPropagation(); retryFortune(); }}
                  >
                    다시 시도
                  </button>
                </>
              )}

              {fortune?.status === 'ready' && (
                <>
                  <div className="pd-hero-insight-text">
                    {fortune.advice ?? ''}
                  </div>
                  <div className="pd-hero-lucky">
                    {fortune.luckyColor && (
                      <span className="pd-hero-lucky-item">
                        <span className="pd-hero-lucky-label">행운의 색</span>
                        <span
                          className="pd-hero-lucky-swatch"
                          style={{ background: fortune.luckyColor.hex ?? '#1683FF' }}
                        />
                        <span className="pd-hero-lucky-value">{fortune.luckyColor.name ?? '-'}</span>
                      </span>
                    )}
                    {fortune.luckyColor && fortune.luckyNumber != null && (
                      <span className="pd-hero-lucky-divider" />
                    )}
                    {fortune.luckyNumber != null && (
                      <span className="pd-hero-lucky-item">
                        <span className="pd-hero-lucky-label">행운의 숫자</span>
                        <span className="pd-hero-lucky-value">{fortune.luckyNumber}</span>
                      </span>
                    )}
                  </div>
                </>
              )}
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

          {/* 최근 상담 진행 내역 — 본인 고객 최근 접촉일순 최대 10명 */}
          <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/customers')}>
            <div className="pd-card-h">
              <span>최근 상담 진행 내역</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <ul className="pd-list">
              {recentCustomers === null && (
                <li className="pd-list-empty">불러오는 중...</li>
              )}
              {recentCustomers !== null && recentCustomers.length === 0 && (
                <li className="pd-list-empty">표시할 고객이 없습니다.</li>
              )}
              {recentCustomers?.map((c) => {
                const initial = c.name.trim().charAt(0) || '?';
                const badgeKey = statusToBadgeKey(c.progressStatus);
                return (
                  <li
                    key={c.id}
                    className="pd-list-item pd-list-item--clickable"
                    onClick={(e) => { e.stopPropagation(); navigate(`/planner/customers/${c.id}`); }}
                  >
                    <span className={`pd-av-initial fcc-status-badge--${badgeKey}`} aria-hidden="true">
                      {initial}
                    </span>
                    <div className="pd-list-info">
                      <div className="pd-list-name">{c.name}</div>
                      {c.tags.length > 0 && (
                        <div className="pd-list-tags">
                          {c.tags.slice(0, 3).map((t) => (
                            <span key={t} className="fcc-tag">#{t}</span>
                          ))}
                        </div>
                      )}
                    </div>
                    <span className={`fcc-status-badge fcc-status-badge--${badgeKey}`}>
                      {c.progressStatus}
                    </span>
                  </li>
                );
              })}
            </ul>
          </div>

          {/* 영업궁합 */}
          <div className="pd-card pd-card--goonghap">
            <div className="pd-card-h">
              <span>영업궁합</span>
            </div>

            {/* 빈 상태 — 본인 고객 0건 */}
            {match?.status === 'empty' && (
              <div className="pd-goonghap-empty">
                <div className="pd-goonghap-empty-msg">고객을 먼저 등록하면<br />매일 자정 영업궁합이 분석돼요.</div>
                <button type="button" className="pd-goonghap-empty-btn" onClick={() => navigate('/planner/customers')}>
                  고객 등록하러 가기
                </button>
              </div>
            )}

            {/* 분석 중 / 결과 / 실패 — 카드 본문 */}
            {match?.status !== 'empty' && (
              <>
                <div className="pd-goonghap-body">
                  <div className="pd-goonghap-donut">
                    <svg viewBox="0 0 120 120" className="pd-donut-svg">
                      <circle cx="60" cy="60" r="48" fill="none" stroke="var(--bg-tertiary, #E8F5EC)" strokeWidth="10" />
                      <circle cx="60" cy="60" r="48" fill="none" stroke="#22C584" strokeWidth="10"
                        className="pd-donut-fill-anim"
                        strokeDasharray={GOONGHAP_CIRCUMFERENCE}
                        strokeDashoffset={goonghapDashOffset(match?.expectedSuccessRate)}
                        strokeLinecap="round" transform="rotate(-90 60 60)" />
                    </svg>
                    <div className="pd-goonghap-donut-center">
                      <div className="pd-goonghap-donut-label">예상 성사율</div>
                      <div className="pd-goonghap-donut-value">
                        {match?.expectedSuccessRate != null ? `${match.expectedSuccessRate}%` : '--%'}
                      </div>
                    </div>
                  </div>

                  <div className="pd-goonghap-info">
                    <div className="pd-goonghap-name-row">
                      <span className="pd-goonghap-name">
                        <strong>{match?.customerName ?? '-'}</strong> 님
                      </span>
                      <button
                        type="button"
                        className="pd-goonghap-change"
                        onClick={() => setMatchPickerOpen(true)}
                      >
                        변경
                      </button>
                    </div>
                    <div className="pd-goonghap-row">
                      <div className="pd-goonghap-row-label">고객 성향</div>
                      <div className="pd-goonghap-traits">
                        {(match?.traits ?? []).length > 0
                          ? match!.traits.map((t) => (
                              <span key={t} className="pd-goonghap-trait">#{t}</span>
                            ))
                          : <span className="pd-goonghap-trait pd-goonghap-trait--ghost">분석 중...</span>}
                      </div>
                    </div>
                    <div className="pd-goonghap-row">
                      <div className="pd-goonghap-row-label">추천 상품군</div>
                      <div className="pd-goonghap-row-value">{match?.productSuggestion ?? '분석 중...'}</div>
                    </div>
                  </div>

                  <div className="pd-goonghap-strategy">
                    <div className="pd-goonghap-headline">
                      {userName}님과 {match?.customerName ?? '-'}님과의 영업궁합 점수는{' '}
                      <strong>{match?.matchScore != null ? `${match.matchScore}점` : '--점'}</strong>입니다.
                    </div>
                    <div className="pd-goonghap-row">
                      <div className="pd-goonghap-row-label">추천 전략</div>
                      <div className="pd-goonghap-row-value">{match?.strategy ?? '분석 중...'}</div>
                    </div>
                    <div className="pd-goonghap-row">
                      <div className="pd-goonghap-row-label">주의 포인트</div>
                      <div className="pd-goonghap-row-value">{match?.caution ?? '분석 중...'}</div>
                    </div>
                    {match?.status === 'failed' && (
                      <div className="pd-goonghap-failed">
                        분석에 실패했어요.{' '}
                        <button type="button" className="pd-goonghap-retry" onClick={retryMatch}>다시 시도</button>
                      </div>
                    )}
                  </div>
                </div>

                <div className="pd-goonghap-meta">
                  <span className="pd-goonghap-meta-label">진행단계</span>
                  {match?.customerProgressStatus
                    ? (
                      <span className={`fcc-status-badge fcc-status-badge--${statusToBadgeKey(match.customerProgressStatus as PlannerCustomerProgressStatus)}`}>
                        {match.customerProgressStatus}
                      </span>
                    )
                    : <span className="fcc-status-badge">-</span>}
                  <span className="pd-goonghap-meta-divider" />
                  <span className="pd-goonghap-meta-label">최근 상담일</span>
                  <span className="pd-goonghap-meta-value">
                    {match?.customerLastContactedAt ? match.customerLastContactedAt.slice(0, 10).replaceAll('-', '.') : '-'}
                  </span>
                </div>
              </>
            )}
          </div>
        </section>

        {/* ── Row 3: 공지 + DB 사용 현황 + 추천 상품 ── */}
        <section className="pd-row pd-row--news">
          {/* 주요 소식 & 공지사항 — 왼쪽 featured = 뉴스 1건 / 오른쪽 list = 공지 4건 */}
          <div className="pd-card pd-card--news pd-card--clickable" onClick={() => navigate('/planner/notice')}>
            <div className="pd-card-h">
              <span>주요 소식 & 공지사항</span>
              <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
            </div>
            <div className="pd-news-grid">
              {/* Featured — 가장 최근 뉴스 1건 */}
              {featuredNews === undefined && (
                <div className="pd-news-featured">
                  <div className="pd-news-featured-thumb" aria-hidden="true" />
                  <div className="pd-news-featured-body">
                    <div className="pd-news-featured-desc">불러오는 중...</div>
                  </div>
                </div>
              )}
              {featuredNews === null && (
                <div className="pd-news-featured">
                  <div className="pd-news-featured-thumb" aria-hidden="true" />
                  <div className="pd-news-featured-body">
                    <div className="pd-news-featured-title">표시할 뉴스가 없습니다</div>
                  </div>
                </div>
              )}
              {featuredNews && (
                <div
                  className="pd-news-featured"
                  onClick={(e) => {
                    e.stopPropagation();
                    if (featuredNews.externalUrl) window.open(featuredNews.externalUrl, '_blank', 'noopener,noreferrer');
                  }}
                  style={{ cursor: featuredNews.externalUrl ? 'pointer' : 'default' }}
                >
                  <div
                    className="pd-news-featured-thumb"
                    aria-hidden="true"
                    style={featuredNews.thumbnailUrl
                      ? { background: `url('${featuredNews.thumbnailUrl}') center / cover no-repeat` }
                      : undefined}
                  >
                    <span className="pd-news-featured-badge">뉴스</span>
                  </div>
                  <div className="pd-news-featured-body">
                    <div className="pd-news-featured-title">{featuredNews.title}</div>
                    <div className="pd-news-featured-meta">
                      {featuredNews.source && (
                        <span className="pd-news-featured-source">{featuredNews.source}</span>
                      )}
                      {featuredNews.source && (featuredNews.publishedAt ?? featuredNews.registeredAt) && (
                        <span className="pd-news-featured-meta-dot" aria-hidden="true">·</span>
                      )}
                      {(featuredNews.publishedAt ?? featuredNews.registeredAt) && (
                        <span className="pd-news-featured-date">
                          {(featuredNews.publishedAt ?? featuredNews.registeredAt).slice(0, 10).replaceAll('-', '.')}
                        </span>
                      )}
                    </div>
                  </div>
                </div>
              )}

              {/* List — 최근 공지사항 4건 */}
              <ul className="pd-news-list">
                {recentNotices === null && (
                  <li className="pd-news-item-loading">불러오는 중...</li>
                )}
                {recentNotices !== null && recentNotices.length === 0 && (
                  <li className="pd-news-item-loading">표시할 공지가 없습니다.</li>
                )}
                {recentNotices?.map((n) => {
                  const tone = noticeCategoryToToneKey(n.category);
                  return (
                    <li
                      key={n.id}
                      className="pd-news-item"
                      onClick={(e) => { e.stopPropagation(); navigate(`/planner/notice/${n.id}`); }}
                      style={{ cursor: 'pointer' }}
                    >
                      <div className="pd-news-item-top">
                        <span className={`pd-news-tag pd-news-tag--${tone}`}>{n.category}</span>
                        <span className="pd-news-item-title">{n.title}</span>
                      </div>
                      <div className="pd-news-item-meta">
                        {n.author} • {n.date.replaceAll('-', '.')}
                      </div>
                    </li>
                  );
                })}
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
                  <circle cx="60" cy="60" r="48" fill="none" className="pd-db-donut-fill pd-donut-fill-anim" strokeWidth="10"
                    strokeDasharray={GOONGHAP_CIRCUMFERENCE}
                    strokeDashoffset={dbDonutOffset}
                    strokeLinecap="round" transform="rotate(-90 60 60)" />
                </svg>
                <div className="pd-db-donut-center">
                  <div className="pd-db-donut-label">상담률</div>
                  <div className="pd-db-donut-value">{dbConsultRate}%</div>
                </div>
              </div>
              <div className="pd-db-total">
                <span className="pd-db-total-label">총 할당 DB</span>
                <div className="pd-db-total-row">
                  <span className="pd-db-total-value">{dbTotal}</span>
                  <span className="pd-db-total-unit">건</span>
                </div>
              </div>
            </div>
            <div className="pd-db-foot">
              <div className="pd-db-foot-item">
                <span className="pd-db-foot-dot pd-db-foot-dot--orange" />
                <span className="pd-db-foot-label">상담완료</span>
                <span className="pd-db-foot-value">{dbCompleted}</span>
              </div>
              <div className="pd-db-foot-item">
                <span className="pd-db-foot-dot pd-db-foot-dot--gray" />
                <span className="pd-db-foot-label">대기</span>
                <span className="pd-db-foot-value">{dbWaiting}</span>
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
              {recommendedEdus === null && (
                <div className="pd-list-empty" style={{ gridColumn: '1 / -1' }}>불러오는 중...</div>
              )}
              {recommendedEdus !== null && recommendedEdus.length === 0 && (
                <div className="pd-list-empty" style={{ gridColumn: '1 / -1' }}>표시할 강의가 없습니다.</div>
              )}
              {recommendedEdus?.map((edu) => (
                <div
                  key={edu.id}
                  className="pd-video-card"
                  onClick={(e) => { e.stopPropagation(); navigate(`/planner/education/${edu.id}`); }}
                  style={{ cursor: 'pointer' }}
                >
                  <div
                    className="pd-video-thumb"
                    style={edu.thumbnailUrl
                      ? { backgroundImage: `url('${edu.thumbnailUrl}')`, backgroundSize: 'cover', backgroundPosition: 'center' }
                      : { background: 'linear-gradient(135deg, #FFE4D2 0%, #FFC597 100%)' }}
                  >
                    {edu.tags.length > 0 && (
                      <div className="pd-video-tags-overlay">
                        {edu.tags.slice(0, 2).map((raw) => {
                          const tag = mapEduTag(raw);
                          return (
                            <span key={raw} className={`fce-tag fce-tag--${tag.type}`}>
                              {(tag.type === 'best' || tag.type === 'live') && <span className="fce-tag-dot" />}
                              {tag.label}
                            </span>
                          );
                        })}
                      </div>
                    )}
                  </div>
                  <div className="pd-video-info">
                    <div className="pd-video-title">{edu.title}</div>
                    {edu.summary && (
                      <div className="pd-video-summary">{edu.summary}</div>
                    )}
                    {(edu.level || edu.typeCode) && (
                      <div className="pd-video-meta">
                        {edu.level && <span>{edu.level}</span>}
                        {edu.level && edu.typeCode && <span className="pd-video-meta-dot" aria-hidden="true">·</span>}
                        {edu.typeCode && <span>{eduTypeLabel(edu.typeCode)}</span>}
                      </div>
                    )}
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
                <span className="pd-dbs-point-value">
                  <strong>{pointBalance?.balance != null ? pointBalance.balance.toLocaleString() : '0'}</strong> P
                </span>
              </div>
              <button type="button" className="pd-dbs-point-charge" onClick={(e) => { e.stopPropagation(); navigate('/planner/point-charge'); }}>충전</button>
            </div>
            <ul className="pd-dbs-list">
              {dbPayments === null && (
                <li className="pd-dbs-item pd-dbs-item--empty">불러오는 중...</li>
              )}
              {dbPayments !== null && dbPayments.length === 0 && (
                <li className="pd-dbs-item pd-dbs-item--empty">최근 결제 내역이 없습니다.</li>
              )}
              {dbPayments?.map((p) => {
                const status = dbStoreStatusLabel(p.status);
                const amount = (p.approvedAmount ?? p.requestedAmount).toLocaleString();
                const dateStr = formatDbStoreMeta(p.approvedAt ?? p.requestedAt);
                return (
                  <li
                    key={p.id}
                    className="pd-dbs-item pd-dbs-item--clickable"
                    role="button"
                    tabIndex={0}
                    onClick={(e) => { e.stopPropagation(); setDbPaymentDetailOrderId(p.orderId); }}
                    onKeyDown={(e) => {
                      if (e.key === 'Enter' || e.key === ' ') {
                        e.preventDefault();
                        e.stopPropagation();
                        setDbPaymentDetailOrderId(p.orderId);
                      }
                    }}
                  >
                    <img className="pd-dbs-item-logo" src={dbStoreLogoFor(p.orderName)} alt={p.orderName} />
                    <div className="pd-dbs-item-body">
                      <div className="pd-dbs-item-row">
                        <div className="pd-dbs-item-title">
                          <span>{p.orderName}</span>
                        </div>
                        <span className="pd-dbs-item-meta">{dateStr}</span>
                      </div>
                      <div className="pd-dbs-item-desc">
                        <span className={`pd-dbs-item-status pd-dbs-item-status--${status.tone}`}>{status.label}</span>
                        <span className="pd-dbs-item-amount">{amount}원</span>
                      </div>
                    </div>
                  </li>
                );
              })}
            </ul>
          </div>
        </section>

        {/* Chatbot FAB */}
        <button className="pd-chatbot-fab" aria-label="챗봇 열기">
          <img src="/dashboard/chatbot.png" alt="" />
        </button>

        {/* 날씨 상세 모달 — 운세 모달과 동일한 컨테이너/헤더 클래스 재사용 */}
        {weatherOpen && weather && (
          <div className="pd-fortune-modal-overlay" onClick={() => setWeatherOpen(false)}>
            <div className="pd-fortune-modal" onClick={(e) => e.stopPropagation()}>
              <div className="pd-fortune-modal-header">
                <div>
                  <h3 className="pd-fortune-modal-title">{weather.location ?? '위치 정보 없음'}</h3>
                  <p className="pd-fortune-modal-date">{weather.observedAt} 기준</p>
                </div>
                <button
                  type="button"
                  className="pd-fortune-modal-close"
                  onClick={() => setWeatherOpen(false)}
                  aria-label="닫기"
                >
                  <span className="material-symbols-rounded">close</span>
                </button>
              </div>

              <div className="pd-fortune-modal-body">
              <div className="pd-weather-modal-hero">
                <span className="pd-weather-modal-icon" aria-hidden>{weatherIconToEmoji(weather.iconCode ?? null)}</span>
                <div className="pd-weather-modal-hero-temp">
                  <div className="pd-weather-modal-hero-now">
                    {weather.temperature != null ? `${Math.round(weather.temperature)}°` : '--°'}
                  </div>
                  <div className="pd-weather-modal-hero-cond">{weather.description ?? '-'}</div>
                  {weather.feelsLike != null && (
                    <div className="pd-weather-modal-hero-feels">
                      체감 {Math.round(weather.feelsLike)}°
                    </div>
                  )}
                </div>
                <div className="pd-weather-modal-hero-range">
                  <span className="pd-weather-modal-hero-low">최저 {weather.minTemp != null ? `${Math.round(weather.minTemp)}°` : '--°'}</span>
                  <span className="pd-weather-modal-hero-sep">·</span>
                  <span className="pd-weather-modal-hero-high">최고 {weather.maxTemp != null ? `${Math.round(weather.maxTemp)}°` : '--°'}</span>
                </div>
              </div>

              <div className="pd-weather-modal-grid">
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">미세먼지</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.pm10Grade ?? '-'}</strong>
                    {weather.pm10 != null && <span className="pd-weather-modal-cell-sub">{Math.round(weather.pm10)} ㎍/㎥</span>}
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">초미세먼지</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.pm25Grade ?? '-'}</strong>
                    {weather.pm25 != null && <span className="pd-weather-modal-cell-sub">{Math.round(weather.pm25)} ㎍/㎥</span>}
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">습도</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.humidity != null ? `${weather.humidity}%` : '-'}</strong>
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">바람</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.windDirection ?? '-'} {weather.windSpeed != null ? `${weather.windSpeed.toFixed(1)} m/s` : ''}</strong>
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">기압</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.pressure != null ? `${weather.pressure} hPa` : '-'}</strong>
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">구름</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.clouds != null ? `${weather.clouds}%` : '-'}</strong>
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">가시거리</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.visibilityKm != null ? `${weather.visibilityKm} km` : '-'}</strong>
                  </div>
                </div>
                <div className="pd-weather-modal-cell">
                  <div className="pd-weather-modal-cell-label">일출 / 일몰</div>
                  <div className="pd-weather-modal-cell-value">
                    <strong>{weather.sunriseAt ?? '-'} / {weather.sunsetAt ?? '-'}</strong>
                  </div>
                </div>
              </div>
              </div>
            </div>
          </div>
        )}

        {/* 오늘의 운세 상세 모달 */}
        {fortuneOpen && fortune?.status === 'ready' && (
          <div className="pd-fortune-modal-overlay" onClick={() => setFortuneOpen(false)}>
            <div className="pd-fortune-modal" onClick={(e) => e.stopPropagation()}>
              <div className="pd-fortune-modal-header">
                <div>
                  <h3 className="pd-fortune-modal-title">오늘의 운세 ✨</h3>
                  <p className="pd-fortune-modal-date">{fortune.fortuneDate}</p>
                </div>
                <button
                  type="button"
                  className="pd-fortune-modal-close"
                  onClick={() => setFortuneOpen(false)}
                  aria-label="닫기"
                >
                  <span className="material-symbols-rounded">close</span>
                </button>
              </div>
              <div className="pd-fortune-modal-body">
                {fortune.overallScore != null && (
                  <div className="pd-fortune-score">
                    <span className="pd-fortune-score-label">종합 점수</span>
                    <span className="pd-fortune-score-value">{fortune.overallScore}</span>
                    <span className="pd-fortune-score-unit">점</span>
                  </div>
                )}
                {fortune.advice && (
                  <div className="pd-fortune-advice">
                    <span className="pd-fortune-advice-quote">"</span>
                    {fortune.advice}
                  </div>
                )}
                <div className="pd-fortune-categories">
                  {fortune.overall && (
                    <div className="pd-fortune-cat"><h4>종합운</h4><p>{fortune.overall}</p></div>
                  )}
                  {fortune.sales && (
                    <div className="pd-fortune-cat"><h4>영업운</h4><p>{fortune.sales}</p></div>
                  )}
                  {fortune.relationship && (
                    <div className="pd-fortune-cat"><h4>인간관계운</h4><p>{fortune.relationship}</p></div>
                  )}
                  {fortune.wealth && (
                    <div className="pd-fortune-cat"><h4>재물운</h4><p>{fortune.wealth}</p></div>
                  )}
                  {fortune.health && (
                    <div className="pd-fortune-cat"><h4>건강운</h4><p>{fortune.health}</p></div>
                  )}
                </div>
                <div className="pd-fortune-lucky-grid">
                  {fortune.luckyColor && (
                    <div className="pd-fortune-lucky-cell">
                      <div className="pd-fortune-lucky-label">행운의 색</div>
                      <div className="pd-fortune-lucky-color">
                        <span
                          className="pd-fortune-lucky-swatch"
                          style={{ background: fortune.luckyColor.hex ?? '#1683FF' }}
                        />
                        <span>{fortune.luckyColor.name ?? '-'}</span>
                      </div>
                    </div>
                  )}
                  {fortune.luckyNumber != null && (
                    <div className="pd-fortune-lucky-cell">
                      <div className="pd-fortune-lucky-label">행운의 숫자</div>
                      <div className="pd-fortune-lucky-big">{fortune.luckyNumber}</div>
                    </div>
                  )}
                  {fortune.luckyDirection && (
                    <div className="pd-fortune-lucky-cell">
                      <div className="pd-fortune-lucky-label">행운의 방향</div>
                      <div className="pd-fortune-lucky-big">{fortune.luckyDirection}</div>
                    </div>
                  )}
                  {fortune.luckyTime && (
                    <div className="pd-fortune-lucky-cell">
                      <div className="pd-fortune-lucky-label">행운의 시간</div>
                      <div className="pd-fortune-lucky-big">{fortune.luckyTime}</div>
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* 영업궁합 변경 모달 */}
      <PlannerCustomerPickerModal
        open={matchPickerOpen}
        onClose={() => setMatchPickerOpen(false)}
        onPick={(customerId) => changeMatchCustomer(customerId)}
        description="영업궁합 분석을 받을 고객을 선택하세요."
      />

      {/* DB 스토어 결제 상세 모달 — 환경 설정의 결제 및 자산 관리에서 쓰는 것과 동일 */}
      <PaymentDetailModal
        orderId={dbPaymentDetailOrderId}
        open={dbPaymentDetailOrderId !== null}
        onClose={() => setDbPaymentDetailOrderId(null)}
        onAfterCancel={() => setDbPaymentsReloadTick((n) => n + 1)}
      />
    </div>
  );
}
