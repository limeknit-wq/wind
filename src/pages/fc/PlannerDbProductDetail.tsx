import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';

interface Feature {
  icon: string;
  title: string;
  desc: string;
  tone: 'blue' | 'amber' | 'green';
}

interface DataField {
  icon: string;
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
        title: '자동차 보험 특화',
        desc: '만기 1~2개월 전 갱신 시점이\n임박한 고객 집중 타겟팅',
        tone: 'blue',
      },
      {
        icon: 'account_balance',
        title: '금융 니즈 보유',
        desc: '미지급금 및 숨은 보험금 조회\n이력이 있는 자산 관심군',
        tone: 'amber',
      },
      {
        icon: 'autorenew',
        title: '실시간 업데이트',
        desc: '최근 24시간 이내 유입된 최신\nDB만 선별하여 제공',
        tone: 'green',
      },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'directions_car', label: '소유 차종' },
      { icon: 'event_available', label: '보험 만기일' },
      { icon: 'business_center', label: '기존 보험사' },
      { icon: 'schedule', label: '상담 신청일' },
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
  const [regionOpen, setRegionOpen] = useState(false);

  const total = useMemo(() => data.price * quantity, [data.price, quantity]);

  const donut = useMemo(() => {
    const { male, female } = data.genderRatio;
    const malePct = male / (male + female);
    const maleDeg = malePct * 360;
    return `conic-gradient(var(--product-edu) 0 ${maleDeg}deg, #ec4899 ${maleDeg}deg 360deg)`;
  }, [data.genderRatio]);

  return (
    <div className="fcd">
      <div className="fcd-topbar">
        <div className="fcd-breadcrumb">
          홈 / <span>DB 스토어</span> <span className="fcdd-breadcrumb-sep">/</span>{' '}
          <span className="fcdd-breadcrumb-current">{data.breadcrumbName}</span>
        </div>
        <div className="fcd-topbar-right">
          <div className="fcd-search">
            <input type="text" placeholder="통합 검색 (공지, 상품, 고객)..." />
            <span className="material-symbols-rounded">search</span>
          </div>
          <button className="fcd-icon-btn fcd-icon-btn--badge" title="장바구니" onClick={() => navigate('/planner/cart')}>
            <span className="material-symbols-rounded">shopping_cart</span>
            <span className="fcd-badge">2</span>
          </button>
          <button className="fcd-icon-btn" title="알림" onClick={() => navigate('/planner/notice')}>
            <span className="material-symbols-rounded">notifications_none</span>
          </button>
        </div>
      </div>

      <div className="fcdd-wrap">
        <div className="fcdd-main">
          <section
            className="fcdd-hero"
            style={
              data.heroImage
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
          </section>

          <div className="fcdd-tabs">
            {TABS.map((t) => (
              <button
                key={t}
                className={`fcdd-tab${activeTab === t ? ' active' : ''}`}
                onClick={() => setActiveTab(t)}
              >
                {t}
                {t === '이용 후기' && <span className="fcdd-tab-badge">128</span>}
              </button>
            ))}
          </div>

          <section className="fcdd-section">
            <h2 className="fcdd-section-title">주요 특징</h2>
            <div className="fcdd-features">
              {data.features.map((f) => (
                <div key={f.title} className="fcdd-feature">
                  <div className={`fcdd-feature-icon fcdd-feature-icon--${f.tone}`}>
                    <span className="material-symbols-rounded">{f.icon}</span>
                  </div>
                  <div className="fcdd-feature-title">{f.title}</div>
                  <div className="fcdd-feature-desc">{f.desc}</div>
                </div>
              ))}
            </div>
          </section>

          <section className="fcdd-section">
            <h2 className="fcdd-section-title">제공 데이터 항목</h2>
            <p className="fcdd-section-sub">
              구매 시 엑셀 파일 형태로 다운로드 가능하며, CRM에 자동 연동됩니다.
            </p>
            <div className="fcdd-datagrid">
              {data.dataFields.map((f) => (
                <div key={f.label} className="fcdd-datafield">
                  <span className="material-symbols-rounded">{f.icon}</span>
                  <span>{f.label}</span>
                </div>
              ))}
            </div>
          </section>

          <section className="fcdd-section">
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

          <section className="fcdd-warning">
            <div className="fcdd-warning-header">
              <span className="material-symbols-rounded">warning</span>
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
                >
                  <span className="material-symbols-rounded">remove</span>
                </button>
                <span className="fcdd-stepper-val">{quantity}</span>
                <button
                  type="button"
                  onClick={() => setQuantity((q) => q + 1)}
                  aria-label="수량 증가"
                >
                  <span className="material-symbols-rounded">add</span>
                </button>
              </div>
              <div className="fcdd-min-note">* 최소 10건부터 구매 가능</div>
            </div>

            <div className="fcdd-total-row">
              <span className="fcdd-total-label">총 결제 금액</span>
              <span className="fcdd-total-val">{formatPrice(total)} 원</span>
            </div>
            <div className="fcdd-member-note">멤버십 5% 추가 적립 예정</div>

            <button className="fcdd-buy-btn" onClick={() => navigate('/planner/point-charge')}>
              바로 결제하기
              <span className="material-symbols-rounded">arrow_forward</span>
            </button>
            <button className="fcdd-cart-btn" onClick={() => { alert('장바구니에 담았습니다.'); navigate('/planner/cart'); }}>
              <span className="material-symbols-rounded">shopping_cart</span>
              장바구니 담기
            </button>
          </div>

          <div className="fcdd-bulk">
            <div className="fcdd-bulk-icon">
              <span className="material-symbols-rounded">support_agent</span>
            </div>
            <div className="fcdd-bulk-body">
              <div className="fcdd-bulk-title">대량 구매 문의</div>
              <div className="fcdd-bulk-desc">
                500건 이상 구매 시 기업 할인율이 적용됩니다.
              </div>
              <button className="fcdd-bulk-link" onClick={() => navigate('/planner/inquiry')}>
                영업팀 상담하기
                <span className="material-symbols-rounded">arrow_forward</span>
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
