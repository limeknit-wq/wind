import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PRODUCT_DETAILS } from './PlannerDbProductDetail';
import {
  ArrowRightIcon,
  CheckIcon,
  ChevronDownIcon,
  GridViewIcon,
  ListViewIcon,
  XIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import type { PlannerPointBalance } from '../../types';

interface Product {
  id: number;
  name: string;
  slug: string;
  desc: string;
  region: string;
  source: string;
  price: number;
  logo: string;
}

interface FeaturedProduct {
  id: number;
  name: string;
  slug: string;
  badge: string;
  price: number;
  desc: string;
  illustration: string;
  illustrationAlt: string;
  tone: 'auto' | 'care' | 'family';
}

type StockState = number | null | 'error';

function stockLabel(state: StockState | undefined): string {
  if (state === undefined || state === null) return '잔여 확인 중';
  if (state === 'error') return '잔여 정보 없음';
  if (state === 0) return '품절';
  return `잔여 ${state.toLocaleString('ko-KR')}건`;
}

function isSoldOut(state: StockState | undefined): boolean {
  return state === 0;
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
    name: '차금차금 DB',
    slug: 'charge',
    badge: '검증됨',
    price: 15000,
    desc: '자동차 금융 및 보험 갱신 타겟.\n3040 남성 오너 드라이버 집중 패키지.',
    illustration: '/dbstore/charge.png',
    illustrationAlt: '차금차금 일러스트',
    tone: 'auto',
  },
  {
    id: 2,
    name: '메가케어 DB',
    slug: 'megacare',
    badge: '인기상품',
    price: 22000,
    desc: '종합 건강 관리 및 의료비 보장 니즈.\n유병자 및 시니어 케어 최적화 DB.',
    illustration: '/dbstore/megacare.png',
    illustrationAlt: '메가케어 일러스트',
    tone: 'care',
  },
  {
    id: 3,
    name: '다큐상조 DB',
    slug: 'daiku',
    badge: '신규상품',
    price: 18500,
    desc: '고품격 상조 서비스 및 장례 준비.\n40대 이상 가망 고객 확보에 최적.',
    illustration: '/dbstore/daiku.png',
    illustrationAlt: '다큐상조 일러스트',
    tone: 'family',
  },
];

const PRODUCTS: Product[] = [
  { id: 1, name: '메가케어 DB', slug: 'megacare',
    desc: '종합 건강 관리 및 의료비 보장. 유병자 및 시니어 케어 최적화.',
    region: '전국', source: '제휴 병원', price: 22000,
    logo: '/dbstore/megacare.png' },
  { id: 2, name: '차금차금 DB', slug: 'charge',
    desc: '자동차 금융 및 보험 갱신 타겟. 3040 남성 오너 드라이버 집중.',
    region: '수도권', source: '금융 플랫폼', price: 15000,
    logo: '/dbstore/charge.png' },
  { id: 3, name: '다큐상조 DB', slug: 'daiku',
    desc: '고품격 상조 서비스 및 장례 준비. 40대 이상 가망 고객 확보.',
    region: '전국', source: '상조 문의', price: 18500,
    logo: '/dbstore/daiku.png' },
  { id: 4, name: '환급금 DB', slug: 'refund',
    desc: '미수령 환급금 조회 및 신청 이력 보유. 자산 관리 고관심군.',
    region: '전국', source: '조회 서비스', price: 11000,
    logo: '/dbstore/refund.png' },
  { id: 5, name: '지문적성 DB', slug: 'fingerprint',
    desc: '자녀 적성 검사 및 진로 상담 니즈. 3040 학부모 타겟팅.',
    region: '서울/경기', source: '교육 박람회', price: 13000,
    logo: '/dbstore/fingerprint.png' },
  { id: 6, name: '계절별 취미 DB', slug: 'hobby',
    desc: '시즌별 취미·여가 활동 관심군. 라이프스타일 보장 상품 매칭에 적합.',
    region: '전국', source: '취미 플랫폼', price: 12000,
    logo: '/dbstore/hobby.png' },
  { id: 7, name: '군인 DB', slug: 'military',
    desc: '현역·예비역 및 군인 가족 타겟. 단체보험·연금 상품 연결.',
    region: '전국', source: '군 복지몰', price: 14000,
    logo: '/dbstore/military.png' },
  { id: 8, name: '사업자 DB', slug: 'business',
    desc: '개인사업자·소상공인 데이터. 단체보험·세제 적격 상품 타겟.',
    region: '전국', source: '사업자 등록', price: 17000,
    logo: '/dbstore/business.png' },
  { id: 9, name: '생애주기 DB', slug: 'lifecycle',
    desc: '결혼·출산·은퇴 등 생애 이벤트 관심군. 종합 설계 제안에 최적.',
    region: '전국', source: '라이프 이벤트', price: 16000,
    logo: '/dbstore/lifecycle.png' },
  { id: 10, name: '시민보장 DB', slug: 'civic',
    desc: '시민 안전·재해 보장 관심 고객. 보장성 보험 매칭.',
    region: '전국', source: '지자체 채널', price: 10000,
    logo: '/dbstore/civic.png' },
  { id: 11, name: '어린이 DB', slug: 'kids',
    desc: '영유아·초등 자녀를 둔 학부모. 어린이보험·교육비 보장 타겟.',
    region: '전국', source: '육아 커뮤니티', price: 15000,
    logo: '/dbstore/kids.png' },
  { id: 12, name: '재무설계 DB', slug: 'finance',
    desc: '자산관리·은퇴설계 컨설팅 의향 고객. 고관여 종합 설계 가망군.',
    region: '전국', source: '재무 컨설팅', price: 20000,
    logo: '/dbstore/finance.png' },
];

const ALL_SLUGS: string[] = [
  'charge', 'megacare', 'daiku', 'refund', 'fingerprint',
  'hobby', 'military', 'business', 'lifecycle', 'civic', 'kids', 'finance',
];

/* ── Components ── */

function FeaturedCard({
  item,
  stock,
  onClick,
}: {
  item: FeaturedProduct;
  stock: StockState | undefined;
  onClick?: () => void;
}) {
  const soldOut = isSoldOut(stock);
  const clickable = !!onClick && !soldOut;
  return (
    <div
      className={`fcd-featured fcd-featured--${item.tone}${clickable ? ' fcd-featured--clickable' : ''}${soldOut ? ' fcd-featured--soldout' : ''}`}
      onClick={clickable ? onClick : undefined}
    >
      <img className="fcd-featured-illust" src={item.illustration} alt={item.illustrationAlt} />
      <div className="fcd-featured-inner">
        <div className="fcd-featured-head">
          <h3 className="fcd-featured-name">{item.name}</h3>
          <span className={`fcd-featured-badge${soldOut ? ' fcd-featured-badge--soldout' : ''}`}>
            {soldOut ? '품절' : item.badge}
          </span>
        </div>
        <div className="fcd-featured-price">
          <span className="fcd-featured-amount">₩ {item.price.toLocaleString('ko-KR')}</span>
          <span className="fcd-featured-unit">(건당)</span>
          <span className={`fcd-featured-stock${soldOut ? ' fcd-featured-stock--soldout' : ''}`}>
            {stockLabel(stock)}
          </span>
        </div>
        <p className="fcd-featured-desc">{item.desc}</p>
        <button
          type="button"
          className="fcd-featured-cta"
          disabled={soldOut}
          onClick={(e) => { e.stopPropagation(); if (!soldOut) onClick?.(); }}
        >
          {soldOut ? '품절 (다음 입고를 기다려주세요)' : '상품 상세보기'}
        </button>
      </div>
    </div>
  );
}

function ProductListItem({
  product,
  stock,
  onClick,
}: {
  product: Product;
  stock: StockState | undefined;
  onClick?: () => void;
}) {
  const soldOut = isSoldOut(stock);
  const clickable = !!onClick && !soldOut;
  return (
    <div
      className={`fcd-listitem${clickable ? ' fcd-listitem--clickable' : ''}${soldOut ? ' fcd-listitem--soldout' : ''}`}
      onClick={clickable ? onClick : undefined}
    >
      <img className="fcd-listitem-logo" src={product.logo} alt={product.name} />
      <div className="fcd-listitem-info">
        <div className="fcd-listitem-titlerow">
          <span className="fcd-listitem-name">{product.name}</span>
          <span className={`fcd-listitem-time${soldOut ? ' fcd-listitem-time--soldout' : ''}`}>
            {stockLabel(stock)}
          </span>
        </div>
        <p className="fcd-listitem-desc">{product.desc}</p>
      </div>
      <div className="fcd-listitem-meta">
        <span className="fcd-listitem-meta-label">지역</span>
        <span className="fcd-listitem-meta-val">{product.region}</span>
      </div>
      <div className="fcd-listitem-meta">
        <span className="fcd-listitem-meta-label">출처</span>
        <span className="fcd-listitem-meta-val">{product.source}</span>
      </div>
      <div className="fcd-listitem-price">
        ₩ {product.price.toLocaleString('ko-KR')}
        <span>(건당)</span>
      </div>
      <span className="fcd-listitem-arrow" aria-hidden="true">
        <ArrowRightIcon size={18} />
      </span>
    </div>
  );
}

function ProductCard({
  product,
  stock,
  onClick,
}: {
  product: Product;
  stock: StockState | undefined;
  onClick?: () => void;
}) {
  const soldOut = isSoldOut(stock);
  const clickable = !!onClick && !soldOut;
  return (
    <div
      className={`fcd-card${clickable ? ' fcd-card--clickable' : ''}${soldOut ? ' fcd-card--soldout' : ''}`}
      onClick={clickable ? onClick : undefined}
    >
      <div className="fcd-card-top">
        <img className="fcd-card-logo" src={product.logo} alt={product.name} />
        <div className="fcd-card-titlewrap">
          <span className="fcd-card-name">{product.name}</span>
          <span className={`fcd-card-time${soldOut ? ' fcd-card-time--soldout' : ''}`}>
            {stockLabel(stock)}
          </span>
        </div>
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
          ₩ {product.price.toLocaleString('ko-KR')}
          <span>(건당)</span>
        </div>
        <span className="fcd-card-arrow" aria-hidden="true">
          <ArrowRightIcon size={18} />
        </span>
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
  const [viewMode, setViewMode] = useState<'grid' | 'list'>('grid');
  const [inquiryOpen, setInquiryOpen] = useState(false);

  // 사용 가능 포인트 — 실 API 연동
  const [pointBalance, setPointBalance] = useState<PlannerPointBalance | null>(null);
  // 최근 구매한 DB 상품 (가장 최근 DB_PURCHASE 1건) — 없으면 null
  const [recentDbPurchaseName, setRecentDbPurchaseName] = useState<string | null>(null);
  // 슬러그별 잔여 카운트 (전국 기준). undefined=로딩 전, null=로딩 중, number=확정, 'error'=API 실패
  const [stockCounts, setStockCounts] = useState<Record<string, StockState>>(() => {
    const init: Record<string, StockState> = {};
    ALL_SLUGS.forEach((s) => { init[s] = null; });
    return init;
  });
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => {
        const data = res.data;
        if (data && !Array.isArray(data)) setPointBalance(data);
      })
      .catch(() => setPointBalance(null));
    plannerApi.payment.getList({ purpose: 'DB_PURCHASE', page: 0, size: 1 })
      .then((res) => {
        const first = res.data.content?.[0];
        // "차금차금 DB 10건 (포인트 150,000P 전액 사용)" → "차금차금 DB"
        // 첫 " N건..." 또는 " (..." 이후 제거
        const raw = first?.orderName ?? null;
        const trimmed = raw
          ? raw.replace(/\s*\d+\s*건.*$/, '').replace(/\s*\(.*$/, '').trim()
          : null;
        setRecentDbPurchaseName(trimmed || raw);
      })
      .catch(() => setRecentDbPurchaseName(null));
    // 전국 잔여 카운트 — 12개 슬러그 병렬 호출
    ALL_SLUGS.forEach((slug) => {
      plannerApi.dbstore.stockCount({ productSlug: slug, regionGroup: 'ALL' })
        .then((res) => {
          const count = res.data?.count ?? 0;
          setStockCounts((prev) => ({ ...prev, [slug]: count }));
        })
        .catch(() => {
          setStockCounts((prev) => ({ ...prev, [slug]: 'error' }));
        });
    });
  }, []);
  const navigate = useNavigate();

  const goToDetail = (slug: string) => {
    if (PRODUCT_DETAILS[slug]) {
      navigate(`/planner/db-store/product/${slug}`);
    }
  };

  return (
    <div className="fcd">
      <InquiryModal open={inquiryOpen} onClose={() => setInquiryOpen(false)} />

      <PlannerTopBar
        breadcrumb={[
          { label: 'DB 스토어' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcd-scroll">
        <div className="fcd-pageheader-wrap">
          <PlannerPageHeader
            title="프리미엄 마켓 플레이스"
            subtitle="지난 24시간 내 검증된 고효율 가망 고객을 확보하세요. 타겟팅된 DB 패키지로 전환율을 높일 수 있습니다."
            rightAction={
              <button className="fcd-charge-btn" onClick={() => navigate('/planner/point-charge')}>
                <img className="fcd-charge-btn-icon" src="/dbstore/credit.svg" alt="" />
                충전하기
              </button>
            }
          />
        </div>

        <div className="fcd-infobar">
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">사용 가능 포인트</span>
              <span className="fcd-infocard-val">
                {pointBalance?.balance != null ? pointBalance.balance.toLocaleString() : '0'} P
              </span>
            </div>
            <img className="fcd-infocard-img" src="/dashboard/stat-revenue.png" alt="" />
          </div>
          <div className="fcd-infocard">
            <div className="fcd-infocard-text">
              <span className="fcd-infocard-label">최근 구매한 상품</span>
              <span className="fcd-infocard-val">{recentDbPurchaseName ?? '-'}</span>
            </div>
            <img className="fcd-infocard-img" src="/dbstore/back_clock.png" alt="" />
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
              stock={stockCounts[f.slug]}
              onClick={() => goToDetail(f.slug)}
            />
          ))}
        </div>

        <div className="fcd-section-divider" />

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
                      {activeCat === idx && <CheckIcon size={14} />}
                    </span>
                    <span className="fcd-filter-label">{cat.label}</span>
                    <span className="fcd-filter-count">{cat.count}</span>
                  </button>
                ))}
              </div>
            </div>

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

            {viewMode === 'grid' ? (
              <div className="fcd-product-grid">
                {PRODUCTS.map((p) => (
                  <ProductCard
                    key={p.id}
                    product={p}
                    stock={stockCounts[p.slug]}
                    onClick={() => goToDetail(p.slug)}
                  />
                ))}
              </div>
            ) : (
              <div className="fcd-product-list">
                {PRODUCTS.map((p) => (
                  <ProductListItem
                    key={p.id}
                    product={p}
                    stock={stockCounts[p.slug]}
                    onClick={() => goToDetail(p.slug)}
                  />
                ))}
              </div>
            )}
          </div>
        </div>
      </div>

      <button className="fcd-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>
    </div>
  );
}
