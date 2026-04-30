export default function PlannerInsuranceAnalysis() {
  return (
    <div className="fcn-page">
      <div className="fcn-content">
        <div className="fcn-page-header">
          <div className="fcn-page-header-left">
            <h1 className="fcn-title">보험 분석</h1>
            <p className="fcn-subtitle">AI 기반 보험 설계를 시작하세요. 최적의 전략을 제안합니다.</p>
          </div>
        </div>

        {/* 그라디언트 배너 */}
        <div className="fcia-banner">
          <span className="fcia-banner-text">
            ✨ 지능형 설계 요청으로 <strong>AI 기반 보험 설계</strong>를 시작하세요.
          </span>
        </div>

        {/* 메인 카드 레이아웃 */}
        <div className="fcia-main">
          {/* 좌측 카드 그룹 */}
          <div className="fcia-left">
            {/* AI 고객 맞춤 분석 */}
            <div className="fcia-card">
              <div className="fcia-card-header">
                <div className="fcia-card-indicator" />
                <h2 className="fcia-card-title">AI 고객 맞춤 분석</h2>
              </div>
              <p className="fcia-card-desc">
                보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
              </p>
              <div className="fcia-card-visual">
                <img src="/planner/analysis_visual.png" alt="" className="fcia-card-img" />
              </div>
              <button className="fcia-card-btn">분석하기 →</button>
            </div>

            {/* ISSUE */}
            <div className="fcia-card">
              <div className="fcia-card-header">
                <div className="fcia-card-indicator" />
                <h2 className="fcia-card-title">ISSUE</h2>
              </div>
              <p className="fcia-card-desc">보험사 시책 이슈를 정리했습니다.</p>
              <div className="fcia-card-visual fcia-card-visual--issue">
                <img src="/planner/issue_visual.png" alt="" className="fcia-card-img" />
              </div>
            </div>
          </div>

          {/* 우측 큰 카드 */}
          <div className="fcia-right">
            <div className="fcia-strategy-card">
              <div className="fcia-strategy-sparkle" />
              <div className="fcia-card-header">
                <div className="fcia-card-indicator" />
                <h2 className="fcia-card-title">설계 전략 제안</h2>
              </div>
              <p className="fcia-card-desc">
                보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
              </p>

              <div className="fcia-strategy-options">
                {/* 고객 중심 설계 */}
                <div className="fcia-strategy-item">
                  <div className="fcia-strategy-icon">
                    <img src="/planner/icon_customer.png" alt="" />
                  </div>
                  <div className="fcia-strategy-info">
                    <h3 className="fcia-strategy-name">고객 중심 설계</h3>
                    <p className="fcia-strategy-desc">
                      보장 범위 극대화 및 보험료 효율 중심<br />
                      (최적 담보, 최저 보험료 제안)
                    </p>
                  </div>
                  <button className="fcia-strategy-arrow">
                    <span className="material-symbols-rounded">arrow_forward</span>
                  </button>
                </div>

                {/* 설계사 중심 설계 */}
                <div className="fcia-strategy-item">
                  <div className="fcia-strategy-icon">
                    <img src="/planner/icon_planner.png" alt="" />
                  </div>
                  <div className="fcia-strategy-info">
                    <h3 className="fcia-strategy-name">설계사 중심 설계</h3>
                    <p className="fcia-strategy-desc">
                      수수료 효율 및 전략 상품 추천 중심<br />
                      (최대 시책, 성과 지표 최적화)
                    </p>
                  </div>
                  <button className="fcia-strategy-arrow">
                    <span className="material-symbols-rounded">arrow_forward</span>
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* 챗봇 FAB */}
        <button className="fcia-chatbot-fab">
          <img src="/planner/chatbot_icon.png" alt="AI 챗봇" />
        </button>
      </div>
    </div>
  );
}
