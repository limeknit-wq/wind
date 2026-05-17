import { useEffect, useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon } from '../../components/shared/icons';

interface Feature {
  icon: string;
  image?: string;
  title: string;
  desc: string;
  tone: 'blue' | 'amber' | 'green';
}

interface DataField {
  icon: string;
  image?: string;
  label: string;
}

interface AgeBucket {
  label: string;
  pct: number;
  active?: boolean;
}

export interface ProductDetailData {
  slug: string;
  title: string;
  breadcrumbName: string;
  tags: string[];
  description: string;
  heroImage?: string;
  price: number;
  features: Feature[];
  dataFields: DataField[];
  ageDistribution: AgeBucket[];
  genderRatio: { male: number; female: number };
  analysisSummary: string;
  cautions: string[];
  reviews?: Review[];
  reviewAverage?: number;
  reviewCount?: number;
}

interface Review {
  rating: number;
  date: string;
  author: string;
  content: string;
}

export const PRODUCT_DETAILS: Record<string, ProductDetailData> = {
  megacare: {
    slug: 'megacare',
    title: '메가케어 DB',
    breadcrumbName: '메가케어 DB',
    tags: ['인기 상품', '높은 전환율'],
    description:
      '종합 건강 관리 및 의료비 보장 니즈가 있는 고관여 고객 데이터입니다.\n유병자 및 시니어 케어에 최적화된 DB를 만나보세요.',
    price: 22000,
    features: [
      { icon: 'favorite', title: '건강 관심 고객', desc: '건강검진 이력 보유 고객\n집중 타겟팅', tone: 'blue' },
      { icon: 'elderly', title: '시니어 최적화', desc: '50대 이상 시니어 고객\n의료비 보장 니즈 높음', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'medical_services', label: '기존 보험' },
      { icon: 'event_available', label: '검진일' },
      { icon: 'business_center', label: '기존 보험사' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '40대', pct: 30 },
      { label: '50대', pct: 45, active: true },
      { label: '60대+', pct: 25 },
    ],
    genderRatio: { male: 45, female: 55 },
    analysisSummary: '50대 이상 여성 고객 비중이 높으며 건강 관리 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  daiku: {
    slug: 'daiku',
    title: '다큐상조 DB',
    breadcrumbName: '다큐상조 DB',
    tags: ['신규 입고', '프리미엄'],
    description:
      '고품격 상조 서비스 및 장례 준비에 관심 있는 고객 데이터입니다.\n40대 이상 가망 고객 확보에 최적화되어 있습니다.',
    price: 18500,
    features: [
      { icon: 'groups', title: '상조 서비스 특화', desc: '상조 상품에 관심 있는\n고객 집중 타겟팅', tone: 'blue' },
      { icon: 'family_restroom', title: '가족 관심군', desc: '가족 단위 상담이 가능한\n고객 데이터 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'family_restroom', label: '가족 구성원' },
      { icon: 'event_available', label: '문의 일자' },
      { icon: 'business_center', label: '관심 상품' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '40대', pct: 40, active: true },
      { label: '50대', pct: 35 },
      { label: '60대+', pct: 25 },
    ],
    genderRatio: { male: 55, female: 45 },
    analysisSummary: '40대 이상 남성 고객 비중이 높으며 가족 관련 상담 니즈가 강합니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  refund: {
    slug: 'refund',
    title: '환급금 DB',
    breadcrumbName: '환급금 DB',
    tags: ['검증된 데이터', '높은 전환율'],
    description:
      '미수령 환급금 조회 및 신청 이력을 보유한 고객 데이터입니다.\n자산 관리에 높은 관심을 가진 고객을 만나보세요.',
    price: 11000,
    features: [
      { icon: 'payments', title: '환급금 관심 고객', desc: '미수령 보험금 조회 이력\n보유 고객 타겟팅', tone: 'blue' },
      { icon: 'account_balance', title: '자산 관심군', desc: '자산 관리 및 금융 상품에\n높은 관심도 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'payments', label: '조회 금액' },
      { icon: 'event_available', label: '조회 일자' },
      { icon: 'business_center', label: '기존 보험사' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 25 },
      { label: '40대', pct: 40, active: true },
      { label: '50대+', pct: 35 },
    ],
    genderRatio: { male: 60, female: 40 },
    analysisSummary: '40대 남성 고객 비중이 높으며 금융 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  fingerprint: {
    slug: 'fingerprint',
    title: '지문적성 DB',
    breadcrumbName: '지문적성 DB',
    tags: ['교육 특화', '학부모 타겟'],
    description:
      '자녀 적성 검사 및 진로 상담 니즈가 있는 학부모 고객 데이터입니다.\n3040 학부모를 집중 타겟팅합니다.',
    price: 13000,
    features: [
      { icon: 'fingerprint', title: '적성 검사 특화', desc: '자녀 적성 검사에 관심 있는\n학부모 고객 타겟팅', tone: 'blue' },
      { icon: 'school', title: '교육 관심군', desc: '자녀 교육 및 진로 상담에\n높은 관심도 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'child_care', label: '자녀 연령' },
      { icon: 'event_available', label: '검사 희망일' },
      { icon: 'school', label: '관심 분야' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 45, active: true },
      { label: '40대', pct: 40 },
      { label: '50대+', pct: 15 },
    ],
    genderRatio: { male: 30, female: 70 },
    analysisSummary: '30대 여성 고객 비중이 압도적으로 높으며 자녀 교육 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  charge: {
    slug: 'charge',
    title: '차금차금 DB',
    breadcrumbName: '차금차금 DB',
    tags: ['검증된 데이터', '높은 전환율'],
    description:
      '자동차 보험 만기 및 미지급 환급금 상담을 직접 요청한 고관여 고객 데이터입니다.\n단순 조회가 아닌 실제 상담 니즈가 있는 3040 오너 드라이버를 만나보세요.',
    heroImage: '/dbstore/charge_hero.png',
    price: 15000,
    features: [
      {
        icon: 'directions_car',
        image: '/dbstore/chr_car.png',
        title: '자동차 보험 특화',
        desc: '만기 1~2개월 전 갱신 시점이\n임박한 고객 집중 타겟팅',
        tone: 'blue',
      },
      {
        icon: 'account_balance',
        image: '/dbstore/chr_needs.png',
        title: '금융 니즈 보유',
        desc: '미지급금 및 숨은 보험금 조회\n이력이 있는 자산 관심군',
        tone: 'amber',
      },
      {
        icon: 'autorenew',
        image: '/dbstore/chr_real.png',
        title: '실시간 업데이트',
        desc: '최근 24시간 이내 유입된 최신\nDB만 선별하여 제공',
        tone: 'green',
      },
    ],
    dataFields: [
      { icon: 'person', image: '/dbstore/df_user.svg', label: '고객명' },
      { icon: 'phone_iphone', image: '/dbstore/df_phone.svg', label: '휴대전화' },
      { icon: 'cake', image: '/dbstore/df_cake.svg', label: '생년월일' },
      { icon: 'location_on', image: '/dbstore/df_pin.svg', label: '거주 지역' },
      { icon: 'directions_car', image: '/dbstore/df_car.svg', label: '소유 차종' },
      { icon: 'event_available', image: '/dbstore/df_expiry.svg', label: '보험 만기일' },
      { icon: 'business_center', image: '/dbstore/df_original.svg', label: '기존 보험사' },
      { icon: 'schedule', image: '/dbstore/df_clock.svg', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 35 },
      { label: '40대', pct: 45, active: true },
      { label: '50대+', pct: 20 },
    ],
    genderRatio: { male: 75, female: 25 },
    analysisSummary: '차량 소유 비율이 높은 3040 남성 고객 비중이 압도적으로 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
    reviewAverage: 4.5,
    reviewCount: 128,
    reviews: [
      { rating: 5, date: '2025.12.24', author: '박○○', content: '막연하게 "써니계"라고만 해왔는데, 이번 강의를 통해 비교어 자동차 구조와 그게 유리한 지점을 수치로 설명할 수 있게 되었습니다. 교육 ...' },
      { rating: 4, date: '2025.07.13', author: '이○○', content: '활용된다는 말에 거부감을 느끼는 고객분들에게 어떻게 접근해야 할지 막막했는데, 강사님이 알려주신 "보험료 자족형 화법"이 신의 한 수였습니다. 자신감이 생겼어요.' },
      { rating: 5, date: '2025.04.07', author: '김○○', content: '팀원분 교육 자료 점말랑가 막막했는데, 강의에서 제공된 비교 표와 시나리오 덕분에 지점 조회 시간이 형성하됐습니다. 실무자라면 꼭꼭 강의입니다.' },
      { rating: 5, date: '2025.02.12', author: '이○○', content: '최근 도수치료시 비급여 항목 때문에 보상 분쟁이 많아 고민이었는데, 개정 약관의 정확한 가이드라인을 배우고 나니 고객에게 확실한 기준을 안내할 수 있게 되었습니다. 단순히 상품을 파는 사람이 아니라 "전문가라는 인상을 심어주기에 충분한 강의였습니다.' },
      { rating: 3, date: '2024.12.05', author: '정○○', content: '기존 1, 2세대 유지가 무조건 답이라고 생각하던 고정관념이 깨졌어요. 연한대형 보험료 시뮬레이션은 정말 새로워했지만, 파트별 효율, 강의에서 다소 한정한 적기적인 논리력으로 설득하는 법을 배웠습니다.' },
      { rating: 5, date: '2024.08.01', author: '신○○', content: '개정 소식을 듣을 때마다 약관이 어려워서 회피하곤 했는데, 3D 구조도와 비교 표로 설명해주셔서 어떻게에 쏙쏙 들어왔습니다.' },
    ],
  },
};

const REGION_OPTIONS = [
  '지역 무관 (전국)',
  '수도권 (서울·경기·인천)',
  '충청권',
  '영남권',
  '호남권',
  '강원/제주',
];

const TABS = ['상품 상세', '데이터 구성', '타겟 분석', '이용 후기', '취소 · 환불 정책'] as const;
type TabName = (typeof TABS)[number];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

export default function PlannerDbProductDetail({ data }: { data: ProductDetailData }) {
  const navigate = useNavigate();
  const [quantity, setQuantity] = useState(10);
  const [region, setRegion] = useState(REGION_OPTIONS[0]);
  const [activeTab, setActiveTab] = useState<TabName>('상품 상세');
  const scrollRef = useRef<HTMLDivElement | null>(null);
  const tabsRef = useRef<HTMLDivElement | null>(null);
  const sectionRefs = useRef<Record<TabName, HTMLElement | null>>({
    '상품 상세': null,
    '데이터 구성': null,
    '타겟 분석': null,
    '이용 후기': null,
    '취소 · 환불 정책': null,
  });

  const isScrollingByClickRef = useRef(false);

  const scrollToTab = (t: TabName) => {
    const target = sectionRefs.current[t];
    const wrap = scrollRef.current;
    if (!target || !wrap) return;
    const tabsHeight = tabsRef.current?.offsetHeight ?? 0;
    const targetTop = target.offsetTop - tabsHeight - 24;
    isScrollingByClickRef.current = true;
    setActiveTab(t);
    wrap.scrollTo({ top: targetTop, behavior: 'smooth' });
    window.setTimeout(() => { isScrollingByClickRef.current = false; }, 600);
  };

  useEffect(() => {
    const wrap = scrollRef.current;
    if (!wrap) return;
    const onScroll = () => {
      if (isScrollingByClickRef.current) return;
      const tabsHeight = tabsRef.current?.offsetHeight ?? 0;
      const triggerLine = wrap.scrollTop + tabsHeight + 40;
      const order: TabName[] = ['상품 상세', '데이터 구성', '타겟 분석', '이용 후기', '취소 · 환불 정책'];
      let current: TabName = order[0];
      for (const name of order) {
        const el = sectionRefs.current[name];
        if (!el) continue;
        if (el.offsetTop <= triggerLine) current = name;
      }
      setActiveTab((prev) => (prev === current ? prev : current));
    };
    wrap.addEventListener('scroll', onScroll, { passive: true });
    return () => wrap.removeEventListener('scroll', onScroll);
  }, []);
  const [regionOpen, setRegionOpen] = useState(false);
  const [reviewPage, setReviewPage] = useState(1);

  const REVIEW_PAGE_SIZE = 6;
  const reviewTotalPages = useMemo(() => {
    return Math.max(1, Math.ceil((data?.reviewCount ?? 0) / REVIEW_PAGE_SIZE));
  }, [data?.reviewCount]);
  const reviewPaginationPages = useMemo((): (number | '...')[] => {
    const total = reviewTotalPages;
    const current = reviewPage;
    if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
    const pages: (number | '...')[] = [];
    if (current <= 3) pages.push(1, 2, 3, '...', total);
    else if (current >= total - 2) pages.push(1, '...', total - 2, total - 1, total);
    else pages.push(1, '...', current, '...', total);
    return pages;
  }, [reviewPage, reviewTotalPages]);

  const total = useMemo(() => data.price * quantity, [data.price, quantity]);

  const donut = useMemo(() => {
    const { male, female } = data.genderRatio;
    const malePct = male / (male + female);
    const maleDeg = malePct * 360;
    return `conic-gradient(#3B82F6 0 ${maleDeg}deg, #EC4899 ${maleDeg}deg 360deg)`;
  }, [data.genderRatio]);

  return (
    <div className="fcd">
      <PlannerTopBar
        breadcrumb={[
          { label: 'DB 스토어', onClick: () => navigate('/planner/db-store') },
          { label: '프리미엄 마켓 플레이스', onClick: () => navigate('/planner/db-store') },
          { label: data.breadcrumbName },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcdd-wrap" ref={scrollRef}>
        <div className="fcdd-main">
          <section
            className={`fcdd-hero fcdd-hero--${data.slug}`}
            style={
              data.heroImage && data.slug !== 'charge'
                ? { backgroundImage: `url(${data.heroImage})` }
                : undefined
            }
          >
            <div className="fcdd-hero-overlay" />
            <div className="fcdd-hero-inner">
              <div className="fcdd-hero-tags">
                {data.tags.map((t) => (
                  <span key={t} className="fcdd-hero-tag">
                    {t}
                  </span>
                ))}
              </div>
              <h1 className="fcdd-hero-title">{data.title}</h1>
              <p className="fcdd-hero-desc">{data.description}</p>
            </div>
            {data.slug === 'charge' && (
              <img className="fcdd-hero-logo" src="/dbstore/logo_cha.png" alt="" />
            )}
          </section>

          <div className="fcdd-tabs" ref={tabsRef}>
            {TABS.map((t) => (
              <button
                key={t}
                className={`fcdd-tab${activeTab === t ? ' active' : ''}`}
                onClick={() => scrollToTab(t)}
              >
                {t}
                {t === '이용 후기' && <span className="fcdd-tab-badge">128</span>}
              </button>
            ))}
          </div>

          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['상품 상세'] = el; }}
          >
            <h2 className="fcdd-section-title">주요 특징</h2>
            <div className="fcdd-features">
              {data.features.map((f) => (
                <div key={f.title} className="fcdd-feature">
                  {f.image ? (
                    <img className="fcdd-feature-img" src={f.image} alt="" />
                  ) : (
                    <div className={`fcdd-feature-icon fcdd-feature-icon--${f.tone}`}>
                      <span className="material-symbols-rounded">{f.icon}</span>
                    </div>
                  )}
                  <div className="fcdd-feature-title">{f.title}</div>
                  <div className="fcdd-feature-desc">{f.desc}</div>
                </div>
              ))}
            </div>
          </section>

          <hr className="fcdd-section-divider" />

          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['데이터 구성'] = el; }}
          >
            <h2 className="fcdd-section-title">제공 데이터 항목</h2>
            <p className="fcdd-section-sub">
              구매 시 엑셀 파일 형태로 다운로드 가능하며, CRM에 자동 연동됩니다.
            </p>
            <div className="fcdd-datagrid">
              {data.dataFields.map((f) => (
                <div key={f.label} className="fcdd-datafield">
                  {f.image ? (
                    <img className="fcdd-datafield-icon" src={f.image} alt="" />
                  ) : (
                    <span className="material-symbols-rounded">{f.icon}</span>
                  )}
                  <span className="fcdd-datafield-label">{f.label}</span>
                </div>
              ))}
            </div>
          </section>

          <hr className="fcdd-section-divider" />

          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['타겟 분석'] = el; }}
          >
            <h2 className="fcdd-section-title">타겟 고객 분석</h2>
            <div className="fcdd-charts">
              <div className="fcdd-chart-card">
                <div className="fcdd-chart-title">연령별 분포</div>
                <div className="fcdd-bars">
                  {data.ageDistribution.map((b) => (
                    <div key={b.label} className="fcdd-bar-row">
                      <span className="fcdd-bar-label">{b.label}</span>
                      <div className="fcdd-bar-track">
                        <div
                          className={`fcdd-bar-fill${b.active ? ' fcdd-bar-fill--active' : ''}`}
                          style={{ width: `${b.pct}%` }}
                        />
                      </div>
                      <span
                        className={`fcdd-bar-pct${b.active ? ' fcdd-bar-pct--active' : ''}`}
                      >
                        {b.pct}%
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              <div className="fcdd-chart-card">
                <div className="fcdd-chart-title">성별 분포</div>
                <div className="fcdd-donut-row">
                  <div className="fcdd-donut" style={{ background: donut }}>
                    <div className="fcdd-donut-hole" />
                  </div>
                  <div className="fcdd-donut-legend">
                    <div className="fcdd-legend-item">
                      <span className="fcdd-legend-dot fcdd-legend-dot--male" />
                      남성 <strong>{data.genderRatio.male}%</strong>
                    </div>
                    <div className="fcdd-legend-item">
                      <span className="fcdd-legend-dot fcdd-legend-dot--female" />
                      여성 <strong>{data.genderRatio.female}%</strong>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="fcdd-summary">
              {data.analysisSummary.split(' ').map((w, i, arr) =>
                /\d/.test(w) || w.includes('남성') ? (
                  <strong key={i}>{w}{i < arr.length - 1 ? ' ' : ''}</strong>
                ) : (
                  <span key={i}>{w}{i < arr.length - 1 ? ' ' : ''}</span>
                )
              )}
            </div>
          </section>

          {data.reviews && data.reviews.length > 0 && (
            <>
            <hr className="fcdd-section-divider fcdd-section-divider--reviews" />
            <section
              className="fcdd-section"
              ref={(el) => { sectionRefs.current['이용 후기'] = el; }}
            >
              <h2 className="fcdd-section-title">이용자 후기</h2>
              <div className="fcdd-reviews-header">
                <div className="fcdd-reviews-rating">
                  <img className="fcdd-reviews-star" src="/dbstore/star_ac.svg" alt="" />
                  <span className="fcdd-reviews-avg">{data.reviewAverage?.toFixed(1)}</span>
                  <span className="fcdd-reviews-sep" aria-hidden="true" />
                  <span className="fcdd-reviews-total">전체 {data.reviewCount}개</span>
                </div>
                <button type="button" className="fcdd-reviews-sort">
                  추천순
                  <span className="material-symbols-rounded">expand_more</span>
                </button>
              </div>
              <div className="fcdd-reviews-grid">
                {/* prettier-ignore */}
                {data.reviews.map((r, idx) => (
                  <div key={idx} className="fcdd-review-card">
                    <div className="fcdd-review-head">
                      <span className="fcdd-review-stars" aria-hidden="true">
                        {Array.from({ length: 5 }).map((_, i) => (
                          <img
                            key={i}
                            className="fcdd-review-star"
                            src={i < r.rating ? '/dbstore/star_ac.svg' : '/dbstore/star_un.svg'}
                            alt=""
                          />
                        ))}
                      </span>
                      <span className="fcdd-review-rating-num">{r.rating}</span>
                    </div>
                    <div className="fcdd-review-meta">
                      <span className="fcdd-review-author">{r.author}</span>
                      <span className="fcdd-review-date">{r.date}</span>
                    </div>
                    <p className="fcdd-review-content">{r.content}</p>
                    <button type="button" className="fcdd-review-more">더보기</button>
                  </div>
                ))}
              </div>

              {reviewTotalPages > 1 && (
                <div className="fcn-pagination fcdd-reviews-pagination">
                  <button
                    className="fcn-page-btn fcn-page-btn--nav"
                    onClick={() => setReviewPage((p) => Math.max(1, p - 1))}
                    disabled={reviewPage === 1}
                  >
                    <ChevronLeftIcon />
                  </button>
                  {reviewPaginationPages.map((page, idx) =>
                    page === '...' ? (
                      <span key={`dots-${idx}`} className="fcn-page-btn fcn-page-dots">...</span>
                    ) : (
                      <button
                        key={page}
                        className={`fcn-page-btn${reviewPage === page ? ' fcn-page-btn--active' : ''}`}
                        onClick={() => setReviewPage(page)}
                      >
                        {page}
                      </button>
                    )
                  )}
                  <button
                    className="fcn-page-btn fcn-page-btn--nav"
                    onClick={() => setReviewPage((p) => Math.min(reviewTotalPages, p + 1))}
                    disabled={reviewPage === reviewTotalPages}
                  >
                    <ChevronRightIcon />
                  </button>
                </div>
              )}
            </section>
            </>
          )}

          <hr className="fcdd-section-divider" />

          <h2
            className="fcdd-section-title"
            ref={(el) => { sectionRefs.current['취소 · 환불 정책'] = el; }}
          >취소 · 환불 정책</h2>

          <section className="fcdd-warning">
            <div className="fcdd-warning-header">
              구매 시 유의사항
            </div>
            <ul className="fcdd-warning-list">
              {data.cautions.map((c, i) => (
                <li key={i}>{c}</li>
              ))}
            </ul>
          </section>
        </div>

        <aside className="fcdd-side">
          <div className="fcdd-purchase">
            <div className="fcdd-purchase-top">
              <div>
                <div className="fcdd-purchase-label">건당 가격</div>
                <div className="fcdd-purchase-price">
                  {formatPrice(data.price)} <span>원</span>
                </div>
              </div>
              <button className="fcdd-purchase-fav" aria-label="찜">
                <span className="material-symbols-rounded">favorite_border</span>
              </button>
            </div>

            <hr className="fcdd-purchase-divider" />

            <div className="fcdd-field">
              <label className="fcdd-field-label">선호 지역 선택 (옵션)</label>
              <button
                type="button"
                className={`fcdd-select${regionOpen ? ' open' : ''}`}
                onClick={() => setRegionOpen((v) => !v)}
              >
                <span>{region}</span>
                <span className="material-symbols-rounded">expand_more</span>
              </button>
              {regionOpen && (
                <div className="fcdd-select-menu">
                  {REGION_OPTIONS.map((opt) => (
                    <button
                      key={opt}
                      className={`fcdd-select-opt${region === opt ? ' active' : ''}`}
                      onClick={() => {
                        setRegion(opt);
                        setRegionOpen(false);
                      }}
                    >
                      {opt}
                    </button>
                  ))}
                </div>
              )}
            </div>

            <div className="fcdd-field">
              <label className="fcdd-field-label">구매 수량</label>
              <div className="fcdd-stepper">
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(10, q - 1))}
                  aria-label="수량 감소"
                  disabled={quantity <= 10}
                >
                  <span className="material-symbols-rounded">remove</span>
                </button>
                <input
                  type="text"
                  inputMode="numeric"
                  className="fcdd-stepper-val"
                  value={quantity}
                  onChange={(e) => {
                    const v = e.target.value.replace(/[^0-9]/g, '');
                    setQuantity(v === '' ? 0 : parseInt(v, 10));
                  }}
                  onBlur={() => { if (quantity < 10) setQuantity(10); }}
                  aria-label="수량 입력"
                />
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(10, q) + 1)}
                  aria-label="수량 증가"
                >
                  <span className="material-symbols-rounded">add</span>
                </button>
              </div>
              <div className="fcdd-min-note">* 최소 10건부터 구매 가능</div>
            </div>

            <hr className="fcdd-purchase-divider" />

            <div className="fcdd-total-row">
              <span className="fcdd-total-label">총 결제 금액</span>
              <span className="fcdd-total-val">{formatPrice(total)} 원</span>
            </div>
            <div className="fcdd-member-note">멤버십 5% 추가 적립 예정</div>

            <button className="fcdd-buy-btn" onClick={() => navigate('/planner/point-charge')}>
              바로 결제하기
            </button>
            <button className="fcdd-cart-btn" onClick={() => { alert('장바구니에 담았습니다.'); navigate('/planner/cart'); }}>
              장바구니 담기
            </button>
          </div>

          <div className="fcdd-bulk">
            <div className="fcdd-bulk-icon">
              <img src="/dbstore/cs.svg" alt="" />
            </div>
            <div className="fcdd-bulk-body">
              <div className="fcdd-bulk-title">대량 구매 문의</div>
              <div className="fcdd-bulk-desc">
                500건 이상 구매 시 기업 할인율이 적용됩니다.
              </div>
              <button className="fcdd-bulk-link" onClick={() => navigate('/planner/inquiry')}>
                영업팀 상담하기 →
              </button>
            </div>
          </div>
        </aside>
      </div>

      <button className="fcd-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>
    </div>
  );
}
