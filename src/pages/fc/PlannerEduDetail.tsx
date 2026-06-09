import { useEffect, useMemo, useRef, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import {
  ChevronLeftIcon,
  ChevronRightIcon,
  ClockIcon,
  ShieldIcon,
} from '../../components/shared/icons';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';
import type { PlannerEducationProductDetail } from '../../types';

/* ── Types ── */
type DetailTab = '강의 소개' | '강의 목차' | '추천 대상' | '수강자 후기' | '취소 · 환불 정책';

interface Review {
  id: number;
  author: string;
  date: string;
  rating: number;
  content: string;
}

const TABS: DetailTab[] = ['강의 소개', '강의 목차', '추천 대상', '수강자 후기', '취소 · 환불 정책'];

const REVIEW_AVERAGE = 4.8;
const REVIEW_COUNT = 24;
const REVIEW_PAGE_SIZE = 6;

/* 리뷰는 백엔드 미구현 — mock 유지. 운영 전에 실 데이터로 교체. */
const REVIEWS: Review[] = [
  { id: 1, author: '이OO', date: '2025.12.24', rating: 5, content: '막연하게 \'싸니까 좋다\'고만 해왔는데, 이번 강의를 통해 비급여 차등제의 구조와 고객별 유리한 지점을 수치로 설명할 수 있게 되었습니다. 교육 ...' },
  { id: 2, author: '김OO', date: '2025.07.13', rating: 4, content: '할증된다는 말에 거부감을 느끼는 고객들에게 어떻게 접근해야 할지 막막했는데, 강사님이 알려주신 \'보험료 저축형 화법\'이 신의 한 수였습니다. 자신감이 생겼어요.' },
  { id: 3, author: '박OO', date: '2025.04.07', rating: 5, content: '팀원들 교육 자료 만들기가 막막했는데, 강의에서 제공된 비교 표와 시나리오 덕분에 지점 조례 시간이 풍성해졌습니다. 실무자라면 필독 강의입니다.' },
  { id: 4, author: '최OO', date: '2025.01.13', rating: 5, content: '최근 도수치료나 영양제 비급여 항목 때문에 보상 분쟁이 많아 고민이었는데, 개정 약관의 정확한 가이드라인을 배우고 나니 고객에게 확실한 보상 기준을 안내할 수 있게 되었습니다.' },
  { id: 5, author: '정OO', date: '2024.12.05', rating: 3, content: '기존 1, 2세대 유지가 무조건 답이라고 생각하던 고정관념이 깨졌습니다. 연령대별 보험료 시뮬레이션과 갱신 폭을 비교해주는 파트를 통해, 고객에게 왜 지금이 전환의 적기인지 논리적으로 설득하는 법을 배웠습니다.' },
  { id: 6, author: '신OO', date: '2024.08.01', rating: 5, content: '개정 소식을 들을 때마다 약관이 어려워서 회피하곤 했는데, 3D 구조도와 쉬운 비유로 설명해주셔서 머릿속에 쏙쏙 들어왔습니다.' },
];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

/** 총 시간(분) → "X시간 Y분" / "Y분" 표기. 0/null 은 '-'. */
function formatMinutes(min: number | null | undefined): string {
  if (min == null || min <= 0) return '-';
  const h = Math.floor(min / 60);
  const m = min % 60;
  if (h > 0 && m > 0) return `${h}시간 ${m}분`;
  if (h > 0) return `${h}시간`;
  return `${m}분`;
}

/** 게시일 ISO → "YYYY.MM.DD" (잘못된 입력은 그대로 통과). */
function formatPublishedAt(s: string | null | undefined): string {
  if (!s) return '-';
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(s);
  return m ? `${m[1]}.${m[2]}.${m[3]}` : s;
}

/**
 * features / recommendedFor 같은 multi-line 텍스트를 bullet list 로 파싱.
 * - "- xxx" / "* xxx" 행 분리, 빈 줄 무시.
 * - 강의특징은 "키: 값" 패턴이면 key/text 로 split (없으면 key=null).
 */
function parseBulletLines(raw: string | null | undefined): { key: string | null; text: string }[] {
  if (!raw) return [];
  return raw
    .split(/\r?\n/)
    .map((l) => l.trim().replace(/^[-*•]\s*/, ''))
    .filter(Boolean)
    .map((line) => {
      const idx = line.indexOf(':');
      if (idx > 0 && idx < 20) {
        return { key: line.slice(0, idx).trim(), text: line.slice(idx + 1).trim() };
      }
      return { key: null, text: line };
    });
}

/* ── Main Component ── */
export default function PlannerEduDetail() {
  const { id } = useParams<{ id: string }>();
  const productId = id ? Number(id) : null;
  const navigate = useNavigate();
  const { user } = useAuth();
  const [activeTab, setActiveTab] = useState<DetailTab>('강의 소개');
  const [reviewPage, setReviewPage] = useState(1);

  const [detail, setDetail] = useState<PlannerEducationProductDetail | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  /** 이미 구매한 강의면 purchaseId. 아니면 null. (구매 여부 판단 + Player 이동용) */
  const [ownedPurchaseId, setOwnedPurchaseId] = useState<number | null>(null);
  const isOwned = ownedPurchaseId !== null;

  // 강의 상세 로드
  useEffect(() => {
    if (!productId) {
      setLoadError('강의 ID 가 없습니다.');
      return;
    }
    setLoadError(null);
    plannerApi.education.get(productId)
      .then((res) => setDetail(res.data))
      .catch((e) => setLoadError(e instanceof Error ? e.message : '강의 정보를 불러오지 못했습니다.'));
  }, [productId]);

  // 내 구매 목록에서 본 강의 라이센스 조회
  useEffect(() => {
    if (!productId) return;
    plannerApi.education.myPurchases()
      .then((res) => {
        const owned = res.data.find((p) => p.educationProductId === productId);
        setOwnedPurchaseId(owned ? owned.id : null);
      })
      .catch(() => setOwnedPurchaseId(null));
  }, [productId]);

  const features = useMemo(() => parseBulletLines(detail?.features), [detail?.features]);
  const recommendTargets = useMemo(() => parseBulletLines(detail?.recommendedFor), [detail?.recommendedFor]);

  // 최종 결제 단가: 할인가 ?? 정가
  const unitPrice = detail
    ? (detail.discountPrice ?? detail.originalPrice ?? 0)
    : 0;

  const reviewTotalPages = useMemo(
    () => Math.max(1, Math.ceil(REVIEW_COUNT / REVIEW_PAGE_SIZE)),
    [],
  );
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

  // 결제 관련
  const [widgetReady, setWidgetReady] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [payError, setPayError] = useState<string | null>(null);
  const [pointBalance, setPointBalance] = useState<number>(0);
  const [pointsToUse, setPointsToUse] = useState<number>(0);
  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);
  const customerKey = user?.noEmp ?? ANONYMOUS;

  // ── 스크롤 / 탭 동기화 (DB 스토어와 동일 패턴) ──
  const scrollRef = useRef<HTMLDivElement | null>(null);
  const tabsRef = useRef<HTMLDivElement | null>(null);
  const sectionRefs = useRef<Record<DetailTab, HTMLElement | null>>({
    '강의 소개': null,
    '강의 목차': null,
    '추천 대상': null,
    '수강자 후기': null,
    '취소 · 환불 정책': null,
  });
  const isScrollingByClickRef = useRef(false);

  const scrollToTab = (t: DetailTab) => {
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
      let current: DetailTab = TABS[0];
      for (const name of TABS) {
        const el = sectionRefs.current[name];
        if (!el) continue;
        if (el.offsetTop <= triggerLine) current = name;
      }
      setActiveTab((prev) => (prev === current ? prev : current));
    };
    wrap.addEventListener('scroll', onScroll, { passive: true });
    return () => wrap.removeEventListener('scroll', onScroll);
  }, []);

  // ── 결제 관련 계산 ──
  const total = unitPrice;
  const maxUsablePoints = useMemo(() => Math.min(pointBalance, total), [pointBalance, total]);
  const paymentAmount = useMemo(() => Math.max(0, total - pointsToUse), [total, pointsToUse]);
  const tossTooSmall = paymentAmount > 0 && paymentAmount < 100;

  // 포인트 잔액 조회
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => setPointBalance(res.data.balance ?? 0))
      .catch(() => setPointBalance(0));
  }, []);

  useEffect(() => {
    if (pointsToUse > maxUsablePoints) setPointsToUse(maxUsablePoints);
  }, [maxUsablePoints, pointsToUse]);

  // 토스 위젯 마운트 (user + detail 로딩 후 1회). 이미 구매한 강의는 마운트 안 함.
  useEffect(() => {
    if (!user || !detail || total <= 0 || isOwned) return;
    let cancelled = false;
    (async () => {
      try {
        const widgets = await mountPaymentWidgets({
          customerKey,
          amount: paymentAmount >= 100 ? paymentAmount : total,
          paymentMethodSelector: '#fced-payment-method',
          agreementSelector: '#fced-agreement',
        });
        if (cancelled) return;
        widgetsRef.current = widgets;
        setWidgetReady(true);
      } catch (e) {
        const message = e instanceof Error ? e.message : '결제 모듈 로드 실패';
        if (!cancelled) setPayError(message);
      }
    })();
    return () => { cancelled = true; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user?.noEmp, detail?.id, isOwned]);

  useEffect(() => {
    if (!widgetReady || !widgetsRef.current) return;
    if (paymentAmount < 100) return;
    widgetsRef.current.setAmount({ currency: 'KRW', value: paymentAmount }).catch(() => {});
  }, [paymentAmount, widgetReady]);

  const handlePay = async () => {
    if (!detail) return;
    if (!widgetsRef.current && paymentAmount > 0) {
      setPayError('결제 위젯이 아직 준비되지 않았습니다.');
      return;
    }
    const orderName = pointsToUse > 0
      ? `${detail.title} (포인트 ${pointsToUse.toLocaleString()}P 사용)`
      : detail.title;

    // 100% 포인트 결제 — 토스 우회
    if (paymentAmount === 0 && pointsToUse > 0) {
      setPayError(null);
      setSubmitting(true);
      try {
        const res = await plannerApi.payment.payPointOnly({
          purpose: 'EDU_PURCHASE',
          totalPoints: pointsToUse,
          orderName,
          quantity: 1,
          educationProductId: detail.id,
        });
        navigate(`/planner/payment-complete?orderId=${encodeURIComponent(res.data.orderId)}`);
      } catch (e) {
        const message = e instanceof Error ? e.message : '결제 요청 실패';
        setPayError(message);
        setSubmitting(false);
      }
      return;
    }
    if (paymentAmount < 100) {
      setPayError('결제 금액이 100원 미만입니다. 포인트 사용 금액을 줄여주세요.');
      return;
    }
    setPayError(null);
    setSubmitting(true);
    try {
      const prep = await plannerApi.payment.prepare({
        purpose: 'EDU_PURCHASE',
        amount: paymentAmount,
        orderName,
        pointsToUse: pointsToUse > 0 ? pointsToUse : undefined,
        quantity: 1,
        educationProductId: detail.id,
      });
      try {
        await requestPayment(widgetsRef.current!, {
          orderId: prep.data.orderId,
          orderName: prep.data.orderName,
          successUrl: `${window.location.origin}/planner/payment-success`,
          failUrl: `${window.location.origin}/planner/payment-fail`,
          customerName: user?.name,
        });
      } catch (e) {
        plannerApi.payment.abandon(prep.data.orderId).catch(() => {});
        throw e;
      }
    } catch (e) {
      const message = e instanceof Error ? e.message : '결제 요청 실패';
      setPayError(message);
      setSubmitting(false);
    }
  };

  // ── 강의 정보 사이드 카드 (강사 없으면 행 자체 생략) ──
  const courseInfoRows = useMemo(() => {
    if (!detail) return [];
    const out: { label: string; value: string }[] = [];
    if (detail.instructor) out.push({ label: '강사명', value: detail.instructor });
    out.push({ label: '강의 차수', value: detail.totalLessons ? `총 ${detail.totalLessons}강` : '-' });
    out.push({ label: '강의 시간', value: formatMinutes(detail.totalMinutes) });
    out.push({ label: '수강기한', value: detail.accessDays && detail.accessDays > 0 ? `${detail.accessDays}일` : '무제한' });
    if (detail.level) out.push({ label: '난이도', value: detail.level });
    if (detail.publishedAt) out.push({ label: '강의 게시일', value: formatPublishedAt(detail.publishedAt) });
    return out;
  }, [detail]);

  if (loadError) {
    return (
      <div className="fced-page">
        <div className="fced-empty" style={{ padding: 40, textAlign: 'center', color: 'var(--color-danger)' }}>
          {loadError}
        </div>
      </div>
    );
  }
  if (!detail) {
    return (
      <div className="fced-page">
        <div className="fced-empty" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          강의 정보를 불러오는 중...
        </div>
      </div>
    );
  }

  const discountPercent = (detail.originalPrice && detail.discountPrice && detail.originalPrice > detail.discountPrice)
    ? Math.round(((detail.originalPrice - detail.discountPrice) / detail.originalPrice) * 100)
    : null;
  const showOriginal = discountPercent !== null;

  return (
    <div className="fced-page">
      <div className="fced-layout" ref={scrollRef}>
        {/* ── Left Content ── */}
        <div className="fced-main">

          {/* 상세 최상단 배너 (배너지정여부 = 'T' 이고 url 이 있을 때만 노출) */}
          {detail.bannerVisible === 'T' && detail.bannerUrl && (
            <div className="fced-top-banner">
              <img src={detail.bannerUrl} alt={detail.title} className="fced-top-banner-img" />
            </div>
          )}

          {/* Hero Section */}
          <div className="fced-hero">
            {detail.tags && detail.tags.length > 0 && (
              <div className="fced-hero-tags">
                {detail.tags.map((t, i) => {
                  const k = t.trim().toLowerCase();
                  const type = k === 'best' ? 'best'
                    : k === 'new' ? 'new'
                    : k === 'premium' ? 'premium'
                    : k === 'live' ? 'live'
                    : 'special';
                  return <span key={i} className={`fced-tag fced-tag--${type}`}>{t}</span>;
                })}
              </div>
            )}
            <h1 className="fced-hero-title">{detail.title}</h1>
            {detail.summary && <p className="fced-hero-desc">{detail.summary}</p>}
            <div className="fced-hero-meta">
              {detail.instructor && (
                <div className="fced-hero-meta-item">
                  <ShieldIcon />
                  <span>{detail.instructor}</span>
                </div>
              )}
              {detail.totalLessons != null && (
                <div className="fced-hero-meta-item">
                  <ClockIcon />
                  <span>
                    총 {detail.totalLessons}강
                    {detail.totalMinutes ? ` (${formatMinutes(detail.totalMinutes)})` : ''}
                  </span>
                </div>
              )}
            </div>
          </div>

          {/* Tab Navigation — 스크롤 스파이 */}
          <div className="fced-tabs" ref={tabsRef}>
            {TABS.map((t) => (
              <button
                key={t}
                className={`fced-tab${activeTab === t ? ' fced-tab--active' : ''}`}
                onClick={() => scrollToTab(t)}
              >
                {t}
                {t === '수강자 후기' && <span className="fced-tab-badge">{REVIEW_COUNT}</span>}
              </button>
            ))}
          </div>

          {/* ── Section: 강의 소개 ── */}
          <section
            className="fced-section"
            ref={(el) => { sectionRefs.current['강의 소개'] = el; }}
          >
            <h2 className="fced-section-title">강의 특징 및 소개</h2>

            {detail.summary && (
              <div className="fced-quote-card">
                <p className="fced-quote-text">&ldquo;{detail.summary}&rdquo;</p>
              </div>
            )}

            {detail.description && (
              <div className="fced-desc-block">
                <p className="fced-desc-highlight" style={{ whiteSpace: 'pre-line' }}>
                  {detail.description}
                </p>
              </div>
            )}

            {features.length > 0 && (
              <div className="fced-feature-card">
                <h3 className="fced-feature-title">🎯 이 강의, 당신을 위해 만들어졌습니다!</h3>
                <ul className="fced-feature-list">
                  {features.map((f, i) => (
                    <li key={i} className="fced-feature-item">
                      {f.key && <span className="fced-feature-key">{f.key}:</span>} {f.text}
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </section>

          <hr className="fcdd-section-divider" />

          {/* ── Section: 강의 목차 ── */}
          <section
            className="fced-section"
            ref={(el) => { sectionRefs.current['강의 목차'] = el; }}
          >
            <div className="fced-curriculum-header">
              <h2 className="fced-section-title">강의 목차</h2>
              <span className="fced-curriculum-count">전체 {detail.lessons.length}강</span>
            </div>

            <div className="fced-curriculum">
              {detail.lessons.length === 0 ? (
                <div className="fced-empty" style={{ padding: 24, color: 'var(--text-muted)' }}>
                  등록된 강이 없습니다.
                </div>
              ) : (
                detail.lessons.map((lesson) => (
                  <div key={lesson.id} className="fced-curr-wrap">
                    <div className="fced-curr-item">
                      <span className="fced-curr-title">{lesson.sequence}강. {lesson.title}</span>
                      {lesson.preview && <span className="fced-curr-preview-tag">미리보기</span>}
                      <span className="fced-curr-dur">{lesson.duration}</span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </section>

          <hr className="fcdd-section-divider" />

          {/* ── Section: 추천 대상 ── */}
          <section
            className="fced-section"
            ref={(el) => { sectionRefs.current['추천 대상'] = el; }}
          >
            <h2 className="fced-section-title">이런 분들께 추천합니다</h2>
            <div className="fced-target-card">
              {recommendTargets.length === 0 ? (
                <div className="fced-target-item">
                  <span className="fced-target-text" style={{ color: 'var(--text-muted)' }}>
                    추천 대상 정보가 없습니다.
                  </span>
                </div>
              ) : (
                recommendTargets.map((t, i) => (
                  <div key={i} className="fced-target-item">
                    <img className="fced-target-icon" src="/education/choice_regular.svg" alt="" />
                    <span className="fced-target-text">{t.text}</span>
                  </div>
                ))
              )}
            </div>
          </section>

          <hr className="fcdd-section-divider fcdd-section-divider--reviews" />

          {/* ── Section: 수강자 후기 (백엔드 미구현 — mock) ── */}
          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['수강자 후기'] = el; }}
          >
            <h2 className="fcdd-section-title">수강자 후기</h2>
            <div className="fcdd-reviews-header">
              <div className="fcdd-reviews-rating">
                <img className="fcdd-reviews-star" src="/dbstore/star_ac.svg" alt="" />
                <span className="fcdd-reviews-avg">{REVIEW_AVERAGE.toFixed(1)}</span>
                <span className="fcdd-reviews-sep" aria-hidden="true" />
                <span className="fcdd-reviews-total">전체 {REVIEW_COUNT}개</span>
              </div>
              <button type="button" className="fcdd-reviews-sort">
                추천순
                <span className="material-symbols-rounded">expand_more</span>
              </button>
            </div>
            <div className="fcdd-reviews-grid">
              {REVIEWS.map((r, idx) => (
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

          <hr className="fcdd-section-divider" />

          {/* ── Section: 취소 · 환불 정책 ── */}
          <section
            className="fced-section"
            ref={(el) => { sectionRefs.current['취소 · 환불 정책'] = el; }}
          >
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
          </section>
        </div>

        {/* ── Right Sidebar ── */}
        <div className="fced-sidebar">
          {/* Price card */}
          <div className="fced-price-card">
            {isOwned ? (
              <div className="fced-price-row">
                <div className="fced-price-current">
                  <span className="fced-current-amount fced-current-amount--owned">학습중</span>
                </div>
              </div>
            ) : (
              <div className="fced-price-row">
                {showOriginal && detail.originalPrice != null && (
                  <div className="fced-price-original">
                    <span className="fced-discount">{discountPercent}%</span>
                    <span className="fced-original-price">{formatPrice(detail.originalPrice)} 원</span>
                  </div>
                )}
                <div className="fced-price-current">
                  <span className="fced-current-amount">{unitPrice === 0 ? '무료' : formatPrice(unitPrice)}</span>
                  {unitPrice !== 0 && <span className="fced-current-unit">원</span>}
                </div>
              </div>
            )}

            <div className="fced-divider" />

            <div className="fced-info-table">
              {courseInfoRows.map((item) => (
                <div key={item.label} className="fced-info-row">
                  <span className="fced-info-label">{item.label}</span>
                  <span className="fced-info-value">{item.value}</span>
                </div>
              ))}
            </div>

            {!isOwned && (
              <>
                <div className="fced-divider" />

                {/* 포인트 사용 — DB 상세 패턴 */}
                <div className="fcdd-field">
                  <label className="fcdd-field-label">
                    포인트 사용
                    <span className="fcdd-point-balance">(보유 {formatPrice(pointBalance)}P)</span>
                  </label>
                  <div className="fcdd-point-input-row">
                    <input
                      type="text"
                      inputMode="numeric"
                      className="fcdd-point-input"
                      placeholder="0"
                      value={pointsToUse ? pointsToUse.toLocaleString() : ''}
                      onChange={(e) => {
                        const v = parseInt(e.target.value.replace(/[^0-9]/g, ''), 10);
                        const next = Number.isFinite(v) ? v : 0;
                        setPointsToUse(Math.min(next, maxUsablePoints));
                      }}
                      disabled={maxUsablePoints === 0}
                    />
                    <span className="fcdd-point-unit">P</span>
                    <button
                      type="button"
                      className="fcdd-point-max-btn"
                      onClick={() => setPointsToUse(maxUsablePoints)}
                      disabled={maxUsablePoints === 0}
                    >
                      전액 사용
                    </button>
                  </div>
                </div>

                <div className="fcdd-total-row fcdd-total-row--final">
                  <span className="fcdd-total-label">최종 결제 금액</span>
                  <span className="fcdd-total-val">{formatPrice(paymentAmount)} 원</span>
                </div>
                {tossTooSmall && (
                  <div className="fcdd-min-note" style={{ color: 'var(--text-danger, #e57373)' }}>
                    * 토스 결제 최소 금액은 100원입니다. 포인트 사용 금액을 줄여주세요.
                  </div>
                )}
              </>
            )}

          </div>

          {/* 결제 방법 — Toss 위젯 mount. 구매한 강의는 안 뜸. */}
          {!isOwned && total > 0 && (
            <div className="fcpc-payment-card">
              <h3 className="fcpc-payment-title">결제 방법</h3>
              <div id="fced-payment-method" />
              <div id="fced-agreement" />
            </div>
          )}

          {!isOwned && payError && (
            <p style={{ color: 'var(--text-danger, #e57373)', fontSize: 13, marginTop: -8 }}>
              {payError}
            </p>
          )}

          {isOwned ? (
            <button
              className="fcdd-buy-btn"
              onClick={() => navigate(`/planner/education/${productId}/play?purchaseId=${ownedPurchaseId}`)}
            >
              학습하러 가기
            </button>
          ) : (
            <button
              className="fcdd-buy-btn"
              onClick={handlePay}
              disabled={submitting || (paymentAmount > 0 && paymentAmount < 100) || (paymentAmount > 0 && !widgetReady)}
            >
              {submitting ? '결제 진행 중...' : (paymentAmount === 0 && pointsToUse > 0) ? '포인트로 결제하기' : '결제하기'}
            </button>
          )}
          {!isOwned && (
            <button
              className="fcdd-cart-btn"
              onClick={async () => {
                if (!productId) { alert('강의 ID 가 없습니다.'); return; }
                try {
                  await plannerApi.cart.add({
                    productType: 'EDU_PURCHASE',
                    productKey: String(productId),
                    quantity: 1,
                    regionGroup: 'ALL',
                  });
                  if (window.confirm('장바구니에 담았습니다. 장바구니로 이동할까요?')) {
                    navigate('/planner/cart');
                  }
                } catch (e) {
                  alert(e instanceof Error ? e.message : '장바구니 담기 실패');
                }
              }}
            >
              장바구니 담기
            </button>
          )}
        </div>
      </div>

    </div>
  );
}
