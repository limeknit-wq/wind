import { useState } from 'react';

/* ─── Types ─── */
interface Product {
  id: number;
  name: string;
  timeAgo: string;
  desc: string;
  region?: string;
  source?: string;
  price: number;
}

/* ─── Static data ─── */
const CATEGORIES = [
  { label: '전체 상품', count: 124 },
  { label: '건강 & 생명', count: 45 },
  { label: '자동차 보험', count: 32 },
  { label: '연금 & 저축', count: 18 },
];

const PRODUCTS: Product[] = [
  {
    id: 1,
    name: '메가케어',
    timeAgo: '5분 전',
    desc: '종합 건강 관리 및 의료비 보장. 유병자 및 시니어 케어 최적화.',
    region: '전국',
    source: '제휴 병원',
    price: 22000,
  },
  {
    id: 2,
    name: '차금차금',
    timeAgo: '12분 전',
    desc: '자동차 금융 및 보험 갱신 타겟. 3040 남성 오너 드라이버 집중.',
    region: '수도권',
    source: '금융 플랫폼',
    price: 15000,
  },
  {
    id: 3,
    name: '다큐상조',
    timeAgo: '25분 전',
    desc: '고품격 상조 서비스 및 장례 준비. 40대 이상 가망 고객 확보.',
    region: '전국',
    source: '자체 수집',
    price: 18500,
  },
  {
    id: 4,
    name: '환급금 DB',
    timeAgo: '40분 전',
    desc: '미수령 환급금 조회 및 신청 이력 보유. 자산관리 고관심군.',
    region: '전국',
    source: '공공 연계',
    price: 11000,
  },
  {
    id: 5,
    name: '지문적성 DB',
    timeAgo: '1시간 전',
    desc: '자녀 적성 검사 및 진로 상담 니즈. 3040 학부모 타겟팅.',
    region: '서울/경기',
    source: '교육 플랫폼',
    price: 13000,
  },
];

/* ─── Helpers ─── */
function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

/* ─── Sub-components ─── */
function ProductCard({ product }: { product: Product }) {
  return (
    <div className="fcd-card">
      <div className="fcd-card-header">
        <span className="fcd-card-name">{product.name}</span>
        <span className="fcd-card-time">{product.timeAgo}</span>
      </div>

      <p className="fcd-card-desc">{product.desc}</p>

      {(product.region || product.source) && (
        <div className="fcd-card-meta">
          {product.region && (
            <span className="fcd-meta-chip">
              <span className="material-symbols-rounded">location_on</span>
              {product.region}
            </span>
          )}
          {product.source && (
            <span className="fcd-meta-chip">
              <span className="material-symbols-rounded">hub</span>
              {product.source}
            </span>
          )}
        </div>
      )}

      <div className="fcd-card-footer">
        <div className="fcd-card-price">
          {formatPrice(product.price)}<span>원</span>
        </div>
        <button className="fcd-buy-btn">구매하기</button>
      </div>
    </div>
  );
}

/* ─── Page component ─── */
export default function PlannerDbStore() {
  const [activeCat, setActiveCat] = useState(0);
  const [activePage, setActivePage] = useState(1);

  return (
    <div className="fcd">

      {/* ── Top header bar ── */}
      <div className="fcd-topbar">
        <div className="fcd-breadcrumb">
          홈 / <span>DB 스토어</span>
        </div>
        <div className="fcd-topbar-right">
          <div className="fcd-search">
            <span className="material-symbols-rounded">search</span>
            <input type="text" placeholder="통합 검색..." />
          </div>
          <button className="fcd-icon-btn" title="알림">
            <span className="material-symbols-rounded">notifications_none</span>
          </button>
          <button className="fcd-icon-btn" title="다크모드">
            <span className="material-symbols-rounded">dark_mode</span>
          </button>
        </div>
      </div>

      {/* ── Content header ── */}
      <div className="fcd-content-header">
        <div className="fcd-content-header-left">
          <h1 className="fcd-page-title">프리미엄 마켓 플레이스</h1>
          <p className="fcd-page-sub">
            지난 24시간 내 검증된 고효율 가망 고객을 확보하세요.
            타겟팅된 DB 패키지로 전환율을 높일 수 있습니다.
          </p>
        </div>
        <button className="fcd-charge-btn">충전하기</button>
      </div>

      {/* ── Info bar ── */}
      <div className="fcd-infobar">
        <div className="fcd-infobar-badge">
          <div className="fcd-diamond-icon">
            <span className="material-symbols-rounded">diamond</span>
          </div>
          <div className="fcd-badge-info">
            <span className="fcd-badge-grade">멤버십 등급</span>
            <span className="fcd-badge-name">다이아몬드 에이전트</span>
          </div>
        </div>

        <div className="fcd-infobar-divider" />

        <div className="fcd-infobar-stat">
          <span className="fcd-infobar-stat-label">사용 가능 크레딧</span>
          <span className="fcd-infobar-stat-val accent">1,250,000 원</span>
        </div>

        <div className="fcd-infobar-divider" />

        <div className="fcd-infobar-stat">
          <span className="fcd-infobar-stat-label">보유 쿠폰</span>
          <span className="fcd-infobar-stat-val">15개 사용 가능</span>
        </div>

        <div className="fcd-infobar-divider" />

        <div className="fcd-infobar-stat">
          <span className="fcd-infobar-stat-label">최근 구매</span>
          <span className="fcd-infobar-stat-val">메가케어</span>
        </div>
      </div>

      {/* ── Section title ── */}
      <div className="fcd-section-title-row">
        <h2 className="fcd-section-title">추천 상품 TOP</h2>
        <span className="fcd-section-sub">실시간 업데이트 · {PRODUCTS.length}개 상품</span>
      </div>

      {/* ── Body: filter sidebar + product grid ── */}
      <div className="fcd-body">

        {/* Left filter sidebar */}
        <aside className="fcd-filter-sidebar">

          {/* Category filter */}
          <div>
            <div className="fcd-filter-group-title">카테고리</div>
            <div className="fcd-filter-group">
              {CATEGORIES.map((cat, idx) => (
                <button
                  key={idx}
                  className={`fcd-filter-item${activeCat === idx ? ' active' : ''}`}
                  onClick={() => setActiveCat(idx)}
                >
                  <span>{cat.label}</span>
                  <span className="fcd-filter-count">{cat.count}</span>
                </button>
              ))}
            </div>
          </div>

          {/* Price range */}
          <div className="fcd-price-range">
            <div className="fcd-price-range-title">가격 범위</div>
            <div className="fcd-price-labels">
              <span>0원</span>
              <span>30,000원</span>
            </div>
            <div className="fcd-slider-track">
              <div className="fcd-slider-fill" />
              <div className="fcd-slider-thumb" />
            </div>
          </div>

          {/* CTA box */}
          <div className="fcd-sidebar-cta">
            <div className="fcd-sidebar-cta-icon">
              <span className="material-symbols-rounded">support_agent</span>
            </div>
            <div className="fcd-sidebar-cta-title">맞춤형 DB가 필요하신가요?</div>
            <div className="fcd-sidebar-cta-desc">
              영업팀이 직접 니즈에 맞는 고품질 DB를 큐레이션해 드립니다.
            </div>
            <button className="fcd-sidebar-cta-btn">영업팀 문의</button>
          </div>

        </aside>

        {/* Product grid */}
        <div className="fcd-product-grid">
          {PRODUCTS.map((p) => (
            <ProductCard key={p.id} product={p} />
          ))}
        </div>

      </div>

      {/* ── Bottom bar ── */}
      <div className="fcd-bottom-bar">
        <div className="fcd-bottom-btns">
          <button className="fcd-outline-btn">전체 상품 보기</button>
          <button className="fcd-outline-btn">100여 개 이상의 DB 더보기</button>
        </div>

        <div className="fcd-pagination">
          <button className="fcd-page-btn" onClick={() => setActivePage(Math.max(1, activePage - 1))}>
            <span className="material-symbols-rounded" style={{ fontSize: 16 }}>chevron_left</span>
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
          <button className="fcd-page-btn dots">...</button>
          <button
            className={`fcd-page-btn${activePage === 12 ? ' active' : ''}`}
            onClick={() => setActivePage(12)}
          >
            12
          </button>
          <button className="fcd-page-btn" onClick={() => setActivePage(Math.min(12, activePage + 1))}>
            <span className="material-symbols-rounded" style={{ fontSize: 16 }}>chevron_right</span>
          </button>
        </div>
      </div>

      {/* ── Chatbot widget ── */}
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

