import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcModal } from '../../components/fc';
import { ArrowRightIcon, XIcon } from '../../components/shared/icons';

type StrategyKey = 'customer' | 'planner';
type AnalysisKey = 'basic' | 'advanced';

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
  const [analysis, setAnalysis] = useState<AnalysisKey>('basic');
  const [strategyOpen, setStrategyOpen] = useState(false);
  const [step, setStep] = useState<1 | 2>(1);

  const openModal = () => {
    setStep(1);
    setStrategyOpen(true);
  };
  const closeModal = () => {
    setStrategyOpen(false);
  };
  const handleNext = () => setStep(2);
  const handleBack = () => setStep(1);
  const confirmStrategy = () => {
    setStrategyOpen(false);
    navigate(`/planner/claim/ai-analysis/design?strategy=${strategy}&analysis=${analysis}`);
  };

  return (
    <div className="fcia-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '설계 요청', onClick: () => navigate('/planner/claim/ai-analysis') },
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

        {/* Bottom — 맞춤형 고객 분석 (full width) */}
        <div className="fcia-bottom fcia-bottom--single">
          <div className="fcia-bottom-card fcia-bottom-card--gradient">
            <div className="fcia-bottom-info">
              <h3 className="fcia-bottom-title">맞춤형 고객 분석</h3>
              <p className="fcia-bottom-desc">
                ROOT AI가 보유 고객 데이터를 정밀 분석하여 최적화된 전략을 소개합니다.
              </p>
            </div>
            <button
              className="fcia-analyze-btn"
              type="button"
              onClick={openModal}
            >
              분석 시작
              <ArrowRightIcon size={16} />
            </button>
          </div>
        </div>
      </div>

      {/* 설계 전략 선택 / 분석 종류 선택 팝업 */}
      <FcModal
        open={strategyOpen}
        onClose={closeModal}
        size="lg"
        className="fcia-strategy-modal"
        footer={
          step === 1 ? (
            <>
              <button type="button" className="fcia-modal-cancel" onClick={closeModal}>닫기</button>
              <button type="button" className="fcia-modal-confirm" onClick={handleNext}>다음</button>
            </>
          ) : (
            <>
              <button type="button" className="fcia-modal-cancel" onClick={closeModal}>닫기</button>
              <div className="fcia-modal-actions-right">
                <button type="button" className="fcia-modal-cancel" onClick={handleBack}>이전 단계</button>
                <button type="button" className="fcia-modal-confirm" onClick={confirmStrategy}>분석하기</button>
              </div>
            </>
          )
        }
      >
        <button type="button" className="fcia-modal-x" onClick={closeModal} aria-label="닫기">
          <XIcon size={24} />
        </button>
        {step === 1 ? (
          <div className="fcia-modal-split">
            <div className="fcia-modal-step">
              <span className="fcia-modal-step-num">STEP 1.</span>
              <span className="fcia-modal-step-desc">원하시는 설계 전략을 선택해 주세요.</span>
            </div>
            <div className="fcia-strategy-options fcia-strategy-options--vertical">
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
        ) : (
          <div className="fcia-modal-split">
            <div className="fcia-modal-step">
              <span className="fcia-modal-step-num">STEP 2.</span>
              <span className="fcia-modal-step-desc">원하시는 분석 종류를 선택해 주세요.</span>
            </div>
            <div className="fcia-strategy-options fcia-strategy-options--vertical">
              <button
                type="button"
                className={`fcia-strategy-opt${analysis === 'basic' ? ' is-active' : ''}`}
                onClick={() => setAnalysis('basic')}
              >
                <div className="fcia-strategy-opt-header">
                  <div className="fcia-strategy-opt-name">일반 분석</div>
                </div>
                <div className="fcia-strategy-opt-desc">기본 보장과 보험 현황을 빠르게 분석합니다.</div>
              </button>
              <button
                type="button"
                className={`fcia-strategy-opt${analysis === 'advanced' ? ' is-active' : ''}`}
                onClick={() => setAnalysis('advanced')}
              >
                <div className="fcia-strategy-opt-header">
                  <img src="/insurance-analysis/union.svg" alt="" className="fcia-strategy-opt-img" />
                  <div className="fcia-strategy-opt-name">고급 분석</div>
                </div>
                <div className="fcia-strategy-opt-desc">AI 기반 비교·추천으로 고객 정보를 심층 분석합니다.</div>
              </button>
            </div>
          </div>
        )}
      </FcModal>
    </div>
  );
}
