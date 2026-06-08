import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../../components/fc';

type BillingCycle = 'monthly' | 'yearly';

interface PlanFeature {
  icon: string;   // material-symbols-rounded icon name
  label: string;
}
interface Plan {
  key: 'basic' | 'pro' | 'enterprise';
  name: string;
  description: string;
  /** 월간 결제 시 인당 월 단가(원) */
  monthlyPrice: number;
  /** 연간 결제 시 인당 월 단가(원) — 약 2개월 무료 */
  yearlyPricePerMonth: number;
  featuresPrefix?: string;  // "Basic의 모든 기능 +" 같은 머리말
  features: PlanFeature[];
  ctaLabel: string;
  ctaStyle: 'primary' | 'soft' | 'disabled';
  badge?: string;            // "가장 인기"
  highlight?: boolean;       // 카드 오렌지 테두리 강조
}

const PLANS: Plan[] = [
  {
    key: 'basic',
    name: 'Basic',
    description: '소규모 팀을 위한 기본 기능',
    monthlyPrice: 49000,
    yearlyPricePerMonth: 49000,
    features: [
      { icon: 'group', label: '고객 관리' },
      { icon: 'calendar_month', label: '일정 관리' },
      { icon: 'description', label: '기본 보고서' },
      { icon: 'database', label: 'DB 스토어 제한적 사용 (월 100건)' },
    ],
    ctaLabel: '현재 플랜',
    ctaStyle: 'disabled',
  },
  {
    key: 'pro',
    name: 'Pro',
    description: '성장하는 영업팀을 위한 풀패키지',
    monthlyPrice: 89000,
    yearlyPricePerMonth: 89000,
    featuresPrefix: 'Basic의 모든 기능 +',
    features: [
      { icon: 'database', label: 'DB 스토어 무제한' },
      { icon: 'trending_up', label: '실적 리포트' },
      { icon: 'menu_book', label: '교육/특강 액세스' },
      { icon: 'work', label: '보험히어로 연동' },
    ],
    ctaLabel: '플랜 시작하기',
    ctaStyle: 'primary',
    badge: '가장 인기',
    highlight: true,
  },
  {
    key: 'enterprise',
    name: 'Enterprise',
    description: '대규모 조직과 전담 지원이 필요한 팀',
    monthlyPrice: 149000,
    yearlyPricePerMonth: 149000,
    featuresPrefix: 'Pro의 모든 기능 +',
    features: [
      { icon: 'support_agent', label: '전담 매니저 배정' },
      { icon: 'settings_input_component', label: 'API 연동' },
      { icon: 'lock', label: 'SSO / SAML 지원' },
      { icon: 'shield', label: '커스텀 보안 정책' },
    ],
    ctaLabel: '영업팀 문의하기',
    ctaStyle: 'soft',
  },
];

const fmtKRW = (n: number) => n.toLocaleString('ko-KR');

export default function PlannerSubscriptionUpgrade() {
  const navigate = useNavigate();
  const [cycle, setCycle] = useState<BillingCycle>('yearly');

  // 첫 결제 예정일 — 한 달 후 임시 표시 (실제로는 API 응답 사용)
  const firstChargeDate = (() => {
    const d = new Date();
    d.setMonth(d.getMonth() + 1);
    return `${d.getFullYear()}.${String(d.getMonth() + 1).padStart(2, '0')}.${String(d.getDate()).padStart(2, '0')}`;
  })();

  return (
    <div className="fcsubu-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '구독 관리', onClick: () => navigate('/planner/subscription') },
          { label: '플랜 업그레이드' },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcsubu-content">
        <div className="fcsubu-hero">
          <h1 className="fcsubu-title">팀에 맞는 플랜을 선택하세요.</h1>
          <p className="fcsubu-subtitle">
            언제든지 해지하실 수 있습니다. 무료 체험은 계속 유지되며, 첫 결제는{' '}
            <strong>{firstChargeDate}</strong> 이후에 시작됩니다.
          </p>

          {/* 결제 주기 토글 */}
          <div className="fcsubu-cycle">
            <button
              type="button"
              className={`fcsubu-cycle-btn${cycle === 'monthly' ? ' is-active' : ''}`}
              onClick={() => setCycle('monthly')}
            >
              월간 결제
            </button>
            <button
              type="button"
              className={`fcsubu-cycle-btn${cycle === 'yearly' ? ' is-active' : ''}`}
              onClick={() => setCycle('yearly')}
            >
              연간 결제
              <span className="fcsubu-cycle-badge">2개월 무료</span>
            </button>
          </div>
        </div>

        {/* 플랜 카드 3개 */}
        <div className="fcsubu-grid">
          {PLANS.map((p) => {
            const monthly = cycle === 'monthly' ? p.monthlyPrice : p.yearlyPricePerMonth;
            const yearly = p.yearlyPricePerMonth * 12;
            return (
              <div
                key={p.key}
                className={`fcsubu-card${p.highlight ? ' is-highlight' : ''}`}
              >
                {p.badge && <span className="fcsubu-card-badge">{p.badge}</span>}
                <h2 className="fcsubu-card-name">{p.name}</h2>
                <p className="fcsubu-card-desc">{p.description}</p>

                <div className="fcsubu-card-price">
                  <span className="fcsubu-card-price-amount">₩{fmtKRW(monthly)}</span>
                  <span className="fcsubu-card-price-unit">
                    원/월 (1인 기준 연 {fmtKRW(yearly)}원)
                  </span>
                </div>

                <button
                  type="button"
                  className={`fcsubu-card-cta fcsubu-card-cta--${p.ctaStyle}`}
                  disabled={p.ctaStyle === 'disabled'}
                >
                  {p.ctaLabel}
                </button>

                <div className="fcsubu-card-divider" />

                {p.featuresPrefix && (
                  <div className="fcsubu-card-features-prefix">{p.featuresPrefix}</div>
                )}
                <ul className="fcsubu-card-features">
                  {p.features.map((f, i) => (
                    <li key={i} className="fcsubu-card-feature">
                      <span className="material-symbols-rounded fcsubu-feature-icon">{f.icon}</span>
                      <span>{f.label}</span>
                    </li>
                  ))}
                </ul>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
