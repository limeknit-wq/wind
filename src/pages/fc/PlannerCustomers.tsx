import { useState } from 'react';
import {
  BrainIcon,
  CalendarIcon,
  ChevronDownIcon as SharedChevronDownIcon,
  CopyIcon,
  ExternalLinkIcon,
  LightbulbIcon,
  RecommendScriptIcon,
  SparklesIcon,
  AutoScheduleIcon,
  TrashIcon,
  XIcon,
} from '../../components/shared/icons';

/* ── Types ── */
interface Customer {
  id: number;
  status: 'active' | 'inactive';
  name: string;
  registeredAt: string;
  phone: string;
  address: string;
  dbType: string;
  manager: string;
  consultDate: string;
}

/* ── Static Data ── */
const CUSTOMERS: Customer[] = [
  { id: 1, status: 'active', name: '윤지혜', registeredAt: '2025-12-01 11:43', phone: '010-6678-2608', address: '경기 의정부시 호암로 256 신일유토빌 113동 102호', dbType: '지문적성', manager: '양예지', consultDate: '2025-12-01 11:43' },
  { id: 2, status: 'active', name: '박준서', registeredAt: '2025-11-28 09:15', phone: '010-3421-8897', address: '서울 강남구 테헤란로 152 (역삼동)', dbType: '암보험', manager: '김민재', consultDate: '2025-11-30 14:00' },
  { id: 3, status: 'active', name: '이소연', registeredAt: '2025-11-25 16:32', phone: '010-9812-3305', address: '인천 남동구 구월동 1234 (구월아이파크)', dbType: '운전자보험', manager: '양예지', consultDate: '2025-11-27 10:30' },
  { id: 4, status: 'active', name: '최도현', registeredAt: '2025-11-20 13:22', phone: '010-5523-7741', address: '부산 해운대구 센텀중앙로 55 (우동)', dbType: '종신보험', manager: '이지훈', consultDate: '2025-11-22 15:00' },
  { id: 5, status: 'active', name: '한수진', registeredAt: '2025-11-18 11:05', phone: '010-2234-6690', address: '대전 유성구 대학로 99 (궁동)', dbType: '지문적성', manager: '김민재', consultDate: '2025-11-20 09:00' },
];

const FILTER_CHIPS = ['전체 고객', '정상 계약', '보상 진행 중', '수납 대기'] as const;
type FilterChip = (typeof FILTER_CHIPS)[number];

const TOTAL_COUNT = 1248;

type CustomerDetailTab = 'consult' | 'memo' | 'admin';

/* ── Sub-components ── */
function SearchIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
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

function MoonIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </svg>
  );
}

function ChevronDownIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="6 9 12 15 18 9" />
    </svg>
  );
}

function ChevronLeftIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="15 18 9 12 15 6" />
    </svg>
  );
}

function ChevronRightIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="9 18 15 12 9 6" />
    </svg>
  );
}

function DownloadIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
      <polyline points="7 10 12 15 17 10" />
      <line x1="12" y1="15" x2="12" y2="3" />
    </svg>
  );
}

function UploadIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
      <polyline points="17 8 12 3 7 8" />
      <line x1="12" y1="3" x2="12" y2="15" />
    </svg>
  );
}

function CustomerDetailModal({
  open,
  customer,
  activeTab,
  onChangeTab,
  onClose,
}: {
  open: boolean;
  customer: Customer | null;
  activeTab: CustomerDetailTab;
  onChangeTab: (tab: CustomerDetailTab) => void;
  onClose: () => void;
}) {
  if (!open || !customer) return null;

  const tabBtnClass = (tab: CustomerDetailTab) => `fcc-modal-tab${activeTab === tab ? ' fcc-modal-tab--active' : ''}`;

  return (
    <div
      className="fcc-modal-overlay"
      role="dialog"
      aria-modal="true"
      aria-label="고객 상세 정보"
      onMouseDown={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
      onKeyDown={(e) => {
        if (e.key === 'Escape') onClose();
      }}
      tabIndex={-1}
    >
      <div className="fcc-modal">
        <div className="fcc-modal-header">
          <div className="fcc-modal-title">고객 상세 정보</div>
          <button className="fcc-modal-close" type="button" aria-label="닫기" onClick={onClose}>
            <XIcon size={18} />
          </button>
        </div>

        <div className="fcc-modal-body">
          <aside className="fcc-modal-aside">
            <div className="fcc-modal-profile">
              <div className="fcc-modal-avatar" aria-hidden="true" />
              <div className="fcc-modal-profile-text">
                <div className="fcc-modal-name">{customer.name}</div>
                <div className="fcc-modal-sub">42세 (남성) • 대기업 직장인</div>
                <div className="fcc-modal-tags">
                  <span className="fcc-modal-tag">#건강관심</span>
                  <span className="fcc-modal-tag">#자녀2명</span>
                </div>
              </div>
            </div>

            <div className="fcc-modal-kv">
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">등록일</div>
                <div className="fcc-modal-kv-value">{customer.registeredAt}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">휴대전화</div>
                <div className="fcc-modal-kv-value">{customer.phone}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">이메일</div>
                <div className="fcc-modal-kv-value">kim.cs@example.com</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">주소</div>
                <div className="fcc-modal-kv-value">{customer.address}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">DB 유형</div>
                <div className="fcc-modal-kv-value">
                  <span className="fcc-db-badge">{customer.dbType}</span>
                </div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">상담사</div>
                <div className="fcc-modal-kv-value">{customer.manager} FC</div>
              </div>
              <div className="fcc-modal-divider" />
              <div className="fcc-modal-field">
                <div className="fcc-modal-field-label">차기 상담 일정</div>
                <div className="fcc-modal-field-input">
                  <span className="fcc-modal-field-placeholder">연도-월-일 --:--</span>
                <span className="fcc-modal-field-icon">
                  <CalendarIcon size={18} />
                </span>
                </div>
              </div>
              <div className="fcc-modal-field">
                <div className="fcc-modal-field-label">관리자 전달사항</div>
                <div className="fcc-modal-field-textarea">
                  &lt;지문적성 DB&gt;{'\n\n'}2025-12-01{'\n'}관리자 코멘트(조회전용)
                </div>
              </div>
              <div className="fcc-modal-field">
                <div className="fcc-modal-field-label">변경이력</div>
                <div className="fcc-modal-field-muted">이력이 없습니다.</div>
              </div>
            </div>
          </aside>

          <section className="fcc-modal-main">
            {/* Top filter row */}
            <div className="fcc-modal-filterbar">
              <div className="fcc-modal-filter">
                <div className="fcc-modal-filter-label">진행 단계</div>
                <button className="fcc-modal-select" type="button">
                  <span>접수</span>
                  <span className="fcc-modal-select-icon">
                    <SharedChevronDownIcon size={18} />
                  </span>
                </button>
              </div>
              <div className="fcc-modal-filter">
                <div className="fcc-modal-filter-label">세부 상태</div>
                <button className="fcc-modal-select" type="button">
                  <span>취소</span>
                  <span className="fcc-modal-select-icon">
                    <SharedChevronDownIcon size={18} />
                  </span>
                </button>
              </div>
              <div className="fcc-modal-filter">
                <div className="fcc-modal-filter-label">DB 유형</div>
                <button className="fcc-modal-select" type="button">
                  <span>{customer.dbType}</span>
                  <span className="fcc-modal-select-icon">
                    <SharedChevronDownIcon size={18} />
                  </span>
                </button>
              </div>
              <button className="fcc-modal-url-btn" type="button">
                URL
                <ExternalLinkIcon size={18} />
              </button>
            </div>

            {/* 2x2 grid */}
            <div className="fcc-modal-grid">
              <div className="fcc-modal-panel-card fcc-modal-panel-card--gradient">
                <div className="fcc-modal-card-head">
                  <div className="fcc-modal-card-head-left">
                    <span className="fcc-modal-card-icon">
                      <SparklesIcon size={16} />
                    </span>
                    <div className="fcc-modal-card-title">AI 실시간 코칭</div>
                  </div>
                  <div className="fcc-modal-pill">Live Analysis</div>
                </div>

                <div className="fcc-modal-coach-list">
                  <div className="fcc-modal-coach-item">
                    <span className="fcc-modal-coach-dot">
                      <LightbulbIcon size={18} />
                    </span>
                    <div>
                      <div className="fcc-modal-coach-title">암보험 니즈 자극 필요</div>
                      <div className="fcc-modal-coach-desc">최근 건강검진 결과에서 간 수치 상승이 확인되었습니다. 이를 언급하며 관련 보장을 제안하세요.</div>
                    </div>
                  </div>
                  <div className="fcc-modal-coach-item">
                    <span className="fcc-modal-coach-dot">
                      <BrainIcon size={18} />
                    </span>
                    <div>
                      <div className="fcc-modal-coach-title">가족력 확인</div>
                      <div className="fcc-modal-coach-desc">부모님의 고혈압 이력이 있습니다. 유전적 요인을 강조하여 사전 대비를 유도하세요.</div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="fcc-modal-panel-card">
                <div className="fcc-modal-card-head">
                  <div className="fcc-modal-card-head-left">
                    <span className="fcc-modal-card-icon">
                      <RecommendScriptIcon size={18} />
                    </span>
                    <div className="fcc-modal-card-title">추천 스크립트</div>
                  </div>
                  <button
                    type="button"
                    className="fcc-modal-copy-btn"
                    onClick={() => navigator.clipboard?.writeText('고객님, 지난번 건강검진 결과는 확인해보셨나요? ...')}
                  >
                    <CopyIcon size={16} />
                    복사
                  </button>
                </div>
                <div className="fcc-modal-script-box">
                  고객님, 지난번 건강검진 결과는 확인해보셨나요? 특히 40대부터는 간 건강 관리가 필수적인데,
                  이번 기회에 부족한 보장을 점검해 보시는 건 어떨까요? 제가 준비한 맞춤 플랜을 5분만 설명드리고 싶습니다.
                </div>
              </div>

              <div className="fcc-modal-panel-card">
                <div className="fcc-modal-card-head fcc-modal-card-head--spaced">
                  <div className="fcc-modal-card-head-left">
                    <span className="fcc-modal-card-icon">
                      <AutoScheduleIcon size={18} />
                    </span>
                    <div className="fcc-modal-card-title">자동 관리 일정</div>
                  </div>
                  <button type="button" className="fcc-modal-link-btn">
                    전체보기
                  </button>
                </div>

                <div className="fcc-modal-timeline">
                  <div className="fcc-modal-timeline-item fcc-modal-timeline-item--active">
                    <div className="fcc-modal-timeline-dot" />
                    <div className="fcc-modal-timeline-content">
                      <div className="fcc-modal-timeline-date">오늘 14:00 (예정)</div>
                      <div className="fcc-modal-timeline-title">정기 안부 전화</div>
                      <div className="fcc-modal-timeline-sub">스크립트 #3 활용 권장</div>
                    </div>
                  </div>
                  <div className="fcc-modal-timeline-item">
                    <div className="fcc-modal-timeline-dot" />
                    <div className="fcc-modal-timeline-content">
                      <div className="fcc-modal-timeline-date">10월 28일 (월)</div>
                      <div className="fcc-modal-timeline-title">보험료 납입 안내 문자 발송</div>
                      <div className="fcc-modal-timeline-sub">시스템 자동 발송 예정</div>
                    </div>
                  </div>
                  <div className="fcc-modal-timeline-item">
                    <div className="fcc-modal-timeline-dot" />
                    <div className="fcc-modal-timeline-content">
                      <div className="fcc-modal-timeline-date">11월 05일 (화)</div>
                      <div className="fcc-modal-timeline-title">생일 축하 메시지</div>
                      <div className="fcc-modal-timeline-sub">쿠폰 포함 발송</div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="fcc-modal-panel-card">
                <div className="fcc-modal-tabs" role="tablist" aria-label="고객 상세 탭">
                  <button type="button" className={tabBtnClass('consult')} role="tab" aria-selected={activeTab === 'consult'} onClick={() => onChangeTab('consult')}>
                    상담 이력
                  </button>
                  <button type="button" className={tabBtnClass('memo')} role="tab" aria-selected={activeTab === 'memo'} onClick={() => onChangeTab('memo')}>
                    메모
                  </button>
                  <button type="button" className={tabBtnClass('admin')} role="tab" aria-selected={activeTab === 'admin'} onClick={() => onChangeTab('admin')}>
                    관리자 코멘트
                  </button>
                </div>

                <div className="fcc-modal-panel" role="tabpanel">
                  {activeTab === 'consult' ? (
                    <div className="fcc-modal-panel-inner">
                      <div className="fcc-modal-consult-box">
                        <div className="fcc-modal-card-pre">
                          &lt;환급금 DB&gt;{'\n\n'}
                          2025-11-10{'\n\n'}
                          ■ 이 름 : {customer.name}{'\n'}
                          ■ 연락처 : {customer.phone}{'\n'}
                          ■ 방문주소: {customer.address}{'\n'}
                          ■ 특이사항: 날짜는 상관없고 오후 자택근처카페 방문 희망 / 담당자 일정 조율차 연락드리겠다 함
                        </div>
                      </div>
                      <div className="fcc-modal-actions">
                        <button type="button" className="fcc-modal-btn fcc-modal-btn--ghost">
                          타임스탬프 추가
                        </button>
                        <button type="button" className="fcc-modal-btn fcc-modal-btn--primary">
                          저장
                        </button>
                      </div>
                    </div>
                  ) : activeTab === 'memo' ? (
                    <div className="fcc-modal-panel-inner">
                      <div className="fcc-modal-memo-list">
                        <div className="fcc-modal-memo-row">
                          <div className="fcc-modal-memo-text">
                            기존 암보험 보장 범위에 대해 문의하심. 표적항암약물 허가 치료비 특약 추가 제안하였고, 긍정적인 반응 보임. 다음 통화 시 상세 견적서 안내하기로 함.
                          </div>
                          <div className="fcc-modal-memo-date">2024. 10. 18 10:15</div>
                          <button className="fcc-modal-trash" type="button" aria-label="삭제">
                            <TrashIcon size={18} />
                          </button>
                        </div>
                        <div className="fcc-modal-memo-row">
                          <div className="fcc-modal-memo-text">해피콜 시도, 전화 연결 안됨. 부재중 문자 남김.</div>
                          <div className="fcc-modal-memo-date">2024. 10. 18 10:15</div>
                          <button className="fcc-modal-trash" type="button" aria-label="삭제">
                            <TrashIcon size={18} />
                          </button>
                        </div>
                      </div>

                      <div className="fcc-modal-input-row">
                        <input className="fcc-modal-input" placeholder="메모를 입력해주세요." />
                        <button type="button" className="fcc-modal-btn fcc-modal-btn--primary">
                          저장
                        </button>
                      </div>
                    </div>
                  ) : (
                    <div className="fcc-modal-panel-inner">
                      <div className="fcc-modal-admin-note">
                        &lt;지문적성 DB&gt;{'\n\n'}2025-12-01{'\n'}관리자 코멘트(조회전용)
                      </div>
                    </div>
                  )}
                </div>
              </div>
            </div>
          </section>
        </div>
      </div>
    </div>
  );
}

/* ── Main Component ── */
export default function PlannerCustomers() {
  const [activeChip, setActiveChip] = useState<FilterChip>('전체 고객');
  const [searchValue, setSearchValue] = useState('');
  const [currentPage, setCurrentPage] = useState(1);
  const totalPages = 12;

  const displayedPages = [1, 2, 3, null, totalPages] as (number | null)[];

  const [detailOpen, setDetailOpen] = useState(false);
  const [detailCustomer, setDetailCustomer] = useState<Customer | null>(null);
  const [detailTab, setDetailTab] = useState<CustomerDetailTab>('consult');

  const openDetail = (customer: Customer, tab: CustomerDetailTab) => {
    setDetailCustomer(customer);
    setDetailTab(tab);
    setDetailOpen(true);
  };

  const closeDetail = () => {
    setDetailOpen(false);
  };

  return (
    <div className="fcc-page">
      <CustomerDetailModal
        open={detailOpen}
        customer={detailCustomer}
        activeTab={detailTab}
        onChangeTab={setDetailTab}
        onClose={closeDetail}
      />

      {/* ── Chatbot FAB ── */}
      <button className="fcc-chatbot-fab" aria-label="챗봇 열기">
        <img src="/customers/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <div className="fcc-topheader">
        <div className="fcc-breadcrumb">
          <span className="fcc-breadcrumb-home">홈</span>
          <span className="fcc-breadcrumb-sep">/</span>
          <span className="fcc-breadcrumb-current">AI영업지원</span>
        </div>
        <div className="fcc-topheader-right">
          <div className="fcc-search-wrap">
            <span className="fcc-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcc-icon-btn" aria-label="알림">
            <BellIcon />
          </button>
          <button className="fcc-icon-btn" aria-label="다크모드">
            <MoonIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcc-content">
        {/* Page header */}
        <div className="fcc-page-header">
          <div className="fcc-page-header-left">
            <h1 className="fcc-title">AI영업지원</h1>
            <p className="fcc-subtitle">
              고객별 계약 현황과 생애주기 이벤트를 AI 기반으로 한 곳에서 파악하고, 다음 액션을 추천받으세요.
            </p>
          </div>
          <button className="fcc-register-btn">
            <span className="fcc-register-btn-plus">+</span>
            고객 등록
          </button>
        </div>

        {/* ── Filter / Search bar ── */}
        <div className="fcc-filter-bar">
          <div className="fcc-filter-top">
            <div className="fcc-filter-search-wrap">
              <span className="fcc-filter-search-icon"><SearchIcon /></span>
              <input
                type="text"
                className="fcc-filter-search-input"
                placeholder="이름, 증권번호, 전화번호 검색..."
                value={searchValue}
                onChange={(e) => setSearchValue(e.target.value)}
              />
            </div>
            <div className="fcc-filter-actions">
              <button className="fcc-excel-btn fcc-excel-btn--download">
                <DownloadIcon />
                엑셀 다운로드
              </button>
              <button className="fcc-excel-btn fcc-excel-btn--upload">
                <UploadIcon />
                엑셀 업로드
              </button>
            </div>
          </div>
          <div className="fcc-filter-bottom">
            <div className="fcc-chips">
              {FILTER_CHIPS.map((chip) => (
                <button
                  key={chip}
                  className={`fcc-chip${activeChip === chip ? ' fcc-chip--active' : ''}`}
                  onClick={() => setActiveChip(chip)}
                >
                  {chip}
                </button>
              ))}
            </div>
            <div className="fcc-dropdowns">
              <button className="fcc-dropdown">
                계약 상태
                <ChevronDownIcon />
              </button>
              <button className="fcc-dropdown">
                담당자 선택
                <ChevronDownIcon />
              </button>
            </div>
          </div>
        </div>

        {/* ── Table ── */}
        <div className="fcc-table-wrap">
          <table className="fcc-table">
            <thead>
              <tr>
                <th className="fcc-th">상태</th>
                <th className="fcc-th">고객명</th>
                <th className="fcc-th">등록일</th>
                <th className="fcc-th">연락처</th>
                <th className="fcc-th fcc-th--wide">주소</th>
                <th className="fcc-th">DB 유형</th>
                <th className="fcc-th">진행(대)</th>
                <th className="fcc-th">진행(소)</th>
                <th className="fcc-th">담당자</th>
                <th className="fcc-th">상담일</th>
                <th className="fcc-th">관리</th>
              </tr>
            </thead>
            <tbody>
              {CUSTOMERS.map((customer) => (
                <tr
                  key={customer.id}
                  className="fcc-tr"
                  onClick={() => openDetail(customer, 'consult')}
                >
                  <td className="fcc-td">
                    <div className="fcc-status-icons">
                      <span className="material-symbols-rounded fcc-status-star">star</span>
                      <span className="material-symbols-rounded fcc-status-check">check_circle</span>
                    </div>
                  </td>
                  <td className="fcc-td fcc-td--name">{customer.name}</td>
                  <td className="fcc-td fcc-td--mono">{customer.registeredAt}</td>
                  <td className="fcc-td fcc-td--mono">{customer.phone}</td>
                  <td className="fcc-td fcc-td--address" title={customer.address}>
                    {customer.address}
                  </td>
                  <td className="fcc-td">
                    <span className="fcc-db-badge">{customer.dbType}</span>
                  </td>
                  <td className="fcc-td fcc-td--center">—</td>
                  <td className="fcc-td fcc-td--center">—</td>
                  <td className="fcc-td">{customer.manager}</td>
                  <td className="fcc-td fcc-td--mono">{customer.consultDate}</td>
                  <td className="fcc-td fcc-td--center">
                    <div className="fcc-row-actions" onClick={(e) => e.stopPropagation()}>
                      <button className="fcc-row-action-btn" type="button" onClick={() => openDetail(customer, 'consult')}>
                        상담이력
                      </button>
                      <button className="fcc-row-action-btn" type="button" onClick={() => openDetail(customer, 'memo')}>
                        메모
                      </button>
                      <button className="fcc-delete-btn" type="button" aria-label="삭제">
                        <TrashIcon size={18} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {/* Table footer */}
          <div className="fcc-table-footer">
            <span className="fcc-total-label">
              전체 <strong>{TOTAL_COUNT.toLocaleString()}명</strong>의 고객 중{' '}
              <strong>1 - {CUSTOMERS.length}명</strong> 표시
            </span>
            <div className="fcc-pagination">
              <button
                className="fcc-page-btn fcc-page-btn--nav"
                onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                disabled={currentPage === 1}
              >
                <ChevronLeftIcon />
              </button>
              {displayedPages.map((page, idx) =>
                page === null ? (
                  <span key={`ellipsis-${idx}`} className="fcc-page-ellipsis">
                    ...
                  </span>
                ) : (
                  <button
                    key={page}
                    className={`fcc-page-btn${currentPage === page ? ' fcc-page-btn--active' : ''}`}
                    onClick={() => setCurrentPage(page)}
                  >
                    {page}
                  </button>
                )
              )}
              <button
                className="fcc-page-btn fcc-page-btn--nav"
                onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                disabled={currentPage === totalPages}
              >
                <ChevronRightIcon />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
