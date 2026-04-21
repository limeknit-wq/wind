import { useState } from 'react';

/* ── Inline SVG Icons ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  );
}

function BellIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
      <path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}

function ArrowRight() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="5" y1="12" x2="19" y2="12" /><polyline points="12 5 19 12 12 19" />
    </svg>
  );
}

export default function PlannerHero() {
  const [activeProposal, setActiveProposal] = useState<'A' | 'B'>('A');
  const [activeStrategy, setActiveStrategy] = useState<'customer' | 'agent'>('customer');

  return (
    <div className="fch-page">
      {/* ── Top Header ── */}
      <div className="fch-topheader">
        <div className="fch-breadcrumb">
          <span className="fch-breadcrumb-home">홈</span>
          <span className="fch-breadcrumb-sep">/</span>
          <span className="fch-breadcrumb-current">보험 분석</span>
        </div>
        <div className="fch-topheader-right">
          <div className="fch-search-wrap">
            <span className="fch-search-icon"><SearchIcon /></span>
            <input type="text" className="fch-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fch-icon-btn" aria-label="알림"><BellIcon /></button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fch-content">
        {/* Page Header */}
        <div className="fch-page-header">
          <div>
            <h1 className="fch-title">보험 분석</h1>
            <p className="fch-subtitle">AI 기반 보험 설계를 시작하세요. 최적의 전략을 제안합니다.</p>
          </div>
        </div>

        {/* Comment banner */}
        <div className="fch-comment-banner">
          ✨ 지능형 설계 요청으로 AI 기반 보험 설계를 시작하세요.
        </div>

        {/* ── 3-column main layout ── */}
        <div className="fch-main">
          {/* Left column: two cards */}
          <div className="fch-left-col">
            {/* Card 1: AI 고객 맞춤 분석 */}
            <div className="fch-card">
              <div className="fch-card-section">
                <h2 className="fch-card-title">AI 고객 맞춤 분석</h2>
                <p className="fch-card-desc">
                  보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
                </p>
                <div className="fch-analysis-img-wrap">
                  <img src="/hero/img_1.png" alt="AI 고객 맞춤 분석" className="fch-analysis-img" />
                </div>
                <button className="fch-analyze-btn">
                  분석하기
                  <ArrowRight />
                </button>
              </div>

              {/* ISSUE section */}
              <div className="fch-issue-section">
                <span className="fch-issue-badge">ISSUE</span>
                <p className="fch-issue-text">보험사 시책 이슈를 정리했습니다.</p>
                <div className="fch-issue-img-wrap">
                  <img src="/hero/img_2.png" alt="보험사 시책 이슈" className="fch-issue-img" />
                </div>
              </div>
            </div>

            {/* Card 2: 최종 설계 제안 */}
            <div className="fch-card fch-proposal-card">
              <h2 className="fch-card-title">최종 설계 제안</h2>
              <p className="fch-card-desc">
                보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
              </p>
              <div className="fch-proposal-tabs">
                <button
                  className={`fch-proposal-tab${activeProposal === 'A' ? ' fch-proposal-tab--active' : ''}`}
                  onClick={() => setActiveProposal('A')}
                >
                  고객 맞춤 A안
                </button>
                <button
                  className={`fch-proposal-tab${activeProposal === 'B' ? ' fch-proposal-tab--active' : ''}`}
                  onClick={() => setActiveProposal('B')}
                >
                  수수료 최적 B안
                </button>
              </div>
              <div className="fch-proposal-body">
                {activeProposal === 'A' ? (
                  <div className="fch-proposal-content">
                    <div className="fch-proposal-item">
                      <span className="fch-proposal-rank">1</span>
                      <div>
                        <div className="fch-proposal-name">시그니처 암보험 (갱신형)</div>
                        <div className="fch-proposal-premium">월 89,000원</div>
                      </div>
                    </div>
                    <div className="fch-proposal-item">
                      <span className="fch-proposal-rank">2</span>
                      <div>
                        <div className="fch-proposal-name">프리미엄 실손의료보험</div>
                        <div className="fch-proposal-premium">월 62,000원</div>
                      </div>
                    </div>
                    <div className="fch-proposal-item">
                      <span className="fch-proposal-rank">3</span>
                      <div>
                        <div className="fch-proposal-name">무배당 정기보험 Plus</div>
                        <div className="fch-proposal-premium">월 45,000원</div>
                      </div>
                    </div>
                  </div>
                ) : (
                  <div className="fch-proposal-content">
                    <div className="fch-proposal-item">
                      <span className="fch-proposal-rank fch-proposal-rank--b">1</span>
                      <div>
                        <div className="fch-proposal-name">고수익 종신보험 프리미엄</div>
                        <div className="fch-proposal-premium">월 125,000원</div>
                      </div>
                    </div>
                    <div className="fch-proposal-item">
                      <span className="fch-proposal-rank fch-proposal-rank--b">2</span>
                      <div>
                        <div className="fch-proposal-name">법인 CEO 플랜</div>
                        <div className="fch-proposal-premium">월 200,000원</div>
                      </div>
                    </div>
                  </div>
                )}
                <button className="fch-proposal-cta">
                  전체 제안서 보기
                  <ArrowRight />
                </button>
              </div>
            </div>
          </div>

          {/* Right column: 설계 전략 선택 */}
          <div className="fch-strategy-card">
            <div className="fch-strategy-glitter">
              <img src="/hero/img_3.png" alt="" className="fch-glitter-img" />
            </div>
            <h2 className="fch-card-title">설계 전략 선택</h2>
            <p className="fch-card-desc">
              보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
            </p>

            <div className="fch-strategy-btns">
              <button
                className={`fch-strategy-btn${activeStrategy === 'customer' ? ' fch-strategy-btn--active' : ''}`}
                onClick={() => setActiveStrategy('customer')}
              >
                <div className="fch-strategy-btn-header">
                  <span className="fch-strategy-radio">
                    {activeStrategy === 'customer' && <span className="fch-strategy-radio-dot" />}
                  </span>
                  <span className="fch-strategy-btn-title">고객 중심 설계</span>
                </div>
                <p className="fch-strategy-btn-desc">
                  보장 범위 극대화 및 보험료 효율 중심 (최적 담보, 최저 보험료 제안)
                </p>
              </button>

              <button
                className={`fch-strategy-btn${activeStrategy === 'agent' ? ' fch-strategy-btn--active' : ''}`}
                onClick={() => setActiveStrategy('agent')}
              >
                <div className="fch-strategy-btn-header">
                  <span className="fch-strategy-radio">
                    {activeStrategy === 'agent' && <span className="fch-strategy-radio-dot" />}
                  </span>
                  <span className="fch-strategy-btn-title">설계사 중심 설계</span>
                </div>
                <p className="fch-strategy-btn-desc">
                  수수료 효율 및 전략 상품 추천 중심 (최대 시책, 성과 지표 최적화)
                </p>
              </button>
            </div>

            <button className="fch-strategy-apply-btn">
              선택 전략으로 설계 시작
              <ArrowRight />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
