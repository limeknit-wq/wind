import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import { ShieldCrossIcon, VehicleCarIcon, PiggyBankIcon } from '../../components/shared/icons';
import PlannerTopBar from '../../components/fc/PlannerTopBar';

export default function PlannerDashboard() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const userName = user?.name || '김사라';
  const today = new Date();
  const month = today.getMonth() + 1;
  const day = today.getDate();

  return (
    <div className="pd">
      <PlannerTopBar
        breadcrumb={[{ label: '대시보드' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="pd-body">
      {/* ── 1. Greeting ── */}
      <div className="pd-greet">
        <div>
          <h1 className="pd-greet-title">반갑습니다, <strong>{userName} 님!</strong></h1>
          <p className="pd-greet-sub">
            오늘도 힘차게 시작하세요! <span className="pd-hl">{month}월 {day}일</span> 업무 현황입니다.
          </p>
        </div>
      </div>

      {/* ── 2. Top 3-column ── */}
      <div className="pd-g3">
        {/* Card: 설계 및 계약 진행 현황 */}
        <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/design-request')}>
          <div className="pd-card-h">
            <span>설계 및 계약 진행 현황</span>
            <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
          </div>
          <div className="pd-card-b">
            <div className="pd-kpi-row">
              <div className="pd-kpi">
                <div className="pd-kpi-label">이번 달 목표</div>
                <div className="pd-kpi-val"><strong>8</strong> / 12건</div>
                <div className="pd-kpi-bar"><div className="pd-kpi-fill" style={{ width: '67%' }} /></div>
              </div>
              <div className="pd-kpi">
                <div className="pd-kpi-label">예상 정산금</div>
                <div className="pd-kpi-val"><strong>1.25</strong> 억원</div>
                <div className="pd-kpi-trend up">↗ 12% 증가</div>
              </div>
            </div>
            <div className="pd-sub-label">최근 진행 내역</div>
            <div className="pd-recent">
              <div className="pd-recent-row">
                <img className="pd-av-img" src="/planner/av_1.png" alt="이민수" />
                <div className="pd-recent-info">
                  <span className="pd-recent-name">이민수</span>
                  <span className="pd-recent-desc">종신 보험 · 월 150,000원</span>
                </div>
                <span className="pd-tag orange">가입 설계</span>
              </div>
              <div className="pd-recent-row">
                <img className="pd-av-img" src="/planner/av_2.png" alt="박지영" />
                <div className="pd-recent-info">
                  <span className="pd-recent-name">박지영</span>
                  <span className="pd-recent-desc">자동차 보험 · 월 85,000원</span>
                </div>
                <span className="pd-tag blue">심사 중</span>
              </div>
            </div>
          </div>
        </div>

        {/* Card: DB 사용 현황 */}
        <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/report')}>
          <div className="pd-card-h">
            <span>DB 사용 현황</span>
          </div>
          <div className="pd-card-b">
            <div className="pd-db-container">
              <div className="pd-db-label">총 할당 DB</div>
              <div className="pd-db-num"><strong>42</strong> <span>건</span></div>
              <span className="pd-tag-sm green">↗ +5 (신규)</span>
              <div className="pd-db-coin-deco">
                <svg width="73" height="73" viewBox="0 0 55 58" fill="none">
                  <path opacity="0.4" fillRule="evenodd" clipRule="evenodd" d="M24.4553 0.0318507C19.105 0.342101 14.0345 1.33977 10.2324 2.82714C5.44789 4.69777 2.28151 7.15543 0.851929 10.115C-0.0392791 11.9552 0.000262678 11.1126 0.000262678 28.8516C0.000262678 46.5906 -0.0392791 45.7481 0.851929 47.5883C3.31872 52.6892 10.932 56.2905 21.7178 57.4585C24.4218 57.7505 30.3287 57.7505 33.0328 57.4585C38.8119 56.8319 43.2436 55.6579 47.0883 53.7325C50.4615 52.0413 52.7367 49.9882 53.8986 47.5883C54.7898 45.7481 54.7503 46.5906 54.7503 28.8516C54.7503 11.1126 54.7898 11.9552 53.8986 10.115C51.4379 5.02627 43.6847 1.35498 33.0936 0.259975C31.2777 0.0744335 26.0886 -0.0654826 24.4553 0.0318507ZM32.9111 6.3281C36.9565 6.82998 39.8643 7.51435 42.6171 8.60327C46.191 10.0207 48.6669 12.0829 48.6669 13.6433C48.6669 15.2037 46.191 17.2659 42.6171 18.6833C39.7974 19.7996 36.701 20.5114 32.4244 21.0224C30.6329 21.2383 24.1176 21.2383 22.3261 21.0224C18.0495 20.5114 14.9531 19.7996 12.1335 18.6833C8.53214 17.2538 6.07447 15.1976 6.08664 13.6159C6.0988 11.9491 8.88801 9.78039 12.9395 8.28998C15.8382 7.22539 19.5947 6.49844 24.2119 6.11214C25.4712 6.00568 31.5332 6.15473 32.9111 6.3281ZM10.2416 24.4656C13.4079 25.7005 17.1918 26.5521 21.7178 27.0419C24.4218 27.3339 30.3287 27.3339 33.0328 27.0419C38.9184 26.4061 43.3805 25.2047 47.2769 23.2154L48.6669 22.5037V25.8343C48.6669 28.5384 48.6335 29.2471 48.4814 29.606C47.5385 31.8659 43.1341 34.1989 37.5344 35.4034C33.9392 36.179 31.7461 36.3919 27.3753 36.3919C23.0044 36.3919 20.8113 36.179 17.2161 35.4034C11.6164 34.1989 7.21205 31.8659 6.26914 29.606C6.11705 29.2471 6.0836 28.5384 6.0836 25.8343V22.5037L7.47364 23.2154C8.23709 23.6048 9.48418 24.1675 10.2416 24.4656ZM10.2416 39.6739C13.4079 40.9088 17.1918 41.7605 21.7178 42.2502C24.4218 42.5422 30.3287 42.5422 33.0328 42.2502C38.9184 41.6145 43.3805 40.413 47.2769 38.4238L48.6669 37.712V41.0426C48.6669 43.7467 48.6335 44.4554 48.4814 44.8143C47.5385 47.0743 43.1341 49.4072 37.5344 50.6117C33.9392 51.3874 31.7461 51.6003 27.3753 51.6003C23.0044 51.6003 20.8113 51.3874 17.2161 50.6117C11.6164 49.4072 7.21205 47.0743 6.26914 44.8143C6.11705 44.4554 6.0836 43.7467 6.0836 41.0426V37.712L7.47364 38.4238C8.23709 38.8131 9.48418 39.3758 10.2416 39.6739Z" fill="var(--db-card-accent)"/>
                </svg>
              </div>
            </div>
            <div className="pd-db-container">
              <div className="pd-db-chart">
                <svg className="pd-donut" viewBox="0 0 120 120">
                  <circle cx="60" cy="60" r="48" fill="none" stroke="var(--border-secondary)" strokeWidth="7" opacity="0.4" />
                  <circle cx="60" cy="60" r="48" fill="none" stroke="var(--accent)" strokeWidth="7"
                    strokeDasharray="301.59" strokeDashoffset="66.35"
                    strokeLinecap="round" transform="rotate(-90 60 60)" />
                  <text x="60" y="55" textAnchor="middle" fontSize="22" fontWeight="700" fill="var(--text-primary)">78%</text>
                  <text x="60" y="72" textAnchor="middle" fontSize="11" fill="var(--text-muted)">상담률</text>
                </svg>
                <div className="pd-db-legend">
                  <div className="pd-db-leg-item"><span className="pd-dot accent" />진행중<strong>32</strong></div>
                  <div className="pd-db-leg-item"><span className="pd-dot muted" />대기/부재<strong>10</strong></div>
                  <button className="pd-action-btn">미처리 DB 확인</button>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Card: 오늘의 일정 */}
        <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/schedule')}>
          <div className="pd-card-h">
            <span>오늘의 일정</span>
            <span className="material-symbols-rounded pd-card-h-action">edit_calendar</span>
          </div>
          <div className="pd-card-b pd-sched-body">
            <div className="pd-sched highlight">
              <div className="pd-sched-time"><span className="t">09:30</span><span className="ap">AM</span></div>
              <div className="pd-sched-cnt">
                <div className="pd-sched-title">보장 분석: 종신보험</div>
                <div className="pd-sched-meta">고객: 이민수 · Zoom 화상</div>
              </div>
            </div>
            <div className="pd-sched">
              <div className="pd-sched-time"><span className="t">11:00</span><span className="ap">AM</span></div>
              <div className="pd-sched-cnt">
                <div className="pd-sched-title">신규 고객 상담</div>
                <div className="pd-sched-meta">소개: 김철수 팀장님</div>
              </div>
              <img className="pd-av-img-xs" src="/planner/av_3.png" alt="김철수" />
            </div>
            <div className="pd-sched">
              <div className="pd-sched-time"><span className="t">14:00</span><span className="ap">PM</span></div>
              <div className="pd-sched-cnt">
                <div className="pd-sched-title">지점 전략 회의</div>
                <div className="pd-sched-meta">11월 목표 달성 전략 공유</div>
              </div>
              <div className="pd-av-group">
                <img className="pd-av-img-xs" src="/planner/av_4.png" alt="" />
                <img className="pd-av-img-xs o2" src="/planner/av_5.png" alt="" />
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* ── 3. Mid 2-column ── */}
      <div className="pd-g2">
        {/* 주요 소식 & 공지 */}
        <div className="pd-card pd-news-wrap pd-card--clickable" onClick={() => navigate('/planner/notice')}>
          <div className="pd-card-h">
            <span>주요 소식 &amp; 공지</span>
          </div>
          <div className="pd-news-layout">
            <div className="pd-news-featured" style={{ backgroundImage: 'linear-gradient(180deg, var(--overlay-dark-light) 0%, var(--overlay-dark-strong) 100%), url(/planner/news_featured.png)', backgroundSize: 'cover', backgroundPosition: 'center' }}>
              <span className="pd-hot-badge">HOT NEWS</span>
              <h3>11월 보험 상품 개정 및 인수 기준 주요 변경 사항</h3>
              <p>개정된 실손보험 요율 조정과 함께 암보험 인수 기준이 완...</p>
              <div className="pd-news-fdate">
                <span className="material-symbols-rounded">calendar_today</span>
                2023.10.23
              </div>
            </div>
            <div className="pd-news-list">
              <div className="pd-news-row">
                <span className="pd-news-tag orange">뉴스</span>
                <div className="pd-news-body">
                  <div className="pd-news-title">금융소비자보호법 주요 개정 사항 요약 (필독)</div>
                  <div className="pd-news-meta">컴플라이언스팀 · 2023.10.22</div>
                </div>
              </div>
              <div className="pd-news-row">
                <span className="pd-news-tag blue">교육</span>
                <div className="pd-news-body">
                  <div className="pd-news-title">신규 설계사를 위한 화법 스킬업 과정 모집</div>
                  <div className="pd-news-meta">교육지원팀 · 2023.10.20</div>
                </div>
              </div>
              <div className="pd-news-row">
                <span className="pd-news-tag gray">일반</span>
                <div className="pd-news-body">
                  <div className="pd-news-title">10월 지점 회식 일정 및 장소 투표 요청</div>
                  <div className="pd-news-meta">총무팀 · 2023.10.19</div>
                </div>
              </div>
              <div className="pd-news-row">
                <span className="pd-news-tag purple">이벤트</span>
                <div className="pd-news-body">
                  <div className="pd-news-title">고객 감사 이벤트 당첨자 발표</div>
                  <div className="pd-news-meta">마케팅팀 · 2023.10.18</div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* 이달의 추천 보험 상품 */}
        <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
          <div className="pd-card-h">
            <span>이 달의 추천 보험 상품</span>
          </div>
          <div className="pd-card-b">
            <div className="pd-prod-tabs">
              <button className="pd-ptab active">전체보기</button>
              <button className="pd-ptab">암/건강</button>
              <button className="pd-ptab">운전자</button>
              <button className="pd-ptab">저축/연금</button>
            </div>
            <div className="pd-prod-card">
              <div className="pd-prod-top">
                <span className="pd-prod-rank">판매 1위</span>
              </div>
              <div className="pd-prod-shield">
                <svg width="146" height="151" viewBox="0 0 146 151" fill="none">
                  <g opacity="0.1">
                    <path d="M73.0047 86.3081L90.1223 89.9465L93.1544 75.6819L107.419 78.7139L111.057 61.5963L96.7928 58.5643L99.8249 44.2996L82.7073 40.6612L79.6752 54.9258L65.4106 51.8938L61.7721 69.0113L76.0368 72.0434L73.0047 86.3081ZM73.6802 125.215C61.1691 119.077 51.8686 109.174 45.7789 95.5047C39.6892 81.8357 38.1805 67.7738 41.253 53.3189L48.6512 18.5132L97.9366 11.0981L139.945 37.9183L132.547 72.724C129.474 87.1789 122.377 99.4115 111.254 109.422C100.131 119.432 87.6062 124.697 73.6802 125.215ZM76.2271 113.233C86.7843 112.197 96.2968 107.659 104.765 99.6189C113.232 91.5787 118.689 81.8052 121.135 70.2984L126.866 43.3382L95.3593 23.2231L58.3953 28.7844L52.6647 55.7446C50.2189 67.2514 51.2287 78.3994 55.6942 89.1886C60.1597 99.9778 67.004 107.993 76.2271 113.233Z" fill="white"/>
                  </g>
                </svg>
              </div>
              <h3 className="pd-prod-name">시그니처 암보험<br />(갱신형) Type A</h3>
              <p className="pd-prod-desc">표적항암 약물허가 치료비 최대 1억 보장 및 진단비 즉시 지급</p>
              <button className="pd-prod-cta">상세 설계 확인 <span style={{ marginLeft: 4 }}>→</span></button>
            </div>
            <div className="pd-dots">
              <span className="pd-dot-i active" />
              <span className="pd-dot-i" />
              <span className="pd-dot-i" />
            </div>
          </div>
        </div>
      </div>

      {/* ── 4. Bottom 2-column ── */}
      <div className="pd-g2b">
        {/* 이달의 추천 교육 영상 */}
        <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/education')}>
          <div className="pd-card-h">
            <span>이달의 추천 교육 영상</span>
            <div className="pd-nav-arrows">
              <button className="pd-arr-btn"><span className="material-symbols-rounded">chevron_left</span></button>
              <button className="pd-arr-btn"><span className="material-symbols-rounded">chevron_right</span></button>
            </div>
          </div>
          <div className="pd-card-b">
            <div className="pd-vid-grid">
              <div className="pd-vid-card">
                <div className="pd-vid-thumb" style={{ backgroundImage: 'linear-gradient(180deg, rgba(0,0,0,0.1) 0%, var(--overlay-dark-medium) 100%), url(/planner/video_1.png)', backgroundSize: 'cover', backgroundPosition: 'center' }}>
                  <div className="pd-play"><span className="material-symbols-rounded">play_arrow</span></div>
                  <span className="pd-vid-dur">12:45</span>
                </div>
                <div className="pd-vid-info">
                  <div className="pd-vid-tags">
                    <span className="pd-ntag blue">상품 교육</span>
                    <span className="pd-vid-date">2023.10.20</span>
                  </div>
                  <h4>11월 개정 실손보험 핵심 판매 포인트 정리</h4>
                  <p>변경된 약관 상세 설명 및 고객 응대 시 주의해야 할 필수 체크리스트를 ...</p>
                  <div className="pd-vid-author">
                    <img className="pd-av-img-xs" src="/planner/av_vid_1.png" alt="김태영" />
                    <span>김태영 전문강사</span>
                  </div>
                </div>
              </div>
              <div className="pd-vid-card">
                <div className="pd-vid-thumb" style={{ backgroundImage: 'linear-gradient(180deg, rgba(0,0,0,0.1) 0%, var(--overlay-dark-medium) 100%), url(/planner/video_2.png)', backgroundSize: 'cover', backgroundPosition: 'center' }}>
                  <div className="pd-play"><span className="material-symbols-rounded">play_arrow</span></div>
                  <span className="pd-vid-dur">08:20</span>
                </div>
                <div className="pd-vid-info">
                  <div className="pd-vid-tags">
                    <span className="pd-ntag orange">영업 스킬</span>
                    <span className="pd-vid-date">2023.10.18</span>
                  </div>
                  <h4>거절 처리를 기회로 바꾸는 3단계 화법</h4>
                  <p>고객의 거절 유형별 대응 스크립트와 실제 상담 성공 사례 분석.</p>
                  <div className="pd-vid-author">
                    <img className="pd-av-img-xs" src="/planner/av_vid_2.png" alt="이수진" />
                    <span>이수진 마스터</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* DB 스토어 */}
        <div className="pd-card pd-card--clickable" onClick={() => navigate('/planner/db-store')}>
          <div className="pd-card-h">
            <span>DB 스토어</span>
            <span className="material-symbols-rounded pd-card-h-arrow">chevron_right</span>
          </div>
          <div className="pd-card-b pd-store-body">
            <div className="pd-st-points">
              <div className="pd-st-points-left">
                <div className="pd-st-points-label">보유 포인트</div>
                <div className="pd-st-points-val">25,000 <span>P</span></div>
              </div>
              <button className="pd-st-charge">충전하기</button>
            </div>
            <div className="pd-st-list">
              <div className="pd-st-item">
                <div className="pd-st-item-ic orange"><ShieldCrossIcon size={20} /></div>
                <div className="pd-st-item-info">
                  <div className="pd-st-item-name">3040 암보험 타겟 DB</div>
                  <div className="pd-st-item-desc">최근 3일 이내 상담 희망</div>
                </div>
                <div className="pd-st-item-right">
                  <div className="pd-st-item-price">5,000 P</div>
                  <span className="pd-st-tag hot">HOT</span>
                </div>
              </div>
              <div className="pd-st-item">
                <div className="pd-st-item-ic blue"><VehicleCarIcon size={20} /></div>
                <div className="pd-st-item-info">
                  <div className="pd-st-item-name">운전자보험 만기 임박</div>
                  <div className="pd-st-item-desc">지역: 서울/경기권</div>
                </div>
                <div className="pd-st-item-right">
                  <div className="pd-st-item-price">3,500 P</div>
                  <span className="pd-st-tag rec">추천</span>
                </div>
              </div>
              <div className="pd-st-item">
                <div className="pd-st-item-ic purple"><PiggyBankIcon size={20} /></div>
                <div className="pd-st-item-info">
                  <div className="pd-st-item-name">연금저축 관심 고객</div>
                  <div className="pd-st-item-desc">소득 수준 상위 20%</div>
                </div>
                <div className="pd-st-item-right">
                  <div className="pd-st-item-price">8,000 P</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* ── Chatbot FAB ── */}
      <button className="pd-chatbot-fab">
        <span className="material-symbols-rounded">smart_toy</span>
      </button>
      </div>
    </div>
  );
}
