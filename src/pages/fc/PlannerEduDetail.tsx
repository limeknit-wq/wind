import { useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';

/* ── Types ── */
type DetailTab = '강의 소개' | '강의 목차' | '추천 대상' | '수강자 후기' | '취소 · 환불 정책';

interface CurriculumItem {
  id: number;
  title: string;
  duration: string;
  preview?: boolean;
  expanded?: boolean;
  description?: string;
}

interface Review {
  id: number;
  author: string;
  date: string;
  rating: number;
  content: string;
  likes: number;
  expanded?: boolean;
}

interface SimilarCourse {
  id: number;
  img: string;
  title: string;
  instructor: string;
  level: string;
  price: string;
}

/* ── Static Data ── */
const TABS: DetailTab[] = ['강의 소개', '강의 목차', '추천 대상', '수강자 후기', '취소 · 환불 정책'];

const CURRICULUM: CurriculumItem[] = [
  { id: 1, title: '1강. 2024 실손 지각변동', duration: '05:24', preview: true },
  { id: 2, title: '2강. 4세대 약관 완벽 해부', duration: '25:32', description: '급여/비급여 분리, 자기부담금 체계, 재가입 주기를 분석합니다.' },
  { id: 3, title: '3강. 비급여 차등제 심층 탐구', duration: '12:45' },
  { id: 4, title: '4강. 세대별 장단점 비교', duration: '36:12' },
  { id: 5, title: '5강. 마음을 움직이는 화법', duration: '35:16' },
  { id: 6, title: '6강. Q&A 및 실전 드릴', duration: '15:54' },
];

const REVIEWS: Review[] = [
  { id: 1, author: '이OO', date: '2025.12.24', rating: 5, content: '막연하게 \'싸니까 좋다\'고만 해왔는데, 이번 강의를 통해 비급여 차등제의 구조와 고객별 유리한 지점을 수치로 설명할 수 있게 되었습니다. 교육 ...', likes: 8 },
  { id: 2, author: '김OO', date: '2025.07.13', rating: 4, content: '할증된다는 말에 거부감을 느끼는 고객들에게 어떻게 접근해야 할지 막막했는데, 강사님이 알려주신 \'보험료 저축형 화법\'이 신의 한 수였습니다. 자신감이 생겼어요.', likes: 12 },
  { id: 3, author: '박OO', date: '2025.04.07', rating: 5, content: '팀원들 교육 자료 만들기가 막막했는데, 강의에서 제공된 비교 표와 시나리오 덕분에 지점 조례 시간이 풍성해졌습니다. 실무자라면 필독 강의입니다.', likes: 0 },
  { id: 4, author: '최OO', date: '2025.01.13', rating: 5, content: '최근 도수치료나 영양제 비급여 항목 때문에 보상 분쟁이 많아 고민이었는데, 개정 약관의 정확한 가이드라인을 배우고 나니 고객에게 확실한 보상 기준을 안내할 수 있게 되었습니다. 단순히 상품을 파는 사람이 아니라 \'전문가\'라는 인상을 심어주기에 충분한 강의였습니다.', likes: 0, expanded: true },
  { id: 5, author: '정OO', date: '2024.12.05', rating: 3, content: '기존 1, 2세대 유지가 무조건 답이라고 생각하던 고정관념이 깨졌습니다. 연령대별 보험료 시뮬레이션과 갱신 폭을 비교해주는 파트를 통해, 고객에게 왜 지금이 전환의 적기인지 논리적으로 설득하는 법을 배웠습니다.', likes: 0 },
  { id: 6, author: '신OO', date: '2024.08.01', rating: 5, content: '개정 소식을 들을 때마다 약관이 어려워서 회피하곤 했는데, 3D 구조도와 쉬운 비유로 설명해주셔서 머릿속에 쏙쏙 들어왔습니다.', likes: 0 },
];

const SIMILAR_COURSES: SimilarCourse[] = [
  { id: 8, img: '/education/edu_my_2.png', title: 'DB 효율 200% 높이는 컨택 노하우', instructor: '박데이터 팀장', level: '입문', price: '무료' },
  { id: 4, img: '/education/edu_pop_4.png', title: 'SNS를 활용한 보험 마케팅 전략', instructor: '박데이터 팀장', level: '입문', price: '145,000원' },
  { id: 3, img: '/education/edu_pop_3.png', title: '거절 처리를 위한 마인드셋 & 화법', instructor: '박데이터 팀장', level: '입문', price: '145,000원' },
  { id: 7, img: '/education/edu_my_3.png', title: '고객의 마음을 여는 스토리텔링 화법', instructor: '박데이터 팀장', level: '입문', price: '24,500원' },
];

const RECOMMEND_TARGETS = [
  '4세대 전환 실적을 높이고 전문성을 확보하고 싶은 분',
  '팀원들에게 정확한 개정 지침을 교육해야 하는 관리자',
  '개정 약관에 따른 보상 범위 변화를 정확히 숙지해야 하는 실무자',
  '고객의 보험료 인상 문의에 대해 논리적으로 대응하고 싶은 분',
];

const COURSE_INFO = [
  { label: '강사명', value: '이영업' },
  { label: '강의 차수', value: '총 6강' },
  { label: '강의 시간', value: '2시간 49분' },
  { label: '수강기한', value: '무제한' },
  { label: '난이도', value: '입문' },
  { label: '강의 게시일', value: '2024.02.16' },
];

const FEATURES = [
  { key: '최신성', text: '2024년 7월부터 본격 적용되는 비급여 차등제 등 최신 업데이트 반영' },
  { key: '실전 중심', text: '복잡한 약관을 고객용 언어로 번역한 \'1분 핵심 요약\' 제공' },
  { key: '거절 처리', text: '4세대 전환을 망설이는 고객을 위한 \'데이터 기반 설득 로직\' 탑재' },
  { key: '비교 분석', text: '1세대부터 4세대까지 한눈에 들어오는 비교 표 및 핵심 차이점 정리' },
];

/* ── SVG Icons ── */
function StarIcon({ filled }: { filled: boolean }) {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill={filled ? '#ffcd45' : 'rgba(143,143,143,0.5)'} stroke="none">
      <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
    </svg>
  );
}

function StarIconLg({ filled }: { filled: boolean }) {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" fill={filled ? '#ffcd45' : 'rgba(143,143,143,0.5)'} stroke="none">
      <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
    </svg>
  );
}

function ThumbUpIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
      <path d="M1 21h4V9H1v12zm22-11c0-1.1-.9-2-2-2h-6.31l.95-4.57.03-.32c0-.41-.17-.79-.44-1.06L14.17 1 7.59 7.59C7.22 7.95 7 8.45 7 9v10c0 1.1.9 2 2 2h9c.83 0 1.54-.5 1.84-1.22l3.02-7.05c.09-.23.14-.47.14-.73v-2z" />
    </svg>
  );
}

function ChevronDownIcon({ size = 16 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="currentColor">
      <path d="M7.41 8.59L12 13.17l4.59-4.58L18 10l-6 6-6-6 1.41-1.41z" />
    </svg>
  );
}

function ChevronUpIcon({ size = 16 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="currentColor">
      <path d="M7.41 15.41L12 10.83l4.59 4.58L18 14l-6-6-6 6 1.41 1.41z" />
    </svg>
  );
}

function ChevronLeftIcon() {
  return (
    <svg width="6" height="10" viewBox="0 0 8 13" fill="currentColor">
      <path d="M7.41 1.41L6 0 0 6.5 6 13l1.41-1.41L2.83 6.5l4.58-5.09z" />
    </svg>
  );
}

function ChevronRightIcon() {
  return (
    <svg width="6" height="10" viewBox="0 0 8 13" fill="currentColor">
      <path d="M.59 11.59L2 13l6-6.5L2 0 .59 1.41 5.17 6.5.59 11.59z" />
    </svg>
  );
}

function PlayCircleIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
      <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 14.5v-9l6 4.5-6 4.5z" />
    </svg>
  );
}

function ShareIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
      <path d="M18 16.08c-.76 0-1.44.3-1.96.77L8.91 12.7c.05-.23.09-.46.09-.7s-.04-.47-.09-.7l7.05-4.11c.54.5 1.25.81 2.04.81 1.66 0 3-1.34 3-3s-1.34-3-3-3-3 1.34-3 3c0 .24.04.47.09.7L8.04 9.81C7.5 9.31 6.79 9 6 9c-1.66 0-3 1.34-3 3s1.34 3 3 3c.79 0 1.5-.31 2.04-.81l7.12 4.16c-.05.21-.08.43-.08.65 0 1.61 1.31 2.92 2.92 2.92 1.61 0 2.92-1.31 2.92-2.92s-1.31-2.92-2.92-2.92z" />
    </svg>
  );
}

function HeartIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
      <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" />
    </svg>
  );
}

function ShieldIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
      <path d="M12 1L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-4z" />
    </svg>
  );
}

function ClockIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
      <path d="M11.99 2C6.47 2 2 6.48 2 12s4.47 10 9.99 10C17.52 22 22 17.52 22 12S17.52 2 11.99 2zM12 20c-4.42 0-8-3.58-8-8s3.58-8 8-8 8 3.58 8 8-3.58 8-8 8zm.5-13H11v6l5.25 3.15.75-1.23-4.5-2.67V7z" />
    </svg>
  );
}

function CheckSquareIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
      <path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-9 14l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z" />
    </svg>
  );
}

function BuildingIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
      <path d="M12 7V3H2v18h20V7H12zM6 19H4v-2h2v2zm0-4H4v-2h2v2zm0-4H4V9h2v2zm0-4H4V5h2v2zm4 12H8v-2h2v2zm0-4H8v-2h2v2zm0-4H8V9h2v2zm0-4H8V5h2v2zm10 12h-8v-2h2v-2h-2v-2h2v-2h-2V9h8v10zm-2-8h-2v2h2v-2zm0 4h-2v2h2v-2z" />
    </svg>
  );
}

/* ── Main Component ── */
export default function PlannerEduDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [tab, setTab] = useState<DetailTab>('강의 소개');
  const [expandedItems, setExpandedItems] = useState<Set<number>>(new Set([2]));
  const [ticketType, setTicketType] = useState<'individual' | 'group'>('individual');
  const [couponCode, setCouponCode] = useState('');
  const [couponApplied, setCouponApplied] = useState(false);

  void id;

  const toggleCurriculum = (itemId: number) => {
    setExpandedItems((prev) => {
      const next = new Set(prev);
      if (next.has(itemId)) next.delete(itemId);
      else next.add(itemId);
      return next;
    });
  };

  return (
    <div className="fced-page">
      <div className="fced-layout">
        {/* ── Left Content ── */}
        <div className="fced-main">

          {/* Hero Section */}
          <div className="fced-hero">
            <div className="fced-hero-tags">
              <span className="fced-tag fced-tag--best">BEST</span>
              <span className="fced-tag fced-tag--new">NEW</span>
            </div>
            <h1 className="fced-hero-title">2024년 실손보험 개정 약관 완벽 분석</h1>
            <p className="fced-hero-desc">변경된 4세대 실손보험의 핵심 내용과 고객 대응 화법 가이드를 제공합니다.</p>
            <div className="fced-hero-meta">
              <div className="fced-hero-meta-item">
                <ShieldIcon />
                <span>이영업 강사</span>
              </div>
              <div className="fced-hero-meta-item">
                <ClockIcon />
                <span>총 12강 (5시간)</span>
              </div>
            </div>
          </div>

          {/* Tab Navigation */}
          <div className="fced-tabs">
            {TABS.map((t) => (
              <button
                key={t}
                className={`fced-tab${tab === t ? ' fced-tab--active' : ''}`}
                onClick={() => setTab(t)}
              >
                {t}
                {t === '수강자 후기' && <span className="fced-tab-badge">24</span>}
              </button>
            ))}
          </div>

          {/* ── Tab: 강의 소개 ── */}
          {tab === '강의 소개' && (
            <div className="fced-section">
              <h2 className="fced-section-title">강의 특징 및 소개</h2>

              {/* Quote card */}
              <div className="fced-quote-card">
                <p className="fced-quote-text">&ldquo;바뀐 규정을 모르면 고객의 신뢰도 잃습니다.&rdquo;</p>
              </div>

              {/* Description */}
              <div className="fced-desc-block">
                <p className="fced-desc-note">
                  * 본 과정은 2024년 새롭게 시행되는 실손보험 개정 사항과 비급여 관리 강화 방안을 완벽하게 해부합니다.
                </p>
                <p className="fced-desc-highlight">
                  단순히 이론 전달에 그치지 않고, 고객이 가장 궁금해하는<br />
                  &lsquo;보험료 할증/할인 제도&rsquo;와 &lsquo;전환 실손의 유리함&rsquo;을<br />
                  설득력 있게 전달하는 실전 화법에 집중합니다.
                </p>
              </div>

              {/* Feature card */}
              <div className="fced-feature-card">
                <h3 className="fced-feature-title">🎯 이 강의, 당신을 위해 만들어졌습니다!</h3>
                <ul className="fced-feature-list">
                  {FEATURES.map((f) => (
                    <li key={f.key} className="fced-feature-item">
                      <span className="fced-feature-key">{f.key}:</span> {f.text}
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          )}

          {/* ── Tab: 강의 목차 ── */}
          {tab === '강의 목차' && (
            <div className="fced-section">
              <div className="fced-curriculum-header">
                <h2 className="fced-section-title">강의 목차</h2>
                <span className="fced-curriculum-count">전체 {CURRICULUM.length}강</span>
              </div>

              <div className="fced-curriculum">
                {CURRICULUM.map((item) => (
                  <div key={item.id} className="fced-curr-wrap">
                    <div
                      className={`fced-curr-item${expandedItems.has(item.id) ? ' fced-curr-item--open' : ''}${item.preview ? ' fced-curr-item--preview' : ''}`}
                      onClick={() => toggleCurriculum(item.id)}
                    >
                      <span className="fced-curr-toggle">
                        {expandedItems.has(item.id) ? <ChevronUpIcon size={14} /> : <ChevronDownIcon size={14} />}
                      </span>
                      <span className="fced-curr-title">{item.title}</span>
                      {item.preview && <span className="fced-curr-preview-tag">미리보기</span>}
                      <span className="fced-curr-dur">{item.duration}</span>
                    </div>
                    {expandedItems.has(item.id) && item.description && (
                      <div className="fced-curr-desc">
                        {item.description}
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* ── Tab: 추천 대상 ── */}
          {tab === '추천 대상' && (
            <div className="fced-section">
              <h2 className="fced-section-title">이런 분들께 추천합니다</h2>
              <div className="fced-target-card">
                {RECOMMEND_TARGETS.map((text, i) => (
                  <div key={i} className="fced-target-item">
                    <span className="fced-target-icon"><CheckSquareIcon /></span>
                    <span className="fced-target-text">{text}</span>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* ── Tab: 수강자 후기 ── */}
          {tab === '수강자 후기' && (
            <div className="fced-section">
              <h2 className="fced-section-title">수강자 후기</h2>

              {/* Rating summary */}
              <div className="fced-rating-card">
                <div className="fced-rating-left">
                  <StarIconLg filled />
                  <span className="fced-rating-score">4.8</span>
                  <span className="fced-rating-dot" />
                  <span className="fced-rating-total">전체 24개</span>
                </div>
                <div className="fced-rating-sort">
                  <span>추천순</span>
                  <ChevronDownIcon size={14} />
                </div>
              </div>

              {/* Review grid */}
              <div className="fced-review-grid">
                {REVIEWS.map((r) => (
                  <div key={r.id} className="fced-review-card">
                    <div className="fced-review-stars-row">
                      <div className="fced-review-stars">
                        {Array.from({ length: 5 }, (_, i) => (
                          <StarIcon key={i} filled={i < r.rating} />
                        ))}
                      </div>
                      <span className="fced-review-rating-num">{r.rating}</span>
                    </div>
                    <div className="fced-review-author-row">
                      <span className="fced-review-author">{r.author}</span>
                      <span className="fced-review-date">{r.date}</span>
                    </div>
                    <p className="fced-review-text">{r.content}</p>
                    {r.expanded && (
                      <button className="fced-review-collapse">
                        접기 <ChevronUpIcon size={14} />
                      </button>
                    )}
                    {!r.expanded && r.content.length > 80 && (
                      <button className="fced-review-more">
                        더보기 <ChevronDownIcon size={14} />
                      </button>
                    )}
                    <div className="fced-review-like">
                      <ThumbUpIcon />
                      <span>{r.likes}</span>
                    </div>
                  </div>
                ))}
              </div>

              {/* Pagination */}
              <div className="fced-pagination">
                <button className="fced-page-btn fced-page-btn--nav"><ChevronLeftIcon /></button>
                {[1, 2, 3, 4, 5].map((p) => (
                  <button key={p} className={`fced-page-btn${p === 1 ? ' fced-page-btn--active' : ''}`}>
                    {p}
                  </button>
                ))}
                <button className="fced-page-btn fced-page-btn--nav"><ChevronRightIcon /></button>
              </div>
            </div>
          )}

          {/* ── Tab: 취소 · 환불 정책 ── */}
          {tab === '취소 · 환불 정책' && (
            <div className="fced-section">
              <h2 className="fced-section-title">취소 · 환불 정책</h2>
              <div className="fced-policy-card">
                <div className="fced-policy-item">
                  <h4 className="fced-policy-label">수강 시작 전</h4>
                  <p className="fced-policy-text">결제일로부터 7일 이내 전액 환불 가능</p>
                </div>
                <div className="fced-policy-item">
                  <h4 className="fced-policy-label">수강 시작 후</h4>
                  <p className="fced-policy-text">진도율 10% 미만 시 전액 환불, 10% 이상 시 잔여 기간 일할 계산하여 환불</p>
                </div>
                <div className="fced-policy-item">
                  <h4 className="fced-policy-label">환불 불가</h4>
                  <p className="fced-policy-text">수강 완료 또는 수강기한 만료 시 환불 불가</p>
                </div>
              </div>
            </div>
          )}
        </div>

        {/* ── Right Sidebar ── */}
        <div className="fced-sidebar">
          {/* Price card */}
          <div className="fced-price-card">
            <div className="fced-price-row">
              <div className="fced-price-original">
                <span className="fced-discount">22%</span>
                <span className="fced-original-price">99,000 원</span>
              </div>
              <div className="fced-price-current">
                <span className="fced-current-amount">77,000</span>
                <span className="fced-current-unit">원</span>
              </div>
            </div>

            {/* 수강권 유형 선택 */}
            <div className="fced-coupon-section">
              <div className="fced-coupon-type">
                <button
                  className={`fced-coupon-type-btn${ticketType === 'individual' ? ' active' : ''}`}
                  onClick={() => setTicketType('individual')}
                >
                  개인
                </button>
                <button
                  className={`fced-coupon-type-btn${ticketType === 'group' ? ' active' : ''}`}
                  onClick={() => setTicketType('group')}
                >
                  단체
                </button>
              </div>
              <div className="fced-coupon-input-row">
                <input
                  className="fced-coupon-input"
                  type="text"
                  placeholder="쿠폰 코드 입력"
                  value={couponCode}
                  onChange={(e) => setCouponCode(e.target.value)}
                />
                <button
                  className="fced-coupon-apply"
                  onClick={() => { if (couponCode.trim()) setCouponApplied(true); }}
                >
                  적용
                </button>
              </div>
              {couponApplied && (
                <div className="fced-coupon-applied">
                  <span className="material-symbols-rounded" style={{ fontSize: 14, color: 'var(--color-success)' }}>check_circle</span>
                  <span>쿠폰이 적용되었습니다. (10% 할인)</span>
                </div>
              )}
            </div>

            <div className="fced-purchase-btns">
              <button className="fced-btn-buy" onClick={() => navigate('/planner/cart')}>바로 구매하기</button>
              <button className="fced-btn-cart">장바구니 담기</button>
            </div>

            <div className="fced-divider" />

            <div className="fced-action-btns">
              <button className="fced-action-btn fced-action-btn--preview">
                <PlayCircleIcon />
                <span>강의 미리보기</span>
              </button>
              <button className="fced-action-btn fced-action-btn--icon">
                <ShareIcon />
              </button>
              <button className="fced-action-btn fced-action-btn--icon">
                <HeartIcon />
              </button>
            </div>

            <div className="fced-divider" />

            <div className="fced-info-table">
              {COURSE_INFO.map((item) => (
                <div key={item.label} className="fced-info-row">
                  <span className="fced-info-label">{item.label}</span>
                  <span className="fced-info-value">{item.value}</span>
                </div>
              ))}
            </div>
          </div>

          {/* Enterprise inquiry */}
          <div className="fced-enterprise">
            <div className="fced-enterprise-icon">
              <BuildingIcon />
            </div>
            <div className="fced-enterprise-content">
              <h4 className="fced-enterprise-title">기업 교육 / 단체 문의</h4>
              <p className="fced-enterprise-desc">500건 이상 구매 시 기업 할인율이 적용됩니다.</p>
              <button className="fced-enterprise-cta">영업팀 상담하기 →</button>
            </div>
          </div>
        </div>
      </div>

      {/* ── 비슷한 강의 (full width) ── */}
      <div className="fced-similar">
        <div className="fced-similar-header">
          <div className="fced-similar-title-area">
            <h2 className="fced-similar-title">비슷한 강의</h2>
            <p className="fced-similar-subtitle">같은 분야의 다른 강의를 만나보세요!</p>
          </div>
          <div className="fced-similar-nav">
            <button className="fced-similar-arrow"><ChevronLeftIcon /></button>
            <button className="fced-similar-arrow"><ChevronRightIcon /></button>
          </div>
        </div>
        <div className="fced-similar-scroll">
          {SIMILAR_COURSES.map((c) => (
            <div key={c.id} className="fced-similar-card" onClick={() => navigate(`/planner/education/${c.id}`)}>
              <div className="fced-similar-thumb">
                <img src={c.img} alt={c.title} />
              </div>
              <div className="fced-similar-body">
                <h3 className="fced-similar-card-title">{c.title}</h3>
                <div className="fced-similar-meta">
                  <span>{c.instructor}</span>
                  <span className="fced-similar-sep">|</span>
                  <span>{c.level}</span>
                </div>
                <span className="fced-similar-price">{c.price}</span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
