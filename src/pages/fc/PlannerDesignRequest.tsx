import { useState } from 'react';

/* ── Icons ── */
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
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}
function MoonIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </svg>
  );
}

/* ── Types ── */
type Strategy = '고객' | '설계사' | null;
type Plan = 'A' | 'B' | null;

/* ── Main Component ── */
export default function PlannerDesignRequest() {
  const [strategy, setStrategy] = useState<Strategy>(null);
  const [plan, setPlan] = useState<Plan>(null);

  return (
    <div className="fcba-page">

      {/* ── Top Header ── */}
      <div className="fcba-topheader">
        <div className="fcba-breadcrumb">
          <span className="fcba-bc-home">홈</span>
          <span className="fcba-bc-sep">/</span>
          <span className="fcba-bc-current">보험 분석</span>
        </div>
        <div className="fcba-topheader-right">
          <div className="fcba-search-wrap">
            <span className="fcba-search-icon"><SearchIcon /></span>
            <input type="text" className="fcba-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcba-icon-btn" aria-label="알림"><BellIcon /></button>
          <button className="fcba-icon-btn" aria-label="다크모드"><MoonIcon /></button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcba-content">

        {/* Page Header */}
        <div className="fcba-page-header">
          <div>
            <h1 className="fcba-title">보험 분석</h1>
            <p className="fcba-subtitle">AI 기반 보험 설계를 시작하세요. 최적의 전략을 제안합니다.</p>
          </div>
        </div>

        {/* Banner */}
        <div className="fcba-banner">
          <span className="fcba-banner-icon">✨</span>
          지능형 설계 요청으로 AI 기반 보험 설계를 시작하세요.
        </div>

        {/* Main 2-column layout */}
        <div className="fcba-main">

          {/* Left column */}
          <div className="fcba-left">

            {/* Top row: AI분석 + ISSUE */}
            <div className="fcba-top-row">

              {/* AI 고객 맞춤 분석 */}
              <div className="fcba-card fcba-card--ai">
                <h3 className="fcba-card-title">AI 고객 맞춤 분석</h3>
                <p className="fcba-card-desc">
                  보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
                </p>
                <div className="fcba-card-img-area">
                  <img src="/analysis/ai_analysis.png" alt="AI 분석" className="fcba-card-img" onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }} />
                </div>
                <button className="fcba-cta-btn">분석하기 →</button>
              </div>

              {/* ISSUE */}
              <div className="fcba-card fcba-card--issue">
                <h3 className="fcba-card-title">ISSUE</h3>
                <p className="fcba-card-desc">보험사 시책 이슈를 정리했습니다.</p>
                <div className="fcba-card-img-area fcba-card-img-area--issue">
                  <img src="/analysis/issue.png" alt="이슈" className="fcba-card-img" onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }} />
                </div>
              </div>
            </div>

            {/* 최종 설계 제안 */}
            <div className="fcba-card fcba-card--proposal">
              <h3 className="fcba-card-title">최종 설계 제안</h3>
              <p className="fcba-card-desc">연령, 직업, 소득에 최적화된 상품 추출</p>
              <div className="fcba-plan-options">
                <button
                  className={`fcba-plan-btn${plan === 'A' ? ' selected' : ''}`}
                  onClick={() => setPlan('A')}
                >
                  고객 맞춤 A안
                </button>
                <button
                  className={`fcba-plan-btn${plan === 'B' ? ' selected' : ''}`}
                  onClick={() => setPlan('B')}
                >
                  수수료 최적 B안
                </button>
              </div>
            </div>
          </div>

          {/* Right column: 설계 전략 선택 */}
          <div className="fcba-card fcba-card--strategy">
            <div className="fcba-strategy-sparkle">✨</div>
            <h3 className="fcba-card-title">설계 전략 선택</h3>
            <p className="fcba-card-desc">
              보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
            </p>
            <div className="fcba-strategy-btns">
              <button
                className={`fcba-strategy-btn${strategy === '고객' ? ' selected' : ''}`}
                onClick={() => setStrategy('고객')}
              >
                <span className="fcba-strategy-btn-title">고객 중심 설계</span>
                <span className="fcba-strategy-btn-desc">
                  보장 범위 극대화 및 보험료 효율 중심 (최적 담보, 최저 보험료 제안)
                </span>
              </button>
              <button
                className={`fcba-strategy-btn${strategy === '설계사' ? ' selected' : ''}`}
                onClick={() => setStrategy('설계사')}
              >
                <span className="fcba-strategy-btn-title">설계사 중심 설계</span>
                <span className="fcba-strategy-btn-desc">
                  수수료 효율 및 전략 상품 추천 중심 (최대 시책, 성과 지표 최적화)
                </span>
              </button>
            </div>
          </div>

        </div>
      </div>
    </div>
  );
}
