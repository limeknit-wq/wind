export default function Dashboard() {
  return (
    <div className="page-content">
      <div className="dashboard">
        {/* === 오늘의 할 일 === */}
        <section>
          <div className="dashboard-section-header">
            <h2 className="dashboard-section-title">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <path d="M9 11l3 3L22 4" /><path d="M21 12v7a2 2 0 01-2 2H5a2 2 0 01-2-2V5a2 2 0 012-2h11" />
              </svg>
              오늘의 할 일
            </h2>
            <span className="dashboard-badge">최종 업데이트: 방금 전</span>
          </div>

          <div className="dashboard-todo-grid">
            {/* 승인 대기 회원 */}
            <div className="todo-card">
              <div className="todo-card-top">
                <div className="todo-card-icon">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M16 21v-2a4 4 0 00-4-4H6a4 4 0 00-4-4v2" /><circle cx="9" cy="7" r="4" /><line x1="19" y1="8" x2="19" y2="14" /><line x1="22" y1="11" x2="16" y2="11" />
                  </svg>
                </div>
                <span className="todo-card-badge new">+12 신규</span>
              </div>
              <div className="todo-card-label">승인 대기 회원</div>
              <div className="todo-card-value">
                <span className="number">18</span>
                <span className="unit">명</span>
              </div>
            </div>

            {/* 미처리 1:1 문의 (긴급) */}
            <div className="todo-card urgent">
              <div className="todo-card-top">
                <div className="todo-card-icon">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z" />
                  </svg>
                </div>
                <span className="todo-card-badge urgent">긴급</span>
              </div>
              <div className="todo-card-label">미처리 1:1 문의</div>
              <div className="todo-card-value">
                <span className="number">5</span>
                <span className="unit">건</span>
              </div>
            </div>

            {/* 미배정 설계 요청 */}
            <div className="todo-card">
              <div className="todo-card-top">
                <div className="todo-card-icon">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z" /><polyline points="14 2 14 8 20 8" /><line x1="12" y1="18" x2="12" y2="12" /><line x1="9" y1="15" x2="15" y2="15" />
                  </svg>
                </div>
              </div>
              <div className="todo-card-label">미배정 설계 요청</div>
              <div className="todo-card-value">
                <span className="number">8</span>
                <span className="unit">건</span>
              </div>
              <div className="todo-card-sub">
                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <circle cx="12" cy="12" r="10" /><polyline points="12 6 12 12 16 14" />
                </svg>
                대기 시간 &gt; 1시간
              </div>
            </div>

            {/* 환불 요청 */}
            <div className="todo-card">
              <div className="todo-card-top">
                <div className="todo-card-icon">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <line x1="12" y1="1" x2="12" y2="23" /><path d="M17 5H9.5a3.5 3.5 0 000 7h5a3.5 3.5 0 010 7H6" />
                  </svg>
                </div>
                <span className="todo-card-badge check">확인 필요</span>
              </div>
              <div className="todo-card-label">환불 요청</div>
              <div className="todo-card-value">
                <span className="number">3</span>
                <span className="unit">건</span>
              </div>
            </div>
          </div>
        </section>

        {/* === 실시간 매출 현황 === */}
        <section>
          <div className="dashboard-revenue-grid">
            {/* 차트 */}
            <div className="revenue-chart-card">
              <div className="revenue-chart-header">
                <div>
                  <h3>실시간 매출 현황</h3>
                  <p>전체 채널 일일 매출 실적</p>
                </div>
                <select>
                  <option>지난 24시간</option>
                  <option>지난 7일</option>
                  <option>이번 달</option>
                </select>
              </div>

              <div className="revenue-chart-area">
                <div className="revenue-chart-grid">
                  <div className="revenue-chart-grid-line" />
                  <div className="revenue-chart-grid-line" />
                  <div className="revenue-chart-grid-line" />
                  <div className="revenue-chart-grid-line" />
                  <div className="revenue-chart-grid-line" />
                </div>
                <svg className="revenue-chart-svg" preserveAspectRatio="none" viewBox="0 0 1000 250">
                  <defs>
                    <linearGradient id="gradRevenue" x1="0" x2="0" y1="0" y2="1">
                      <stop offset="0%" stopColor="var(--accent)" stopOpacity="0.2" />
                      <stop offset="100%" stopColor="var(--accent)" stopOpacity="0" />
                    </linearGradient>
                  </defs>
                  <path d="M0 200 C 100 180, 200 150, 300 120 S 500 100, 600 80 S 800 50, 1000 20 L 1000 250 L 0 250 Z" fill="url(#gradRevenue)" />
                  <path d="M0 200 C 100 180, 200 150, 300 120 S 500 100, 600 80 S 800 50, 1000 20" fill="none" stroke="var(--accent)" strokeWidth="3" strokeLinecap="round" />
                  <circle cx="300" cy="120" r="4" fill="var(--bg-primary)" stroke="var(--accent)" strokeWidth="2" />
                  <circle cx="600" cy="80" r="4" fill="var(--bg-primary)" stroke="var(--accent)" strokeWidth="2" />
                  <circle cx="1000" cy="20" r="6" fill="var(--accent)" />
                </svg>
                <div className="revenue-chart-tooltip">
                  <p>현재 시간대</p>
                  <p>₩ 1,240,000</p>
                </div>
              </div>

              <div className="revenue-chart-labels">
                <span>00:00</span>
                <span>04:00</span>
                <span>08:00</span>
                <span>12:00</span>
                <span>16:00</span>
                <span>20:00</span>
                <span>23:59</span>
              </div>
            </div>

            {/* 사이드 카드 */}
            <div className="revenue-side-cards">
              <div className="revenue-side-card">
                <div className="revenue-side-card-bg">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5">
                    <ellipse cx="12" cy="5" rx="9" ry="3" /><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3" /><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5" />
                  </svg>
                </div>
                <span className="label">DB 스토어 포인트 충전</span>
                <span className="amount">₩ 15,230,000</span>
                <div className="trend">
                  <span className="up">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"><polyline points="23 6 13.5 15.5 8.5 10.5 1 18" /><polyline points="17 6 23 6 23 12" /></svg>
                    12.5%
                  </span>
                  <span className="desc">어제 대비</span>
                </div>
              </div>

              <div className="revenue-side-card">
                <div className="revenue-side-card-bg">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5">
                    <path d="M22 10v6M2 10l10-5 10 5-10 5z" /><path d="M6 12v5c3 3 9 3 12 0v-5" />
                  </svg>
                </div>
                <span className="label">유료 강의 결제 매출</span>
                <span className="amount">₩ 4,850,000</span>
                <div className="trend">
                  <span className="up">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"><polyline points="23 6 13.5 15.5 8.5 10.5 1 18" /><polyline points="17 6 23 6 23 12" /></svg>
                    8.2%
                  </span>
                  <span className="desc">어제 대비</span>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* === 회원 현황 + DB 재고 알림 === */}
        <section>
          <div className="dashboard-bottom-grid">
            {/* 회원 현황 */}
            <div className="dashboard-panel">
              <h2 className="dashboard-section-title" style={{ marginBottom: 16 }}>
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4-4v2" /><circle cx="9" cy="7" r="4" /><path d="M23 21v-2a4 4 0 00-3-3.87" /><path d="M16 3.13a4 4 0 010 7.75" />
                </svg>
                회원 현황
              </h2>

              <div className="member-stats-grid">
                <div className="member-stat-item">
                  <span className="stat-label">신규 가입자</span>
                  <span className="stat-number">142</span>
                  <span className="stat-change positive">+24 오늘</span>
                </div>
                <div className="member-stat-item">
                  <span className="stat-label">접속자 수(DAU)</span>
                  <span className="stat-number">2.4k</span>
                  <span className="stat-change neutral">안정적</span>
                </div>
                <div className="member-stat-item">
                  <span className="stat-label">탈퇴 회원</span>
                  <span className="stat-number">3</span>
                  <span className="stat-change negative">+1 이번 주</span>
                </div>
              </div>

              <div className="dau-chart-header">
                <span>주간 DAU 추이</span>
                <span className="highlight">평균: 2,305</span>
              </div>
              <div className="dau-bar-chart">
                <div className="dau-bar" style={{ height: '60%' }} />
                <div className="dau-bar" style={{ height: '70%' }} />
                <div className="dau-bar" style={{ height: '50%' }} />
                <div className="dau-bar" style={{ height: '80%' }} />
                <div className="dau-bar" style={{ height: '75%' }} />
                <div className="dau-bar today" style={{ height: '90%' }} />
                <div className="dau-bar future" style={{ height: '65%' }} />
              </div>
              <div className="dau-chart-days">
                <span>월</span><span>화</span><span>수</span><span>목</span><span>금</span><span className="today">토</span><span>일</span>
              </div>
            </div>

            {/* DB 재고 알림 */}
            <div className="dashboard-panel">
              <div className="dashboard-panel-header">
                <h2 className="dashboard-section-title">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" /><line x1="12" y1="9" x2="12" y2="13" /><line x1="12" y1="17" x2="12.01" y2="17" />
                  </svg>
                  DB 재고 알림
                </h2>
                <button className="view-all">재고 전체보기</button>
              </div>

              <div className="db-stock-list">
                {/* 환급금 DB — 위험 */}
                <div className="db-stock-item danger">
                  <div className="db-stock-item-left">
                    <div className="db-stock-item-icon danger">
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                        <rect x="4" y="2" width="16" height="20" rx="2" /><line x1="8" y1="6" x2="16" y2="6" /><line x1="8" y1="10" x2="16" y2="10" /><line x1="8" y1="14" x2="12" y2="14" />
                      </svg>
                    </div>
                    <div className="db-stock-item-info">
                      <div className="name">환급금 DB</div>
                      <div className="status danger">재고 위험: 12개 남음</div>
                    </div>
                  </div>
                  <button className="db-stock-btn primary">재입고</button>
                </div>

                {/* 의료/건강 DB — 부족 */}
                <div className="db-stock-item">
                  <div className="db-stock-item-left">
                    <div className="db-stock-item-icon warning">
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
                      </svg>
                    </div>
                    <div className="db-stock-item-info">
                      <div className="name">의료/건강 DB</div>
                      <div className="status warning">재고 부족: 45개 남음</div>
                    </div>
                  </div>
                  <span className="db-stock-btn muted">대기중</span>
                </div>

                {/* 자동차 보험 DB — 부족 */}
                <div className="db-stock-item">
                  <div className="db-stock-item-left">
                    <div className="db-stock-item-icon warning">
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M14 16H9m10 0h3v-3.15a1 1 0 00-.84-.99L16 11l-2.7-3.6a1 1 0 00-.8-.4H5.24a2 2 0 00-1.8 1.1l-.8 1.63A6 6 0 002 12.42V16h2" />
                        <circle cx="6.5" cy="16.5" r="2.5" /><circle cx="16.5" cy="16.5" r="2.5" />
                      </svg>
                    </div>
                    <div className="db-stock-item-info">
                      <div className="name">자동차 보험 DB</div>
                      <div className="status warning">재고 부족: 52개 남음</div>
                    </div>
                  </div>
                  <span className="db-stock-btn muted">대기중</span>
                </div>
              </div>

              <div className="db-stock-footer">
                <span>전체 DB 카테고리: 24</span>
                <span className="danger-dot">1건 위험</span>
              </div>
            </div>
          </div>
        </section>
      </div>
    </div>
  );
}
