import { useMemo, useState } from 'react';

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
        desc: '만기 1~2개월 전 관심 시점이 완벽한 고객 집중 타겟팅',
        tone: 'blue',
      },
      {
        icon: 'account_balance',
        title: '금융 니즈 보유',
        desc: '미지급금 및 낮은 보험료 조회 이력이 있는 자산 관심군',
        tone: 'amber',
      },
      {
        icon: 'autorenew',
        title: '실시간 업데이트',
        desc: '최근 24시간 이내 유입된 최신 DB만 선별하여 제공',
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
      '재구매한 DB는 구매일로부터 7일간 열람 및 다운로드 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의서 기반으로 수집된 데이터만 제공됩니다.',
      '쿠폰이나 할인 DB의 경우 3일 이내 미사용 시 100% 포인트로 환급됩니다.',
      '구매한 데이터의 저작권 양도 및 재판매는 관련법에 의해 금지되어 있습니다.',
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

const TABS = ['상품 상세', '데이터 구성', '타겟 분석', '이용 후기'] as const;
type TabName = (typeof TABS)[number];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

export default function PlannerDbProductDetail({ data }: { data: ProductDetailData }) {
  const [quantity, setQuantity] = useState(10);
  const [region, setRegion] = useState(REGION_OPTIONS[0]);
  const [activeTab, setActiveTab] = useState<TabName>('상품 상세');
  const [regionOpen, setRegionOpen] = useState(false);

  const total = useMemo(() => data.price * quantity, [data.price, quantity]);

  const donut = useMemo(() => {
    const { male, female } = data.genderRatio;
    const malePct = male / (male + female);
    const maleDeg = malePct * 360;
    return `conic-gradient(#6260f6 0 ${maleDeg}deg, #ec4899 ${maleDeg}deg 360deg)`;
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
            <span className="material-symbols-rounded">search</span>
            <input type="text" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcd-icon-btn" title="알림">
            <span className="material-symbols-rounded">notifications_none</span>
          </button>
          <button className="fcd-icon-btn" title="다크모드">
            <span className="material-symbols-rounded">dark_mode</span>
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
              구매 시 엑셀 파일 형태로 다운로드 가능하며, CRM에 자동 등록됩니다.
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
              <span className="material-symbols-rounded">error</span>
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
              <label className="fcdd-field-label">선호 지역 (선택)</label>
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
            <div className="fcdd-member-note">멤버십 5% 추가 할인 적용</div>

            <button className="fcdd-buy-btn">
              바로 구매하기
              <span className="material-symbols-rounded">arrow_forward</span>
            </button>
            <button className="fcdd-cart-btn">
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
                500건 이상 구매 시 가격 할인 혜택이 적용됩니다.
              </div>
              <button className="fcdd-bulk-link">
                영업팀 상담하기
                <span className="material-symbols-rounded">arrow_forward</span>
              </button>
            </div>
          </div>
        </aside>
      </div>

      <div className="fcd-chatbot">
        <img
          src="/dbstore/robot_1_96_1733.png"
          alt="chatbot robot"
          className="fcd-chatbot-img"
        />
      </div>
    </div>
  );
}
