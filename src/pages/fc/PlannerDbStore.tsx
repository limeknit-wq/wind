import { useState, type ReactNode } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import PlannerDbProductDetail, { PRODUCT_DETAILS } from './PlannerDbProductDetail';
import {
  BellIcon,
  CartIcon,
  CheckIcon,
  ChevronDownIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  CreditCardIcon,
  ExchangeIcon,
  FingerprintIcon,
  GridViewIcon,
  HeadsetIcon,
  HeartIcon,
  ListViewIcon,
  MedicalIcon,
  SearchIcon,
  UsersIcon,
  VehicleCarIcon,
  XIcon,
} from '../../components/shared/icons';

/* ── 최근 구매 상품 데이터 ── */
interface RecentPurchase {
  name: string;
  category: string;
}

const RECENT_PURCHASES: RecentPurchase[] = [
  { name: '메가케어', category: '건강/생명' },
  { name: '차금차금', category: '자동차' },
  { name: '다큐상조 DB', category: '상조' },
  { name: '환급금 DB', category: '금융' },
  { name: '지문적성 DB', category: '교육' },
];

interface Product {
  id: number;
  name: string;
  slug?: string;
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
  slug?: string;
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
    slug: 'charge',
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
    slug: 'megacare',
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
    slug: 'daiku',
    desc: '고품격 상조 서비스 및 장례 준비.\n40대 이상 가망 고객 확보에 최적.',
    price: 18500,
    tags: [
      { label: '신규 입고', variant: 'verified' },
    ],
    tone: 'family',
  },
];

const PRODUCTS: Product[] = [
  { id: 1, name: '메가케어', slug: 'megacare', timeAgo: '5분 전',
    desc: '종합 건강 관리 및 의료비 보장. 유병자 및\n시니어 케어 최적화.',
    region: '전국', source: '제휴 병원', price: 22000,
    iconBg: 'var(--db-bg-megacare)', icon: 'favorite' },
  { id: 2, name: '차금차금', slug: 'charge', timeAgo: '12분 전',
    desc: '자동차 금융 및 보험 갱신 타겟. 3040 남성\n오너 드라이버 집중.',
    region: '수도권', source: '금융 플랫폼', price: 15000,
    iconBg: 'var(--db-bg-charge)', icon: 'directions_car' },
  { id: 3, name: '다큐상조', slug: 'daiku', timeAgo: '25분 전',
    desc: '고품격 상조 서비스 및 장례 준비. 40대\n이상 가망 고객 확보.',
    region: '전국', source: '상조 문의', price: 18500,
    iconBg: 'var(--db-bg-daiku)', icon: 'groups' },
  { id: 4, name: '환급금 DB', slug: 'refund', timeAgo: '40분 전',
    desc: '미수령 환급금 조회 및 신청 이력 보유. 자산\n관리 고관심군.',
    region: '전국', source: '조회 서비스', price: 11000,
    iconBg: 'var(--db-bg-refund)', icon: 'payments' },
  { id: 5, name: '지문적성 DB', slug: 'fingerprint', timeAgo: '1시간 전',
    desc: '자녀 적성 검사 및 진로 상담 니즈. 3040\n학부모 타겟팅.',
    region: '서울/경기', source: '교육 박람회', price: 13000,
    iconBg: 'var(--db-bg-fingerprint)', icon: 'fingerprint' },
];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

/* ── SVG Icon Components ── */

function IcoInfoCard() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">
      <rect x="3" y="6" width="26" height="20" rx="3" fill="var(--db-card-accent)" />
      <rect x="3" y="6" width="26" height="20" rx="3" fill="url(#icCardGrad)" />
      <rect x="3" y="12" width="26" height="4" fill="var(--color-warning)" />
      <line x1="7" y1="20" x2="14" y2="20" stroke="var(--text-on-accent)" strokeWidth="1.4" strokeLinecap="round" opacity="0.7" />
      <line x1="7" y1="22.5" x2="11" y2="22.5" stroke="var(--text-on-accent)" strokeWidth="1.2" strokeLinecap="round" opacity="0.5" />
      <defs>
        <linearGradient id="icCardGrad" x1="3" y1="6" x2="29" y2="26" gradientUnits="userSpaceOnUse">
          <stop stopColor="var(--db-card-accent-light)" stopOpacity="0.6" />
          <stop offset="1" stopColor="var(--db-card-accent)" stopOpacity="0" />
        </linearGradient>
      </defs>
    </svg>
  );
}

function IcoInfoTicket() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">
      <g transform="rotate(-30 16 16)">
        <rect x="4" y="9" width="24" height="14" rx="3" fill="var(--db-card-accent)" />
        <rect x="4" y="9" width="24" height="14" rx="3" fill="url(#icTicketGrad)" />
        <circle cx="4" cy="16" r="2.5" fill="var(--db-card-dark)" />
        <circle cx="28" cy="16" r="2.5" fill="var(--db-card-dark)" />
        <line x1="12" y1="11" x2="12" y2="21" stroke="var(--db-card-teal)" strokeWidth="1.6" strokeLinecap="round" strokeDasharray="2 2" />
      </g>
      <defs>
        <linearGradient id="icTicketGrad" x1="4" y1="9" x2="28" y2="23" gradientUnits="userSpaceOnUse">
          <stop stopColor="var(--db-card-accent-light)" stopOpacity="0.5" />
          <stop offset="1" stopColor="var(--db-card-accent)" stopOpacity="0" />
        </linearGradient>
      </defs>
    </svg>
  );
}

function IcoInfoClock() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">
      <circle cx="16" cy="16" r="12" fill="var(--db-card-accent)" />
      <circle cx="16" cy="16" r="12" fill="url(#icClockGrad)" />
      <path d="M10 8C7.5 10.5 6.5 14 7.5 17.5C8.5 21 11 23.5 14 24.5" stroke="var(--db-card-violet)" strokeWidth="2" strokeLinecap="round" fill="none" />
      <polyline points="8,6 10,8 7.5,9.5" stroke="var(--db-card-violet)" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" fill="none" />
      <line x1="16" y1="11" x2="16" y2="16.5" stroke="var(--text-on-accent)" strokeWidth="2" strokeLinecap="round" />
      <line x1="16" y1="16.5" x2="20" y2="18.5" stroke="var(--text-on-accent)" strokeWidth="2" strokeLinecap="round" />
      <defs>
        <linearGradient id="icClockGrad" x1="4" y1="4" x2="28" y2="28" gradientUnits="userSpaceOnUse">
          <stop stopColor="var(--db-card-accent-light)" stopOpacity="0.5" />
          <stop offset="1" stopColor="var(--db-card-accent)" stopOpacity="0" />
        </linearGradient>
      </defs>
    </svg>
  );
}

/* ── Product Icon Mapping ── */
const PRODUCT_ICONS: Record<string, (props: { size?: number }) => ReactNode> = {
  favorite: MedicalIcon,
  directions_car: VehicleCarIcon,
  groups: UsersIcon,
  payments: ExchangeIcon,
  fingerprint: FingerprintIcon,
};

/* ── Components ── */

function FeaturedCard({ item, onClick }: { item: FeaturedProduct; onClick?: () => void }) {
  return (
    <div
      className={`fcd-featured fcd-featured--${item.tone}${onClick ? ' fcd-featured--clickable' : ''}`}
      onClick={onClick}
    >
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
            <button className="fcd-featured-cta" onClick={(e) => { e.stopPropagation(); onClick?.(); }}>
              상품 상세정보
              <ChevronRightIcon size={12} />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}

function ProductCard({ product, onClick }: { product: Product; onClick?: () => void }) {
  const IconComponent = PRODUCT_ICONS[product.icon];
  return (
    <div className={`fcd-card${onClick ? ' fcd-card--clickable' : ''}`} onClick={onClick}>
      <div className="fcd-card-top">
        <div className="fcd-card-top-left">
          <div
            className="fcd-card-icon"
            style={{ background: product.iconBg }}
          >
            {IconComponent ? <IconComponent /> : null}
          </div>
          <div className="fcd-card-titlewrap">
            <span className="fcd-card-name">{product.name}</span>
            <span className="fcd-card-time">{product.timeAgo}</span>
          </div>
        </div>
        <button className="fcd-card-fav" aria-label="찜">
          <HeartIcon size={20} />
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
    </div>
  );
}

/* ── 영업팀 문의 모달 ── */
function InquiryModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const [inquiryName, setInquiryName] = useState('');
  const [inquiryPhone, setInquiryPhone] = useState('');
  const [inquiryContent, setInquiryContent] = useState('');

  if (!open) return null;

  return (
    <div
      className="fcd-inquiry-modal-overlay"
      onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}
    >
      <div className="fcd-inquiry-modal">
        <div className="fcd-inquiry-modal-header">
          <h3>영업팀 문의</h3>
          <button className="fcd-inquiry-modal-close" onClick={onClose} aria-label="닫기">
            <XIcon />
          </button>
        </div>
        <div className="fcd-inquiry-form">
          <div className="fcd-inquiry-field">
            <label className="fcd-inquiry-label">이름</label>
            <input
              className="fcd-inquiry-input"
              type="text"
              placeholder="이름을 입력하세요"
              value={inquiryName}
              onChange={(e) => setInquiryName(e.target.value)}
            />
          </div>
          <div className="fcd-inquiry-field">
            <label className="fcd-inquiry-label">연락처</label>
            <input
              className="fcd-inquiry-input"
              type="tel"
              placeholder="010-0000-0000"
              value={inquiryPhone}
              onChange={(e) => setInquiryPhone(e.target.value)}
            />
          </div>
          <div className="fcd-inquiry-field">
            <label className="fcd-inquiry-label">문의 내용</label>
            <textarea
              className="fcd-inquiry-textarea"
              placeholder="문의하실 내용을 입력하세요"
              rows={4}
              value={inquiryContent}
              onChange={(e) => setInquiryContent(e.target.value)}
            />
          </div>
        </div>
        <div className="fcd-inquiry-modal-footer">
          <button className="fcd-inquiry-cancel" onClick={onClose}>취소</button>
          <button className="fcd-inquiry-submit" onClick={onClose}>문의하기</button>
        </div>
      </div>
    </div>
  );
}

export default function PlannerDbStore() {
  const [activeCat, setActiveCat] = useState(0);
  const [activePage, setActivePage] = useState(1);
  const [viewMode, setViewMode] = useState<'grid' | 'list'>('grid');
  const [inquiryOpen, setInquiryOpen] = useState(false);
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const item = searchParams.get('item');

  if (item && PRODUCT_DETAILS[item]) {
    return <PlannerDbProductDetail data={PRODUCT_DETAILS[item]} />;
  }

  const goToDetail = (slug?: string) => {
    if (slug && PRODUCT_DETAILS[slug]) {
      setSearchParams({ item: slug });
    }
  };

  return (
    <div className="fcd">
      <InquiryModal open={inquiryOpen} onClose={() => setInquiryOpen(false)} />
      <div className="fcd-topbar">
        <div className="fcd-breadcrumb">
          홈 / <span>DB 스토어</span>
        </div>
        <div className="fcd-topbar-right">
          <div className="fcd-search">
            <input type="text" placeholder="통합 검색 (공지, 상품, 고객)..." />
            <SearchIcon size={18} />
          </div>
          <button className="fcd-icon-btn fcd-icon-btn--badge" title="장바구니" onClick={() => navigate('/planner/cart')}>
            <CartIcon size={20} />
            <span className="fcd-badge">2</span>
          </button>
          <button className="fcd-icon-btn" title="알림" onClick={() => navigate('/planner/notice')}>
            <BellIcon size={20} />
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
          <button className="fcd-charge-btn" onClick={() => navigate('/planner/point-charge')}>
            <CreditCardIcon size={20} />
            충전하기
          </button>
        </div>

        <div className="fcd-infobar">
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">사용 가능 크레딧</span>
              <span className="fcd-infocard-val">1,250,000 원</span>
            </div>
            <div className="fcd-infocard-icon">
              <IcoInfoCard />
            </div>
          </div>
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">보유 쿠폰</span>
              <span className="fcd-infocard-val">15개 사용 가능</span>
            </div>
            <div className="fcd-infocard-icon">
              <IcoInfoTicket />
            </div>
          </div>
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">최근 구매한 상품</span>
              <span className="fcd-infocard-val">{RECENT_PURCHASES[0].name}</span>
            </div>
            <div className="fcd-infocard-icon">
              <IcoInfoClock />
            </div>
          </div>
        </div>

        <div className="fcd-section-title-row">
          <h2 className="fcd-section-title">추천 상품 TOP</h2>
        </div>

        <div className="fcd-featured-grid">
          {FEATURED.map((f) => (
            <FeaturedCard
              key={f.id}
              item={f}
              onClick={() => goToDetail(f.slug)}
            />
          ))}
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
                      {activeCat === idx && <CheckIcon />}
                    </span>
                    <span className="fcd-filter-label">{cat.label}</span>
                    <span className="fcd-filter-count">{cat.count}</span>
                  </button>
                ))}
              </div>
            </div>

            <button className="fcd-inquiry-btn" onClick={() => setInquiryOpen(true)}>
              <HeadsetIcon />
              영업팀 문의
            </button>
          </aside>

          <div className="fcd-allitem">
            <div className="fcd-allitem-header">
              <h2 className="fcd-section-title">전체 상품</h2>
              <div className="fcd-allitem-tools">
                <button className="fcd-sort-btn">
                  인기순
                  <ChevronDownIcon size={12} />
                </button>
                <div className="fcd-view-toggle">
                  <button
                    className={`fcd-view-btn${viewMode === 'grid' ? ' active' : ''}`}
                    onClick={() => setViewMode('grid')}
                    aria-label="그리드 보기"
                  >
                    <GridViewIcon />
                  </button>
                  <button
                    className={`fcd-view-btn${viewMode === 'list' ? ' active' : ''}`}
                    onClick={() => setViewMode('list')}
                    aria-label="리스트 보기"
                  >
                    <ListViewIcon />
                  </button>
                </div>
              </div>
            </div>

            <div className="fcd-product-grid">
              {PRODUCTS.map((p) => (
                <ProductCard
                  key={p.id}
                  product={p}
                  onClick={() => goToDetail(p.slug)}
                />
              ))}
            </div>

            <div className="fcd-pagination">
              <button
                className="fcd-page-btn fcd-page-btn--nav"
                onClick={() => setActivePage(Math.max(1, activePage - 1))}
              >
                <ChevronLeftIcon size={12} />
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
                className={`fcd-page-btn${activePage === 5 ? ' active' : ''}`}
                onClick={() => setActivePage(5)}
              >
                5
              </button>
              <button
                className="fcd-page-btn fcd-page-btn--nav"
                onClick={() => setActivePage(Math.min(5, activePage + 1))}
              >
                <ChevronRightIcon size={12} />
              </button>
            </div>
          </div>
        </div>
      </div>

      <button className="fcd-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>
    </div>
  );
}
