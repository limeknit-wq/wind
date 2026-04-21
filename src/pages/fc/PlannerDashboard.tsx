import { useAuth } from '../../contexts/AuthContext';

export default function PlannerDashboard() {
  const { user } = useAuth();
  const userName = user?.name || '김사라';
  const today = new Date();
  const month = today.getMonth() + 1;
  const day = today.getDate();

  return (
    <div className="pd">
      {/* ── 1. Greeting bar ── */}
      <div className="pd-greet">
        <div>
          <h1 className="pd-greet-title">반갑습니다, <strong>{userName}님</strong></h1>
          <p className="pd-greet-sub">
            오늘도 힘차게 시작하세요! <span className="pd-hl">{month}월 {day}일</span> 업무 현황입니다.
          </p>
        </div>
        <div className="pd-greet-right">
          <div className="pd-search">
            <span className="material-symbols-rounded">search</span>
            <input type="text" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="pd-noti">
            <span className="material-symbols-rounded">notifications_none</span>
          </button>
        </div>
      </div>

      {/* ── 2. Top 3-column ── */}
      <div className="pd-g3">
        {/* Card: 설계 및 계약 진행 현황 */}
        <div className="pd-card">
          <div className="pd-card-h">
            <span className="material-symbols-rounded">description</span>
            <span>설계 및 계약 진행 현황</span>
            <button className="pd-h-link">전체보기&gt;</button>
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
                <div className="pd-kpi-trend up">↑ 12% 증가</div>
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
                <span className="pd-tag green">가입 설계</span>
              </div>
              <div className="pd-recent-row">
                <img className="pd-av-img" src="/planner/av_2.png" alt="박지영" />
                <div className="pd-recent-info">
                  <span className="pd-recent-name">박지영</span>
                  <span className="pd-recent-desc">자동차 보험 · 월 85,000원</span>
                </div>
                <span className="pd-tag purple">심사 중</span>
              </div>
            </div>
          </div>
        </div>

        {/* Card: DB 사용 현황 */}
        <div className="pd-card">
          <div className="pd-card-h">
            <span className="material-symbols-rounded">database</span>
            <span>DB 사용 현황</span>
            <button className="pd-h-link">리포트&gt;</button>
          </div>
          <div className="pd-card-b">
            <div className="pd-db-top">
              <div>
                <div className="pd-db-label">총 할당 DB</div>
                <div className="pd-db-num"><strong>42</strong> <span>건</span></div>
                <span className="pd-tag-sm green">↗ +5 (신규)</span>
              </div>
              <button className="pd-icon-btn">
                <span className="material-symbols-rounded">refresh</span>
              </button>
            </div>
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
              </div>
            </div>
              <button className="pd-action-btn">미처리 DB 확인</button>
              <a className="pd-report-link">전체 리포트 확인하기 →</a>
          </div>
        </div>

        {/* Card: 오늘의 일정 */}
        <div className="pd-card">
          <div className="pd-card-h">
            <span className="material-symbols-rounded">event</span>
            <span>오늘의 일정</span>
            <button className="pd-icon-btn-sm"><span className="material-symbols-rounded">add</span></button>
          </div>
          <div className="pd-card-b pd-sched-body">
            <div className="pd-date-nav">
              <span className="pd-date-arr">◀</span>
              <span className="pd-date-text">2023년 10월 24일</span>
              <span className="pd-date-arr">▶</span>
            </div>
            <div className="pd-sched highlight">
              <div className="pd-sched-time"><span className="t">09:30</span><span className="ap">AM</span></div>
              <div className="pd-sched-cnt">
                <div className="pd-sched-title">보장 분석: 종신보험</div>
                <div className="pd-sched-meta">고객: 이민수 · Zoom 화상</div>
                <button className="pd-sched-btn">참여하기</button>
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
        <div className="pd-sec">
          <div className="pd-sec-h">
            <span className="material-symbols-rounded">local_fire_department</span>
            <h2>주요 소식 &amp; 공지</h2>
            <button className="pd-sec-link">전체보기</button>
          </div>
          <div className="pd-card pd-news-wrap">
            <div className="pd-news-layout">
              <div className="pd-news-featured" style={{ backgroundImage: 'linear-gradient(180deg, rgba(0,0,0,0.15) 0%, rgba(0,0,0,0.75) 100%), url(/planner/news_featured.png)', backgroundSize: 'cover', backgroundPosition: 'center' }}>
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
                  <span className="pd-ntag blue">뉴스</span>
                  <div className="pd-news-body">
                    <div className="pd-news-title">금융소비자보호법 주요 개정 사항 요약 (필독)</div>
                    <div className="pd-news-meta">컴플라이언스팀 · 2023.10.22</div>
                  </div>
                </div>
                <div className="pd-news-row">
                  <span className="pd-ntag green">교육</span>
                  <div className="pd-news-body">
                    <div className="pd-news-title">신규 설계사를 위한 화법 스킬업 과정 모집</div>
                    <div className="pd-news-meta">교육지원팀 · 2023.10.20</div>
                  </div>
                </div>
                <div className="pd-news-row">
                  <span className="pd-ntag gray">일반</span>
                  <div className="pd-news-body">
                    <div className="pd-news-title">10월 지점 회식 일정 및 장소 투표 요청</div>
                    <div className="pd-news-meta">총무팀 · 2023.10.19</div>
                  </div>
                </div>
                <div className="pd-news-row">
                  <span className="pd-ntag orange">이벤트</span>
                  <div className="pd-news-body">
                    <div className="pd-news-title">고객 감사 이벤트 당첨자 발표</div>
                    <div className="pd-news-meta">마케팅팀 · 2023.10.18</div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* 이달의 추천 보험 상품 */}
        <div className="pd-sec">
          <div className="pd-sec-h">
            <span className="material-symbols-rounded">auto_awesome</span>
            <h2>이 달의 추천 보험 상품</h2>
          </div>
          <div className="pd-card">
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
                  <span className="pd-prod-dot-red" />
                </div>
                <div className="pd-prod-shield">
                  <span className="material-symbols-rounded">shield</span>
                </div>
                <h3 className="pd-prod-name">시그니처 암보험<br />(갱신형) Type A</h3>
                <p className="pd-prod-desc">표적항암 약물허가 치료비 최대 1억 보장 및 진단비 즉시 지급</p>
                <button className="pd-prod-cta">상세 설계 확인</button>
              </div>
              <div className="pd-dots">
                <span className="pd-dot-i active" />
                <span className="pd-dot-i" />
                <span className="pd-dot-i" />
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* ── 4. Bottom 2-column ── */}
      <div className="pd-g2">
        {/* 이달의 추천 교육 영상 */}
        <div className="pd-sec">
          <div className="pd-sec-h">
            <span className="material-symbols-rounded">play_circle</span>
            <h2>이달의 추천 교육 영상</h2>
            <div className="pd-nav-arrows">
              <button className="pd-arr-btn"><span className="material-symbols-rounded">chevron_left</span></button>
              <button className="pd-arr-btn"><span className="material-symbols-rounded">chevron_right</span></button>
            </div>
          </div>
          <div className="pd-vid-grid">
            <div className="pd-vid-card">
              <div className="pd-vid-thumb" style={{ backgroundImage: 'linear-gradient(180deg, rgba(0,0,0,0.1) 0%, rgba(0,0,0,0.4) 100%), url(/planner/video_1.png)', backgroundSize: 'cover', backgroundPosition: 'center' }}>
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
              <div className="pd-vid-thumb" style={{ backgroundImage: 'linear-gradient(180deg, rgba(0,0,0,0.1) 0%, rgba(0,0,0,0.4) 100%), url(/planner/video_2.png)', backgroundSize: 'cover', backgroundPosition: 'center' }}>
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

        {/* DB 스토어 */}
        <div className="pd-sec">
          <div className="pd-sec-h">
            <span className="material-symbols-rounded">storefront</span>
            <h2>DB 스토어</h2>
            <button className="pd-sec-link">스토어 바로가기&gt;</button>
          </div>
          <div className="pd-card">
            <div className="pd-card-b pd-store-body">
              <div className="pd-st-points">
                <div className="pd-st-points-left">
                  <div className="pd-st-points-icon"><span className="material-symbols-rounded">account_circle</span></div>
                  <div>
                    <div className="pd-st-points-label">보유 포인트</div>
                    <div className="pd-st-points-val">25,000 <span>P</span></div>
                  </div>
                </div>
                <button className="pd-st-charge">충전하기</button>
              </div>
              <div className="pd-st-list">
                <div className="pd-st-item">
                  <div className="pd-st-item-ic red"><span className="material-symbols-rounded">my_location</span></div>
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
                  <div className="pd-st-item-ic blue"><span className="material-symbols-rounded">directions_car</span></div>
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
                  <div className="pd-st-item-ic green"><span className="material-symbols-rounded">savings</span></div>
                  <div className="pd-st-item-info">
                    <div className="pd-st-item-name">연금저축 관심 고객</div>
                    <div className="pd-st-item-desc">소득 수준 상위 20%</div>
                  </div>
                  <div className="pd-st-item-right">
                    <div className="pd-st-item-price">8,000 P</div>
                  </div>
                </div>
              </div>
              <button className="pd-st-fab">
                <span className="material-symbols-rounded">add</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
