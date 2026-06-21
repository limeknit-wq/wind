import { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';
import { useAuth } from '../../contexts/AuthContext';
import { usePlannerCart } from '../../contexts/PlannerCartContext';
import { useSubscription } from '../../contexts/SubscriptionContext';
import type { PlannerPaymentDetail, PlannerProfile } from '../../types';
import { PlannerTopBar } from '../../components/fc';
import { formatPhoneNumber } from '../../utils/phone';

/**
 * 결제 완료 화면. PlannerPaymentSuccess 에서 confirm 후 orderId 와 함께 navigate.
 *
 * 상태별 분기:
 * - DONE: "결제가 정상적으로 완료되었습니다" (즉시 결제 — 카드/간편/계좌이체)
 * - WAITING_FOR_DEPOSIT: 가상계좌 입금 안내 (계좌번호/은행/입금기한/입금자명)
 * - 그 외: 처리 중 안내
 */
/** "차금차금 DB 10건 (포인트 150,000P 전액 사용)" → "차금차금 DB" 추출. */
function extractDbProductName(orderName: string | null | undefined): string {
  if (!orderName) return 'DB 상품';
  const trimmed = orderName.replace(/\s*\d+\s*건.*$/, '').replace(/\s*\(.*$/, '').trim();
  return trimmed || orderName;
}

function CheckCircleIcon() {
  return (
    <div className="fcpay-check-circle">
      <svg width="32" height="32" viewBox="0 0 24 24" fill="none">
        <path d="M5 12l5 5 9-9" stroke="#FFFFFF" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
      </svg>
    </div>
  );
}

function ClockIcon() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none">
      <circle cx="32" cy="32" r="30" fill="var(--product-charge)" />
      <path d="M32 16v18l12 8" stroke="var(--text-on-accent)" strokeWidth="4" strokeLinecap="round" />
    </svg>
  );
}

const METHOD_LABELS: Record<string, string> = {
  CARD: '카드 결제',
  EASY_PAY: '간편결제',
  TRANSFER: '계좌이체',
  VIRTUAL_ACCOUNT: '가상계좌',
  MOBILE_PHONE: '휴대폰 결제',
  GIFT_CERTIFICATE: '상품권',
};

const BANK_LABELS: Record<string, string> = {
  '11': '농협', '20': '우리', '23': 'SC제일', '27': '한국씨티', '31': '대구', '32': '부산',
  '34': '광주', '35': '제주', '37': '전북', '39': '경남', '45': '새마을', '48': '신협',
  '50': '저축', '64': '산림', '71': '우체국', '81': '하나', '88': '신한',
  '90': '카카오뱅크', '92': '토스뱅크', '89': '케이뱅크', '04': 'KB국민', '03': '기업', '02': '산업',
};

function bankName(code: string | null | undefined): string {
  if (!code) return '';
  return BANK_LABELS[code] || `은행코드 ${code}`;
}

/** 백엔드의 휴대폰(숫자만) → 표시용 dash 포맷. 빈값이면 '-'. 공통 유틸 위임. */
function formatPhone(raw: string | null | undefined): string {
  if (!raw) return '-';
  return formatPhoneNumber(raw);
}

function displayOrDash(v: string | null | undefined): string {
  return v && v.trim() ? v : '-';
}

export default function PlannerPaymentComplete() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const cartCtx = usePlannerCart();
  const { refetch: refetchSubscription } = useSubscription();
  const [params] = useSearchParams();
  const orderId = params.get('orderId');
  const isTest = params.get('test') === '1';
  const testAmount = Number(params.get('amount')) || 0;
  const [payment, setPayment] = useState<PlannerPaymentDetail | null>(null);
  const [profile, setProfile] = useState<PlannerProfile | null>(null);
  const [loading, setLoading] = useState(!isTest);
  const [error, setError] = useState<string | null>(null);

  // 본인 프로필 1회 조회 — 휴대폰/이메일 표시용
  useEffect(() => {
    plannerApi.profile.get()
      .then((res) => setProfile(res.data))
      .catch(() => setProfile(null));
  }, []);

  // 결제 완료 = 결제된 카트 라인이 서버에서 정리됨 → 글로벌 카트 카운트 즉시 동기화
  useEffect(() => {
    if (!isTest) void cartCtx?.refresh();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 구독 결제 완료 → 전역 구독 상태 재조회 (사이드바 잠금 해제 + 구독 정보 반영).
  // payment-success 페이지에서 confirm(활성화) 직전에 구독 상태를 캐시했을 수 있어 여기서 갱신.
  useEffect(() => {
    if (payment?.purpose === 'SUBSCRIPTION' && payment?.status === 'DONE') {
      refetchSubscription();
    }
  }, [payment?.purpose, payment?.status, refetchSubscription]);

  useEffect(() => {
    if (isTest) {
      const now = new Date().toISOString().slice(0, 19).replace('T', ' ');
      setPayment({
        id: 0,
        orderId: `TEST-${Date.now()}`,
        paymentKey: 'TEST',
        purpose: 'POINT_CHARGE',
        orderName: `포인트 ${testAmount.toLocaleString()}원 충전 (테스트)`,
        method: 'CARD',
        status: 'DONE',
        requestedAmount: testAmount,
        approvedAmount: testAmount,
        requestedAt: now,
        approvedAt: now,
      } as PlannerPaymentDetail);
      return;
    }
    if (!orderId) { setError('주문번호가 없습니다.'); setLoading(false); return; }
    plannerApi.payment.getDetail(orderId)
      .then((d) => { setPayment(d.data); setLoading(false); })
      .catch((err) => { setError(err?.response?.data?.message || '결제 정보를 불러오지 못했습니다.'); setLoading(false); });
  }, [orderId, isTest, testAmount]);

  // breadcrumb 은 purpose 별 분기 — DB 상품 구매면 "DB 스토어 / {상품명} / {결제완료|입금안내}"
  // 포인트 충전(또는 미상) 이면 기존 환경 설정 경로 유지.
  const lastLabel = payment?.status === 'WAITING_FOR_DEPOSIT' && payment?.virtualAccount
    ? '입금 안내'
    : '결제 완료';
  const breadcrumbItems = payment?.purpose === 'DB_PURCHASE'
    ? [
        { label: 'DB 스토어', onClick: () => navigate('/planner/db-store') },
        { label: extractDbProductName(payment.orderName) },
        { label: lastLabel },
      ]
    : payment?.purpose === 'EDU_PURCHASE'
    ? [
        { label: '교육/특강', onClick: () => navigate('/planner/education') },
        { label: '전체 강의', onClick: () => navigate('/planner/education') },
        { label: '강의 상세' },
        { label: lastLabel },
      ]
    : payment?.purpose === 'SUBSCRIPTION'
    ? [
        { label: '구독 관리', onClick: () => navigate('/planner/subscription') },
        { label: '플랜 업그레이드', onClick: () => navigate('/planner/subscription/upgrade') },
        { label: lastLabel },
      ]
    : [
        { label: '환경 설정', onClick: () => navigate('/planner/settings') },
        { label: '포인트 충전', onClick: () => navigate('/planner/point-charge') },
        { label: lastLabel },
      ];
  const topBar = (
    <PlannerTopBar
      breadcrumb={breadcrumbItems}
      onCartClick={() => navigate('/planner/cart')}
      onNotificationClick={() => navigate('/planner/notice')}
    />
  );

  if (loading) {
    return (
      <div className="fcpay-page">
        {topBar}
        <div className="fcpay-content">
          <div style={{ textAlign: 'center', padding: 80, color: 'var(--text-muted)' }}>결제 정보를 불러오는 중...</div>
        </div>
      </div>
    );
  }
  if (error || !payment) {
    return (
      <div className="fcpay-page">
        {topBar}
        <div className="fcpay-content">
          <div style={{ textAlign: 'center', padding: 80 }}>
            <p style={{ marginBottom: 16, color: 'var(--text-default)' }}>{error || '결제 정보가 없습니다.'}</p>
            <button onClick={() => navigate('/planner/settings', { state: { tab: '결제 및 자산 관리' } })}
              style={{ padding: '10px 20px', borderRadius: 8, background: 'var(--accent)', color: 'var(--text-on-accent)', border: 'none', fontWeight: 600, cursor: 'pointer' }}>
              결제 내역으로
            </button>
          </div>
        </div>
      </div>
    );
  }

  const isVirtual = payment.status === 'WAITING_FOR_DEPOSIT' && payment.virtualAccount;
  const isDbPurchase = payment.purpose === 'DB_PURCHASE';
  const isSubscription = payment.purpose === 'SUBSCRIPTION';
  const methodLabel = METHOD_LABELS[payment.method ?? ''] || payment.method || '';
  const paidAmount = payment.approvedAmount ?? payment.requestedAmount;

  return (
    <div className="fcpay-page">
      {topBar}
      <div className="fcpay-content">
      <h1 className="fcpay-page-title">{isVirtual ? '입금 안내' : '결제 완료'}</h1>

      <div className="fcpay-layout">
        {/* ── Left: 결제 완료 카드 ── */}
        <div className="fcpay-left">
          <div className="fcpay-complete-card">
            <div className="fcpay-check-icon">
              {isVirtual ? <ClockIcon /> : <CheckCircleIcon />}
            </div>
            <h2 className="fcpay-complete-msg">
              {isVirtual
                ? '입금 대기 중입니다.'
                : isDbPurchase && payment.quantity
                  ? `구매한 ${payment.quantity}건이 내 고객 목록에 추가되었습니다.`
                  : isSubscription
                    ? '구독이 시작되었습니다.'
                    : '결제가 정상적으로 완료되었습니다.'}
            </h2>

            <div className="fcpay-complete-divider" />

            <div className="fcpay-info-grid">
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">주문번호</span>
                <span className="fcpay-info-value" style={{ fontFamily: 'ui-monospace, monospace', fontSize: 13 }}>{payment.orderId}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">주문일</span>
                <span className="fcpay-info-value">{payment.approvedAt || payment.requestedAt}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">이름</span>
                <span className="fcpay-info-value">{user?.name ?? '-'}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">휴대폰번호</span>
                <span className="fcpay-info-value">{formatPhone(profile?.phone)}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">이메일</span>
                <span className="fcpay-info-value">{displayOrDash(profile?.email)}</span>
              </div>
              <div className="fcpay-info-item">
                <span className="fcpay-info-label">결제 정보</span>
                <span className="fcpay-info-value">{methodLabel} · {paidAmount.toLocaleString()}원</span>
              </div>
            </div>

            <div className="fcpay-actions-divider" />

            <div className="fcpay-action-btns">
              {isSubscription ? (
                <>
                  <button className="fcpay-btn fcpay-btn--ghost" onClick={() => navigate('/planner/dashboard')}>
                    홈으로
                  </button>
                  <button className="fcpay-btn fcpay-btn--primary" onClick={() => navigate('/planner/subscription')}>
                    구독 정보 보기
                  </button>
                </>
              ) : (
                <>
                  <button className="fcpay-btn fcpay-btn--ghost" onClick={() => navigate('/planner/settings', { state: { tab: '결제 및 자산 관리' } })}>
                    구매 내역 보기
                  </button>
                  {isDbPurchase ? (
                    <button className="fcpay-btn fcpay-btn--primary" onClick={() => navigate('/planner/customers')}>
                      고객 목록 보기
                    </button>
                  ) : (
                    <button className="fcpay-btn fcpay-btn--primary" onClick={() => navigate('/planner/db-store')}>
                      DB 스토어 가기
                    </button>
                  )}
                </>
              )}
            </div>
          </div>
        </div>

        {/* ── Right: 결제 정보 ── */}
        <div className="fcpay-right">
          <div className="fcpay-summary-card">
            <h3 className="fcpay-summary-title">결제 정보</h3>
            <div className="fcpay-price-row">
              <span className="fcpay-price-label">포인트</span>
              <span className="fcpay-price-value">{paidAmount.toLocaleString()} P</span>
            </div>
            <div className="fcpay-price-divider" />
            <div className="fcpay-price-row">
              <span className="fcpay-price-label">총 상품 금액</span>
              <span className="fcpay-price-value">{paidAmount.toLocaleString()} 원</span>
            </div>
            <div className="fcpay-price-row">
              <span className="fcpay-price-label">할인금액</span>
              <span className="fcpay-price-value fcpay-price-value--discount">0 원</span>
            </div>
            <div className="fcpay-price-row">
              <span className="fcpay-price-label">포인트</span>
              <span className="fcpay-price-value">0 원</span>
            </div>
            <div className="fcpay-price-row">
              <span className="fcpay-price-label">쿠폰할인</span>
              <span className="fcpay-price-value">0 원</span>
            </div>
            <div className="fcpay-total-row">
              <span className="fcpay-total-label">결제 금액</span>
              <span className="fcpay-total-value">{paidAmount.toLocaleString()} 원</span>
            </div>
          </div>
        </div>
      </div>
      </div>
    </div>
  );
}
