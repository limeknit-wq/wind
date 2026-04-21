import { useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import PlannerDbProductDetail, { PRODUCT_DETAILS } from './PlannerDbProductDetail';

interface Product {
  id: number;
  name: string;
  timeAgo: string;
  desc: string;
  region: string;
  source: string;
  price: number;
  iconBg: string;
  icon: string;
}

interface FeaturedProduct {
  id: number;
  name: string;
  desc: string;
  price: number;
  tags: { label: string; variant: 'verified' | 'category' }[];
  tone: 'auto' | 'care' | 'family';
}

const CATEGORIES = [
  { label: '전체 상품', count: 124 },
  { label: '건강 & 생명', count: 45 },
  { label: '자동차 보험', count: 32 },
  { label: '연금 & 저축', count: 18 },
];

const FEATURED: FeaturedProduct[] = [
  {
    id: 1,
    name: '차금차금',
    desc: '자동차 금융 및 보험 갱신 타겟.\n3040 남성 오너 드라이버 집중 패키지.',
    price: 15000,
    tags: [
      { label: '검증됨', variant: 'verified' },
      { label: '자동차', variant: 'category' },
      { label: '금융', variant: 'category' },
    ],
    tone: 'auto',
  },
  {
    id: 2,
    name: '메가케어',
    desc: '종합 건강 관리 및 의료비 보장 니즈.\n유병자 및 시니어 케어 최적화 DB.',
    price: 22000,
    tags: [
      { label: '인기 상품', variant: 'verified' },
    ],
    tone: 'care',
  },
  {
    id: 3,
    name: '다큐상조 DB',
    desc: '고품격 상조 서비스 및 장례 준비.\n40대 이상 가망 고객 확보에 최적.',
    price: 18500,
    tags: [
      { label: '신규 입고', variant: 'verified' },
    ],
    tone: 'family',
  },
];

const PRODUCTS: Product[] = [
  { id: 1, name: '메가케어', timeAgo: '5분 전',
    desc: '종합 건강 관리 및 의료비 보장. 유병자 및\n시니어 케어 최적화.',
    region: '전국', source: '제휴 병원', price: 22000,
    iconBg: '#064e3b', icon: 'favorite' },
  { id: 2, name: '차금차금', timeAgo: '12분 전',
    desc: '자동차 금융 및 보험 갱신 타겟. 3040 남성\n오너 드라이버 집중.',
    region: '수도권', source: '금융 플랫폼', price: 15000,
    iconBg: '#1e3a8a', icon: 'directions_car' },
  { id: 3, name: '다큐상조', timeAgo: '25분 전',
    desc: '고품격 상조 서비스 및 장례 준비. 40대\n이상 가망 고객 확보.',
    region: '전국', source: '상조 문의', price: 18500,
    iconBg: '#7c2d12', icon: 'groups' },
  { id: 4, name: '환급금 DB', timeAgo: '40분 전',
    desc: '미수령 환급금 조회 및 신청 이력 보유. 자산\n관리 고관심군.',
    region: '전국', source: '조회 서비스', price: 11000,
    iconBg: '#1e40af', icon: 'payments' },
  { id: 5, name: '지문적성 DB', timeAgo: '1시간 전',
    desc: '자녀 적성 검사 및 진로 상담 니즈. 3040\n학부모 타겟팅.',
    region: '서울/경기', source: '교육 박람회', price: 13000,
    iconBg: '#581c87', icon: 'fingerprint' },
];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

function FeaturedCard({ item }: { item: FeaturedProduct }) {
  return (
    <div className={`fcd-featured fcd-featured--${item.tone}`}>
      <div className="fcd-featured-overlay" />
      <div className="fcd-featured-inner">
        <div className="fcd-featured-tags">
          {item.tags.map((t, i) => (
            <span
              key={i}
              className={`fcd-f-tag fcd-f-tag--${t.variant}`}
            >
              {t.variant === 'verified' && <span className="fcd-f-tag-dot" />}
              {t.label}
            </span>
          ))}
        </div>

        <div className="fcd-featured-bottom">
          <h3 className="fcd-featured-name">{item.name}</h3>
          <p className="fcd-featured-desc">{item.desc}</p>

          <div className="fcd-featured-row">
            <div className="fcd-featured-priceblock">
              <span className="fcd-featured-pricelabel">건당 가격</span>
              <span className="fcd-featured-price">{formatPrice(item.price)}원</span>
            </div>
            <button className="fcd-featured-cta">
              상품 상세정보
              <span className="material-symbols-rounded">chevron_right</span>
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}

function ProductCard({ product }: { product: Product }) {
  return (
    <div className="fcd-card">
      <div className="fcd-card-top">
        <div className="fcd-card-top-left">
          <div
            className="fcd-card-icon"
            style={{ background: product.iconBg }}
          >
            <span className="material-symbols-rounded">{product.icon}</span>
          </div>
          <div className="fcd-card-titlewrap">
            <span className="fcd-card-name">{product.name}</span>
            <span className="fcd-card-time">{product.timeAgo}</span>
          </div>
        </div>
        <button className="fcd-card-fav" aria-label="찜">
          <span className="material-symbols-rounded">favorite_border</span>
        </button>
      </div>

      <p className="fcd-card-desc">{product.desc}</p>

      <div className="fcd-card-meta">
        <div className="fcd-meta-block">
          <span className="fcd-meta-label">지역</span>
          <span className="fcd-meta-val">{product.region}</span>
        </div>
        <div className="fcd-meta-block">
          <span className="fcd-meta-label">출처</span>
          <span className="fcd-meta-val">{product.source}</span>
        </div>
      </div>

      <div className="fcd-card-footer">
        <div className="fcd-card-price">
          {formatPrice(product.price)}<span>원</span>
        </div>
        <button className="fcd-card-add" aria-label="담기">
          <span className="material-symbols-rounded">add</span>
        </button>
      </div>
    </div>
  );
}

export default function PlannerDbStore() {
  const [activeCat, setActiveCat] = useState(0);
  const [activePage, setActivePage] = useState(1);
  const [viewMode, setViewMode] = useState<'grid' | 'list'>('grid');
  const [searchParams] = useSearchParams();
  const item = searchParams.get('item');

  if (item && PRODUCT_DETAILS[item]) {
    return <PlannerDbProductDetail data={PRODUCT_DETAILS[item]} />;
  }

  return (
    <div className="fcd">
      <div className="fcd-topbar">
        <div className="fcd-breadcrumb">
          홈 / <span>DB 스토어</span>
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

      <div className="fcd-scroll">
        <div className="fcd-content-header">
          <div className="fcd-content-header-left">
            <h1 className="fcd-page-title">프리미엄 마켓 플레이스</h1>
            <p className="fcd-page-sub">
              지난 24시간 내 검증된 고효율 가망 고객을 확보하세요. 타겟팅된 DB 패키지로 전환율을 높일 수 있습니다.
            </p>
          </div>
          <button className="fcd-charge-btn">
            <span className="material-symbols-rounded">credit_card</span>
            충전하기
          </button>
        </div>

        <div className="fcd-infobar">
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">멤버십 등급</span>
              <span className="fcd-infocard-val fcd-infocard-val--grad">다이아몬드 에이전트</span>
            </div>
            <span className="material-symbols-rounded fcd-infocard-icon">diamond</span>
          </div>
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">사용 가능 크레딧</span>
              <span className="fcd-infocard-val">1,250,000 원</span>
            </div>
            <span className="material-symbols-rounded fcd-infocard-icon">paid</span>
          </div>
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">보유 쿠폰</span>
              <span className="fcd-infocard-val">15개 사용 가능</span>
            </div>
            <span className="material-symbols-rounded fcd-infocard-icon">confirmation_number</span>
          </div>
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">최근 구매한 상품</span>
              <span className="fcd-infocard-val">메가케어</span>
            </div>
            <span className="material-symbols-rounded fcd-infocard-icon">history</span>
          </div>
        </div>

        <div className="fcd-section-title-row">
          <h2 className="fcd-section-title">추천 상품 TOP</h2>
        </div>

        <div className="fcd-featured-grid">
          {FEATURED.map((f) => <FeaturedCard key={f.id} item={f} />)}
        </div>

        <div className="fcd-body">
          <aside className="fcd-filter-sidebar">
            <div>
              <div className="fcd-filter-group-title">카테고리</div>
              <div className="fcd-filter-group">
                {CATEGORIES.map((cat, idx) => (
                  <button
                    key={idx}
                    className={`fcd-filter-item${activeCat === idx ? ' active' : ''}`}
                    onClick={() => setActiveCat(idx)}
                  >
                    <span className="fcd-filter-check">
                      {activeCat === idx && (
                        <span className="material-symbols-rounded">check</span>
                      )}
                    </span>
                    <span className="fcd-filter-label">{cat.label}</span>
                    <span className="fcd-filter-count">{cat.count}</span>
                  </button>
                ))}
              </div>
            </div>

            <div className="fcd-price-range">
              <div className="fcd-filter-group-title">가격 범위</div>
              <div className="fcd-slider-track">
                <div className="fcd-slider-fill" />
                <div className="fcd-slider-thumb fcd-slider-thumb--start" />
                <div className="fcd-slider-thumb fcd-slider-thumb--end" />
              </div>
              <div className="fcd-price-labels">
                <span>1,000원</span>
                <span>50,000원</span>
              </div>
            </div>

            <div className="fcd-sidebar-cta">
              <div className="fcd-sidebar-cta-icon">
                <span className="material-symbols-rounded">support_agent</span>
              </div>
              <div className="fcd-sidebar-cta-title">맞춤형 DB가 필요하신가요?</div>
              <div className="fcd-sidebar-cta-desc">
                상담 목적에 맞는 맞춤형 DB 패키지를 요청하세요.
              </div>
              <button className="fcd-sidebar-cta-btn">영업팀 문의</button>
            </div>
          </aside>

          <div className="fcd-allitem">
            <div className="fcd-allitem-header">
              <h2 className="fcd-section-title">전체 상품</h2>
              <div className="fcd-allitem-tools">
                <button className="fcd-sort-btn">
                  정렬: 인기순
                  <span className="material-symbols-rounded">expand_more</span>
                </button>
                <div className="fcd-view-toggle">
                  <button
                    className={`fcd-view-btn${viewMode === 'grid' ? ' active' : ''}`}
                    onClick={() => setViewMode('grid')}
                    aria-label="그리드 보기"
                  >
                    <span className="material-symbols-rounded">grid_view</span>
                  </button>
                  <button
                    className={`fcd-view-btn${viewMode === 'list' ? ' active' : ''}`}
                    onClick={() => setViewMode('list')}
                    aria-label="리스트 보기"
                  >
                    <span className="material-symbols-rounded">reorder</span>
                  </button>
                </div>
              </div>
            </div>

            <div className="fcd-product-grid">
              {PRODUCTS.map((p) => <ProductCard key={p.id} product={p} />)}
              <button className="fcd-more-card">
                <div className="fcd-more-icon">
                  <span className="material-symbols-rounded">arrow_forward</span>
                </div>
                <div className="fcd-more-title">전체 상품 보기</div>
                <div className="fcd-more-sub">100여 개 이상의 DB 더보기</div>
              </button>
            </div>

            <div className="fcd-pagination">
              <button
                className="fcd-page-btn fcd-page-btn--nav"
                onClick={() => setActivePage(Math.max(1, activePage - 1))}
              >
                <span className="material-symbols-rounded">chevron_left</span>
              </button>
              {[1, 2, 3].map((n) => (
                <button
                  key={n}
                  className={`fcd-page-btn${activePage === n ? ' active' : ''}`}
                  onClick={() => setActivePage(n)}
                >
                  {n}
                </button>
              ))}
              <span className="fcd-page-dots">...</span>
              <button
                className={`fcd-page-btn${activePage === 12 ? ' active' : ''}`}
                onClick={() => setActivePage(12)}
              >
                12
              </button>
              <button
                className="fcd-page-btn fcd-page-btn--nav"
                onClick={() => setActivePage(Math.min(12, activePage + 1))}
              >
                <span className="material-symbols-rounded">chevron_right</span>
              </button>
            </div>
          </div>
        </div>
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
