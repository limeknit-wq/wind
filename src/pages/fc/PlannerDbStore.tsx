import { useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import PlannerDbProductDetail, { PRODUCT_DETAILS } from './PlannerDbProductDetail';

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
    iconBg: '#064e3b', icon: 'favorite' },
  { id: 2, name: '차금차금', slug: 'charge', timeAgo: '12분 전',
    desc: '자동차 금융 및 보험 갱신 타겟. 3040 남성\n오너 드라이버 집중.',
    region: '수도권', source: '금융 플랫폼', price: 15000,
    iconBg: '#1e3a8a', icon: 'directions_car' },
  { id: 3, name: '다큐상조', slug: 'daiku', timeAgo: '25분 전',
    desc: '고품격 상조 서비스 및 장례 준비. 40대\n이상 가망 고객 확보.',
    region: '전국', source: '상조 문의', price: 18500,
    iconBg: '#4c1d95', icon: 'groups' },
  { id: 4, name: '환급금 DB', slug: 'refund', timeAgo: '40분 전',
    desc: '미수령 환급금 조회 및 신청 이력 보유. 자산\n관리 고관심군.',
    region: '전국', source: '조회 서비스', price: 11000,
    iconBg: '#78350f', icon: 'payments' },
  { id: 5, name: '지문적성 DB', slug: 'fingerprint', timeAgo: '1시간 전',
    desc: '자녀 적성 검사 및 진로 상담 니즈. 3040\n학부모 타겟팅.',
    region: '서울/경기', source: '교육 박람회', price: 13000,
    iconBg: '#831843', icon: 'fingerprint' },
];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

/* ── SVG Icon Components ── */

function IcoSearch() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18" fill="none">
      <circle cx="7.5" cy="7.5" r="6" stroke="currentColor" strokeWidth="1.8" />
      <line x1="12" y1="12" x2="16.5" y2="16.5" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
    </svg>
  );
}

function IcoCart() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20" fill="none">
      <path d="M5 2L3 5V17C3 17.55 3.45 18 4 18H16C16.55 18 17 17.55 17 17V5L15 2H5Z" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M3 5H17" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
      <path d="M13 8C13 9.66 11.66 11 10 11C8.34 11 7 9.66 7 8" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoBell() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20" fill="none">
      <path d="M15 7C15 5.67 14.47 4.4 13.54 3.46C12.6 2.53 11.33 2 10 2C8.67 2 7.4 2.53 6.46 3.46C5.53 4.4 5 5.67 5 7C5 12 3 14 3 14H17C17 14 15 12 15 7Z" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M11.73 17C11.56 17.34 11.3 17.62 10.98 17.82C10.66 18.02 10.3 18.13 9.93 18.13C9.56 18.13 9.2 18.02 8.88 17.82C8.56 17.62 8.3 17.34 8.13 17" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoCredit() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="22" height="18" viewBox="0 0 22 18" fill="none">
      <rect x="1" y="1" width="20" height="16" rx="2.5" stroke="currentColor" strokeWidth="1.6" />
      <line x1="1" y1="6.5" x2="21" y2="6.5" stroke="currentColor" strokeWidth="1.6" />
      <line x1="4" y1="11" x2="10" y2="11" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <line x1="4" y1="13.5" x2="7" y2="13.5" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
    </svg>
  );
}

function IcoInfoCard() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">
      <rect x="3" y="6" width="26" height="20" rx="3" fill="#6c72ff" />
      <rect x="3" y="6" width="26" height="20" rx="3" fill="url(#icCardGrad)" />
      <rect x="3" y="12" width="26" height="4" fill="#fbbf24" />
      <line x1="7" y1="20" x2="14" y2="20" stroke="#fff" strokeWidth="1.4" strokeLinecap="round" opacity="0.7" />
      <line x1="7" y1="22.5" x2="11" y2="22.5" stroke="#fff" strokeWidth="1.2" strokeLinecap="round" opacity="0.5" />
      <defs>
        <linearGradient id="icCardGrad" x1="3" y1="6" x2="29" y2="26" gradientUnits="userSpaceOnUse">
          <stop stopColor="#818cf8" stopOpacity="0.6" />
          <stop offset="1" stopColor="#6c72ff" stopOpacity="0" />
        </linearGradient>
      </defs>
    </svg>
  );
}

function IcoInfoTicket() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">
      <g transform="rotate(-30 16 16)">
        <rect x="4" y="9" width="24" height="14" rx="3" fill="#6c72ff" />
        <rect x="4" y="9" width="24" height="14" rx="3" fill="url(#icTicketGrad)" />
        <circle cx="4" cy="16" r="2.5" fill="#1e1b4b" />
        <circle cx="28" cy="16" r="2.5" fill="#1e1b4b" />
        <line x1="12" y1="11" x2="12" y2="21" stroke="#14b8a6" strokeWidth="1.6" strokeLinecap="round" strokeDasharray="2 2" />
      </g>
      <defs>
        <linearGradient id="icTicketGrad" x1="4" y1="9" x2="28" y2="23" gradientUnits="userSpaceOnUse">
          <stop stopColor="#818cf8" stopOpacity="0.5" />
          <stop offset="1" stopColor="#6c72ff" stopOpacity="0" />
        </linearGradient>
      </defs>
    </svg>
  );
}

function IcoInfoClock() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">
      <circle cx="16" cy="16" r="12" fill="#6c72ff" />
      <circle cx="16" cy="16" r="12" fill="url(#icClockGrad)" />
      <path d="M10 8C7.5 10.5 6.5 14 7.5 17.5C8.5 21 11 23.5 14 24.5" stroke="#c4b5fd" strokeWidth="2" strokeLinecap="round" fill="none" />
      <polyline points="8,6 10,8 7.5,9.5" stroke="#c4b5fd" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" fill="none" />
      <line x1="16" y1="11" x2="16" y2="16.5" stroke="#fff" strokeWidth="2" strokeLinecap="round" />
      <line x1="16" y1="16.5" x2="20" y2="18.5" stroke="#fff" strokeWidth="2" strokeLinecap="round" />
      <defs>
        <linearGradient id="icClockGrad" x1="4" y1="4" x2="28" y2="28" gradientUnits="userSpaceOnUse">
          <stop stopColor="#818cf8" stopOpacity="0.5" />
          <stop offset="1" stopColor="#6c72ff" stopOpacity="0" />
        </linearGradient>
      </defs>
    </svg>
  );
}

function IcoMedical() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
      <path d="M8 2H16C17.1 2 18 2.9 18 4V20C18 21.1 17.1 22 16 22H8C6.9 22 6 21.1 6 20V4C6 2.9 6.9 2 8 2Z" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M6 6H18" stroke="currentColor" strokeWidth="1.8" />
      <path d="M6 18H18" stroke="currentColor" strokeWidth="1.8" />
      <line x1="12" y1="10" x2="12" y2="14" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
      <line x1="10" y1="12" x2="14" y2="12" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
    </svg>
  );
}

function IcoCar() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
      <path d="M5 17H3V13L5 7H19L21 13V17H19" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M3 13H21" stroke="currentColor" strokeWidth="1.8" />
      <circle cx="7.5" cy="17" r="1.5" stroke="currentColor" strokeWidth="1.6" />
      <circle cx="16.5" cy="17" r="1.5" stroke="currentColor" strokeWidth="1.6" />
      <line x1="9" y1="17" x2="15" y2="17" stroke="currentColor" strokeWidth="1.6" />
    </svg>
  );
}

function IcoGroup() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
      <circle cx="9" cy="7" r="3" stroke="currentColor" strokeWidth="1.8" />
      <path d="M3 20C3 16.69 5.69 14 9 14C12.31 14 15 16.69 15 20" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
      <circle cx="17" cy="8.5" r="2.2" stroke="currentColor" strokeWidth="1.6" />
      <path d="M16 14.5C17 14.2 18.2 14.2 19 14.5C20.4 15 21 16.5 21 18" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
    </svg>
  );
}

function IcoExchange() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
      <circle cx="12" cy="12" r="9" stroke="currentColor" strokeWidth="1.8" />
      <path d="M12 7V17" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
      <path d="M9 9.5C9 8.67 10.34 8 12 8C13.66 8 15 8.67 15 9.5C15 10.6 13 10.8 12 11.2C11 11.6 9 11.8 9 13C9 13.83 10.34 14.5 12 14.5C13.66 14.5 15 13.83 15 13" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
      <path d="M7 5L5.5 3.5" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <path d="M5.5 3.5L4 5" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <path d="M5.5 3.5V7" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <path d="M17 19L18.5 20.5" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <path d="M18.5 20.5L20 19" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <path d="M18.5 20.5V17" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
    </svg>
  );
}

function IcoFingerprint() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
      <path d="M12 2C8.13 2 5 5.13 5 9V12C5 16.42 7.03 20.17 10.22 22.5" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
      <path d="M19 9C19 5.13 15.87 2 12 2" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
      <path d="M19 9V12C19 14.76 18.18 17.3 16.78 19.4" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
      <path d="M8 9C8 6.79 9.79 5 12 5C14.21 5 16 6.79 16 9" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
      <path d="M8 9V12C8 15.31 9.22 18.36 11.24 20.7" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
      <path d="M16 9V12C16 14.08 15.44 16.04 14.44 17.73" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
      <path d="M12 9V12C12 14 12.5 15 13 16.5" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" fill="none" />
    </svg>
  );
}

function IcoHeart() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="18" viewBox="0 0 20 18" fill="none">
      <path d="M10 16.35L8.55 15.03C3.4 10.36 1 8.28 1 5.5C1 3.42 2.42 2 4.5 2C5.74 2 6.93 2.56 7.75 3.46L10 5.89L12.25 3.46C13.07 2.56 14.26 2 15.5 2C17.58 2 19 3.42 19 5.5C19 8.28 16.6 10.36 11.45 15.04L10 16.35Z" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoPlus() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 12 12" fill="none">
      <line x1="6" y1="1" x2="6" y2="11" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
      <line x1="1" y1="6" x2="11" y2="6" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
    </svg>
  );
}

function IcoChevronRight() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="6" height="12" viewBox="0 0 6 12" fill="none">
      <path d="M1 1L5 6L1 11" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoGridView() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="15" height="15" viewBox="0 0 15 15" fill="none">
      <rect x="0.5" y="0.5" width="6" height="6" rx="1" stroke="currentColor" strokeWidth="1.2" />
      <rect x="8.5" y="0.5" width="6" height="6" rx="1" stroke="currentColor" strokeWidth="1.2" />
      <rect x="0.5" y="8.5" width="6" height="6" rx="1" stroke="currentColor" strokeWidth="1.2" />
      <rect x="8.5" y="8.5" width="6" height="6" rx="1" stroke="currentColor" strokeWidth="1.2" />
    </svg>
  );
}

function IcoListView() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="17" height="13" viewBox="0 0 17 13" fill="none">
      <line x1="0.5" y1="1.5" x2="16.5" y2="1.5" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
      <line x1="0.5" y1="6.5" x2="16.5" y2="6.5" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
      <line x1="0.5" y1="11.5" x2="16.5" y2="11.5" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
    </svg>
  );
}

function IcoChevronDown() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="11" height="6" viewBox="0 0 11 6" fill="none">
      <path d="M1 1L5.5 5L10 1" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoCheck() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="12" height="10" viewBox="0 0 12 10" fill="none">
      <path d="M1 5L4.5 8.5L11 1.5" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoChevronLeft() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="6" height="10" viewBox="0 0 6 10" fill="none">
      <path d="M5 1L1 5L5 9" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function IcoHeadset() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20" fill="none">
      <path d="M3 10V9C3 5.13 6.13 2 10 2C13.87 2 17 5.13 17 9V10" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
      <rect x="1" y="10" width="4" height="5" rx="1.5" stroke="currentColor" strokeWidth="1.4" />
      <rect x="15" y="10" width="4" height="5" rx="1.5" stroke="currentColor" strokeWidth="1.4" />
      <path d="M17 15V16C17 17.1 16.1 18 15 18H12" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
      <circle cx="11" cy="18" r="1" fill="currentColor" />
    </svg>
  );
}

function IcoClose() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16" fill="none">
      <line x1="2" y1="2" x2="14" y2="14" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
      <line x1="14" y1="2" x2="2" y2="14" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
    </svg>
  );
}

/* ── Product Icon Mapping ── */
const PRODUCT_ICONS: Record<string, () => React.ReactNode> = {
  favorite: IcoMedical,
  directions_car: IcoCar,
  groups: IcoGroup,
  payments: IcoExchange,
  fingerprint: IcoFingerprint,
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
              <IcoChevronRight />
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
          <IcoHeart />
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
            <IcoClose />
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
            <IcoSearch />
          </div>
          <button className="fcd-icon-btn fcd-icon-btn--badge" title="장바구니" onClick={() => navigate('/planner/cart')}>
            <IcoCart />
            <span className="fcd-badge">2</span>
          </button>
          <button className="fcd-icon-btn" title="알림" onClick={() => navigate('/planner/notice')}>
            <IcoBell />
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
            <IcoCredit />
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
                      {activeCat === idx && <IcoCheck />}
                    </span>
                    <span className="fcd-filter-label">{cat.label}</span>
                    <span className="fcd-filter-count">{cat.count}</span>
                  </button>
                ))}
              </div>
            </div>

            <button className="fcd-inquiry-btn" onClick={() => setInquiryOpen(true)}>
              <IcoHeadset />
              영업팀 문의
            </button>
          </aside>

          <div className="fcd-allitem">
            <div className="fcd-allitem-header">
              <h2 className="fcd-section-title">전체 상품</h2>
              <div className="fcd-allitem-tools">
                <button className="fcd-sort-btn">
                  인기순
                  <IcoChevronDown />
                </button>
                <div className="fcd-view-toggle">
                  <button
                    className={`fcd-view-btn${viewMode === 'grid' ? ' active' : ''}`}
                    onClick={() => setViewMode('grid')}
                    aria-label="그리드 보기"
                  >
                    <IcoGridView />
                  </button>
                  <button
                    className={`fcd-view-btn${viewMode === 'list' ? ' active' : ''}`}
                    onClick={() => setViewMode('list')}
                    aria-label="리스트 보기"
                  >
                    <IcoListView />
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
                <IcoChevronLeft />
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
                <IcoChevronRight />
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
