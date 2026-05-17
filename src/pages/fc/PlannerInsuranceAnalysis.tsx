import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../../components/fc';

type StrategyKey = 'customer' | 'planner';

const FEATURES: { title: string; desc: string; img: string }[] = [
  {
    title: 'AI 고객 맞춤 분석',
    desc: '보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.',
    img: '/insurance-analysis/customer.png',
  },
  {
    title: '보험사 시책 이슈',
    desc: '실시간 수수료 및 최신 시책 정보를 바탕으로 한 수익성 기반 설계 데이터를 확보합니다.',
    img: '/insurance-analysis/policy.png',
  },
  {
    title: 'AI 보험 설계 전략',
    desc: '고객 중심 설계, 설계사 중심 설계 중 원하는 방향의 설계 전략을 제안합니다.',
    img: '/insurance-analysis/strategy.png',
  },
];

export default function PlannerInsuranceAnalysis() {
  const navigate = useNavigate();
  const [strategy, setStrategy] = useState<StrategyKey>('customer');

  return (
    <div className="fcia-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '보험 청구', onClick: () => navigate('/planner/claim') },
          { label: 'AI 보험 분석' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <div className="fcia-content">
        {/* Hero */}
        <div className="fcia-hero">
          <h1 className="fcia-hero-title">AI 보험 분석</h1>
          <p className="fcia-hero-sub">
            <span className="fcia-hero-sparkle">✨</span>
            지능형 설계 요청으로 <strong>AI 기반 보험 설계</strong>를 시작하세요.
          </p>
        </div>

        {/* 3 Feature cards */}
        <div className="fcia-features">
          {FEATURES.map((f) => (
            <div key={f.title} className="fcia-feature">
              <img className="fcia-feature-img" src={f.img} alt="" />
              <h3 className="fcia-feature-title">{f.title}</h3>
              <p className="fcia-feature-desc">{f.desc}</p>
            </div>
          ))}
        </div>

        {/* Bottom 2-column */}
        <div className="fcia-bottom">
          <div className="fcia-bottom-card">
            <h3 className="fcia-bottom-title">맞춤형 고객 분석</h3>
            <p className="fcia-bottom-desc">
              ROOT AI가 보유 고객 데이터를 정밀 분석하여 최적화된 전략을 소개합니다.
            </p>
            <button
              className="fcia-analyze-btn"
              type="button"
              onClick={() => navigate('/planner/claim/ai-analysis/design')}
            >
              분석 시작
              <span className="material-symbols-rounded" style={{ fontSize: 18 }}>arrow_forward</span>
            </button>
          </div>

          <div className="fcia-bottom-card">
            <h3 className="fcia-bottom-title">최종설계 제안 / 설계 전략 선택</h3>
            <div className="fcia-strategy-options">
              <button
                type="button"
                className={`fcia-strategy-opt${strategy === 'customer' ? ' is-active' : ''}`}
                onClick={() => setStrategy('customer')}
              >
                <div className="fcia-strategy-opt-header">
                  <span className="fcia-strategy-opt-icon fcia-strategy-opt-icon--blue">
                    <span className="material-symbols-rounded">verified_user</span>
                  </span>
                  <div className="fcia-strategy-opt-name">고객 중심 설계</div>
                </div>
                <div className="fcia-strategy-opt-desc">보장 범위 극대화 및 보험료 효율 중심<br />(최적 담보, 최저 보험료 제안)</div>
              </button>
              <button
                type="button"
                className={`fcia-strategy-opt${strategy === 'planner' ? ' is-active' : ''}`}
                onClick={() => setStrategy('planner')}
              >
                <div className="fcia-strategy-opt-header">
                  <span className="fcia-strategy-opt-icon fcia-strategy-opt-icon--yellow">
                    <span className="material-symbols-rounded">lightbulb</span>
                  </span>
                  <div className="fcia-strategy-opt-name">설계사 중심 설계</div>
                </div>
                <div className="fcia-strategy-opt-desc">수수료 효율 및 전략 상품 추천 중심<br />(최대 시책, 성과 지표 최적화)</div>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
