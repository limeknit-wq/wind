import { useState } from 'react';

/* ── Types ── */
type SettingsTab = '프로필 관리' | '결제 및 자산 관리' | '앱 환경 설정';
type PaymentFilter = '전체' | '포인트 사용' | 'DB 스토어' | '교육/특강';
type ThemeMode = 'dark' | 'light';
type FontSize = 'small' | 'medium' | 'large';

interface ProfileForm {
  name: string;
  deptPosition: string;
  phone: string;
  email: string;
  bio: string;
}

interface PaymentItem {
  iconSrc: string;
  name: string;
  date: string;
  status: string;
  statusType: 'pending' | 'completed';
  amount: string;
}

const SETTINGS_TABS: SettingsTab[] = ['프로필 관리', '결제 및 자산 관리', '앱 환경 설정'];
const PAYMENT_FILTERS: PaymentFilter[] = ['전체', '포인트 사용', 'DB 스토어', '교육/특강'];

const PAYMENT_ITEMS: PaymentItem[] = [
  { iconSrc: '/settings/icon-megacare.png', name: '메가케어 DB', date: '2025.12.06', status: '입금대기', statusType: 'pending', amount: '120,000 원' },
  { iconSrc: '/settings/icon-chageum.png', name: '차금차금 DB', date: '2025.12.01', status: '결제완료', statusType: 'completed', amount: '6,300,000 원' },
  { iconSrc: '/settings/icon-dacu.png', name: '다큐상조 DB', date: '2025.11.14', status: '결제완료', statusType: 'completed', amount: '350,000 원' },
  { iconSrc: '/settings/icon-megacare.png', name: '메가케어 DB', date: '2025.12.06', status: '입금대기', statusType: 'pending', amount: '120,000 원' },
  { iconSrc: '/settings/icon-chageum.png', name: '차금차금 DB', date: '2025.12.01', status: '결제완료', statusType: 'completed', amount: '6,300,000 원' },
];

/* ── Inline SVG Icons ── */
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

function WalletIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="1" y="4" width="22" height="16" rx="2" ry="2" />
      <line x1="1" y1="10" x2="23" y2="10" />
    </svg>
  );
}

function ChargeIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="12" y1="1" x2="12" y2="23" />
      <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6" />
    </svg>
  );
}

function PlusIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="12" y1="5" x2="12" y2="19" />
      <line x1="5" y1="12" x2="19" y2="12" />
    </svg>
  );
}

function ArrowRightIcon({ size = 18 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="5" y1="12" x2="19" y2="12" />
      <polyline points="12 5 19 12 12 19" />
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

function MoreVertIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
      <circle cx="12" cy="5" r="1.5" />
      <circle cx="12" cy="12" r="1.5" />
      <circle cx="12" cy="19" r="1.5" />
    </svg>
  );
}

/* ── Component ── */
export default function PlannerSettings() {
  const [activeTab, setActiveTab] = useState<SettingsTab>('프로필 관리');

  /* 프로필 관리 state */
  const [profileForm, setProfileForm] = useState<ProfileForm>({
    name: '김사라',
    deptPosition: '영업 1팀 / 팀장',
    phone: '010-1238-7856',
    email: 'sarakim@megalife.co.kr',
    bio: '결과로 증명하는 영업 전문가, 김사라입니다.',
  });
  const [currentPw, setCurrentPw] = useState('');
  const [newPw, setNewPw] = useState('');

  /* 결제 및 자산 관리 state */
  const [paymentFilter, setPaymentFilter] = useState<PaymentFilter>('전체');

  /* 앱 환경 설정 state */
  const [pushNotif, setPushNotif] = useState(true);
  const [emailNotif, setEmailNotif] = useState(true);
  const [marketingNotif, setMarketingNotif] = useState(false);
  const [themeMode, setThemeMode] = useState<ThemeMode>('dark');
  const [fontSize, setFontSize] = useState<FontSize>('medium');

  const handleProfileChange = (key: keyof ProfileForm, value: string) => {
    setProfileForm((prev) => ({ ...prev, [key]: value }));
  };

  const fontSizeValue = fontSize === 'small' ? 0 : fontSize === 'medium' ? 1 : 2;

  return (
    <div className="fcst-page">
      {/* ── Top Header ── */}
      <div className="fcst-topheader">
        <div className="fcst-breadcrumb">
          <span className="fcst-breadcrumb-home">홈</span>
          <span className="fcst-breadcrumb-sep">/</span>
          <span className="fcst-breadcrumb-current">환경 설정</span>
        </div>
        <div className="fcst-topheader-right">
          <div className="fcst-search-wrap">
            <span className="fcst-search-icon"><SearchIcon /></span>
            <input type="text" className="fcst-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcst-icon-btn" aria-label="장바구니" style={{ position: 'relative' }}>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <circle cx="9" cy="21" r="1" /><circle cx="20" cy="21" r="1" />
              <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6" />
            </svg>
            <span style={{ position: 'absolute', top: 6, right: 6, width: 12, height: 12, borderRadius: 9999, background: '#e40000', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 9, fontWeight: 700, color: '#ffffff', fontFamily: "'Pretendard', sans-serif", lineHeight: 1 }}>2</span>
          </button>
          <button className="fcst-icon-btn" aria-label="알림">
            <BellIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcst-content">
        {/* Page Header */}
        <div className="fcst-page-header">
          <h1 className="fcst-title">환경 설정</h1>
          <p className="fcst-subtitle">계정 및 시스템, 개인화 옵션을 관리합니다.</p>
        </div>

        {/* Horizontal Tabs */}
        <div className="fcst-tabs">
          {SETTINGS_TABS.map((tab) => (
            <button
              key={tab}
              className={`fcst-tab${activeTab === tab ? ' fcst-tab--active' : ''}`}
              onClick={() => setActiveTab(tab)}
              type="button"
            >
              {tab}
            </button>
          ))}
        </div>

        {/* ═══ 프로필 관리 Tab ═══ */}
        {activeTab === '프로필 관리' && (
          <div className="fcst-cards">
            {/* Left — 프로필 설정 */}
            <div className="fcst-card fcst-card--profile">
              <h2 className="fcst-card-title">프로필 설정</h2>

              <div className="fcst-profile-header">
                <div className="fcst-avatar-wrap">
                  <div className="fcst-avatar">
                    <img src="/claim/fccl-user-avatar.png" alt="프로필 사진" />
                  </div>
                  <button className="fcst-avatar-edit" type="button" aria-label="프로필 사진 변경">
                    <span className="material-symbols-rounded">photo_camera</span>
                  </button>
                </div>
                <div className="fcst-profile-info">
                  <h3 className="fcst-profile-name">김사라 팀장</h3>
                  <p className="fcst-profile-dept">메가라이프 / 영업 1팀</p>
                  <p className="fcst-profile-bio">결과로 증명하는 영업 전문가, 김사라입니다.</p>
                </div>
              </div>

              <div className="fcst-form">
                <div className="fcst-form-section">
                  <div className="fcst-form-field">
                    <label className="fcst-form-label">이름</label>
                    <input type="text" className="fcst-form-input" value={profileForm.name} placeholder="이름을 입력하세요" onChange={(e) => handleProfileChange('name', e.target.value)} />
                  </div>
                  <div className="fcst-form-field">
                    <label className="fcst-form-label">부서/직급</label>
                    <input type="text" className="fcst-form-input" value={profileForm.deptPosition} placeholder="부서와 직급을 입력하세요" onChange={(e) => handleProfileChange('deptPosition', e.target.value)} />
                  </div>
                </div>
                <div className="fcst-form-section">
                  <div className="fcst-form-field">
                    <label className="fcst-form-label">전화번호</label>
                    <input type="tel" className="fcst-form-input" value={profileForm.phone} placeholder="000-0000-0000" onChange={(e) => handleProfileChange('phone', e.target.value)} />
                  </div>
                  <div className="fcst-form-field">
                    <label className="fcst-form-label">이메일</label>
                    <input type="email" className="fcst-form-input" value={profileForm.email} placeholder="이메일 주소를 입력하세요" onChange={(e) => handleProfileChange('email', e.target.value)} />
                  </div>
                </div>
                <div className="fcst-form-section">
                  <div className="fcst-form-field fcst-form-field--full">
                    <label className="fcst-form-label">소개 문구</label>
                    <textarea className="fcst-form-input fcst-form-textarea" value={profileForm.bio} placeholder="자기 소개를 입력하세요" onChange={(e) => handleProfileChange('bio', e.target.value)} rows={3} />
                  </div>
                </div>
              </div>

              <div className="fcst-form-actions">
                <button className="fcst-btn-cancel" type="button">취소</button>
                <button className="fcst-btn-save" type="button">수정사항 저장</button>
              </div>
            </div>

            {/* Right — 비밀번호 변경 */}
            <div className="fcst-card fcst-card--password">
              <h2 className="fcst-card-title">비밀번호 변경</h2>

              <div className="fcst-form">
                <div className="fcst-form-field">
                  <label className="fcst-form-label">현재 비밀번호</label>
                  <input type="password" className="fcst-form-input" value={currentPw} onChange={(e) => setCurrentPw(e.target.value)} placeholder="현재 비밀번호를 입력해주세요." />
                </div>
                <div className="fcst-form-field">
                  <label className="fcst-form-label">새로운 비밀번호</label>
                  <input type="password" className="fcst-form-input" value={newPw} onChange={(e) => setNewPw(e.target.value)} placeholder="새로운 비밀번호를 입력해주세요." />
                </div>
              </div>

              <div className="fcst-form-actions fcst-form-actions--end">
                <button className="fcst-btn-save" type="button" style={{ width: 160, flex: 'none' }}>비밀번호 변경</button>
              </div>
            </div>
          </div>
        )}

        {/* ═══ 결제 및 자산 관리 Tab ═══ */}
        {activeTab === '결제 및 자산 관리' && (
          <div className="fcst-cards">
            {/* Left column — 충전 + 결제수단 */}
            <div className="fcst-left-col">
              {/* 현재 충전 금액 */}
              <div className="fcst-card">
                <div className="fcst-card-header-row">
                  <h2 className="fcst-card-title">현재 충전 금액</h2>
                  <button className="fcst-icon-btn-sm" type="button" aria-label="지갑">
                    <WalletIcon />
                  </button>
                </div>
                <div className="fcst-balance-amount">250,000 원</div>
                <div className="fcst-balance-actions">
                  <button className="fcst-btn-charge" type="button">
                    <ChargeIcon /> 충전하기
                  </button>
                  <button className="fcst-btn-history" type="button">충전 이력 확인하기</button>
                </div>
              </div>

              {/* 결제수단 관리 */}
              <div className="fcst-card">
                <div className="fcst-card-header-row">
                  <h2 className="fcst-card-title">결제수단 관리</h2>
                  <button className="fcst-btn-outline-sm" type="button">
                    <PlusIcon /> 카드 등록 / 변경
                  </button>
                </div>
                <div className="fcst-creditcard-row">
                  <div className="fcst-creditcard">
                    <div className="fcst-creditcard-top">
                      <span className="fcst-creditcard-badge">기본 결제수단</span>
                      <div className="fcst-creditcard-logo">
                        <svg width="32" height="20" viewBox="0 0 32 20">
                          <circle cx="11" cy="10" r="9" fill="#EB001B" opacity="0.9" />
                          <circle cx="21" cy="10" r="9" fill="#F79E1B" opacity="0.9" />
                          <path d="M16 3.2a9 9 0 0 1 0 13.6 9 9 0 0 1 0-13.6z" fill="#FF5F00" opacity="0.9" />
                        </svg>
                      </div>
                    </div>
                    <div className="fcst-creditcard-bottom">
                      <span className="fcst-creditcard-exp">03/30</span>
                      <div className="fcst-creditcard-number-row">
                        <span className="fcst-creditcard-number">**** **** **** 0886</span>
                        <button className="fcst-creditcard-menu" type="button" aria-label="더보기">
                          <MoreVertIcon />
                        </button>
                      </div>
                    </div>
                  </div>
                  <button className="fcst-creditcard-add" type="button" aria-label="카드 추가">
                    <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round">
                      <line x1="12" y1="5" x2="12" y2="19" />
                      <line x1="5" y1="12" x2="19" y2="12" />
                    </svg>
                  </button>
                </div>
              </div>
            </div>

            {/* Right column — 결제 내역 */}
            <div className="fcst-card fcst-card--payhistory">
              <div className="fcst-card-header-row">
                <h2 className="fcst-card-title">결제 내역</h2>
                <button className="fcst-icon-btn-sm" type="button" aria-label="전체보기">
                  <ArrowRightIcon />
                </button>
              </div>

              <div className="fcst-pay-filters">
                {PAYMENT_FILTERS.map((f) => (
                  <button
                    key={f}
                    className={`fcst-pay-chip${paymentFilter === f ? ' fcst-pay-chip--active' : ''}`}
                    onClick={() => setPaymentFilter(f)}
                    type="button"
                  >
                    {f}
                  </button>
                ))}
              </div>

              <div className="fcst-pay-list">
                {PAYMENT_ITEMS.map((item, i) => (
                  <button key={i} className="fcst-pay-item" type="button">
                    <span className="fcst-pay-icon"><img src={item.iconSrc} alt={item.name} width={40} height={40} /></span>
                    <span className="fcst-pay-name">{item.name}</span>
                    <span className="fcst-pay-date">{item.date}</span>
                    <span className={`fcst-pay-status fcst-pay-status--${item.statusType}`}>{item.status}</span>
                    <span className="fcst-pay-amount">{item.amount}</span>
                    <span className="fcst-pay-arrow"><ChevronRightIcon /></span>
                  </button>
                ))}
              </div>

              <div className="fcst-pay-more">
                <button type="button">내역 전체 보기 <ArrowRightIcon size={14} /></button>
              </div>
            </div>
          </div>
        )}

        {/* ═══ 앱 환경 설정 Tab ═══ */}
        {activeTab === '앱 환경 설정' && (
          <div className="fcst-cards">
            {/* Left — 알림 수신 설정 */}
            <div className="fcst-card">
              <h2 className="fcst-card-title">알림 수신 설정</h2>

              <div className="fcst-notif-list">
                <div className="fcst-notif-item">
                  <div className="fcst-notif-info">
                    <span className="fcst-notif-title">푸시 알림</span>
                    <span className="fcst-notif-desc">중요한 시스템 경고 및 메시지 알림</span>
                  </div>
                  <label className="fcst-toggle">
                    <input type="checkbox" checked={pushNotif} onChange={(e) => setPushNotif(e.target.checked)} />
                    <span className="fcst-toggle-track" />
                  </label>
                </div>

                <div className="fcst-notif-item">
                  <div className="fcst-notif-info">
                    <span className="fcst-notif-title">이메일 알림</span>
                    <span className="fcst-notif-desc">주간 보고서 및 계정 활동 내역 요약</span>
                  </div>
                  <label className="fcst-toggle">
                    <input type="checkbox" checked={emailNotif} onChange={(e) => setEmailNotif(e.target.checked)} />
                    <span className="fcst-toggle-track" />
                  </label>
                </div>

                <div className="fcst-notif-item">
                  <div className="fcst-notif-info">
                    <span className="fcst-notif-title">마케팅 수신 동의</span>
                    <span className="fcst-notif-desc">신규 기능 및 프로모션 안내</span>
                  </div>
                  <label className="fcst-toggle">
                    <input type="checkbox" checked={marketingNotif} onChange={(e) => setMarketingNotif(e.target.checked)} />
                    <span className="fcst-toggle-track" />
                  </label>
                </div>
              </div>
            </div>

            {/* Right — 화면 설정 */}
            <div className="fcst-card">
              <h2 className="fcst-card-title">화면 설정</h2>

              {/* 화면 표시 모드 */}
              <div className="fcst-display-section">
                <div className="fcst-display-header">
                  <h3 className="fcst-display-label">화면 표시 모드</h3>
                  <label className="fcst-toggle">
                    <input type="checkbox" checked={themeMode === 'dark'} onChange={(e) => setThemeMode(e.target.checked ? 'dark' : 'light')} />
                    <span className="fcst-toggle-track" />
                  </label>
                </div>
                <div className="fcst-theme-options">
                  <button
                    className={`fcst-theme-opt${themeMode === 'dark' ? ' fcst-theme-opt--active' : ''}`}
                    onClick={() => setThemeMode('dark')}
                    type="button"
                  >
                    <div className="fcst-theme-opt-header">
                      <span className="fcst-theme-opt-name">다크 모드(기본)</span>
                      <span className={`fcst-theme-radio${themeMode === 'dark' ? ' fcst-theme-radio--checked' : ''}`} />
                    </div>
                    <span className="fcst-theme-opt-desc">야간 환경에 최적화된 테마 사용</span>
                    <div className="fcst-theme-preview fcst-theme-preview--dark" />
                  </button>
                  <button
                    className={`fcst-theme-opt${themeMode === 'light' ? ' fcst-theme-opt--active' : ''}`}
                    onClick={() => setThemeMode('light')}
                    type="button"
                  >
                    <div className="fcst-theme-opt-header">
                      <span className="fcst-theme-opt-name">라이트 모드</span>
                      <span className={`fcst-theme-radio${themeMode === 'light' ? ' fcst-theme-radio--checked' : ''}`} />
                    </div>
                    <span className="fcst-theme-opt-desc">밝은 화면의 테마 사용</span>
                    <div className="fcst-theme-preview fcst-theme-preview--light" />
                  </button>
                </div>
              </div>

              {/* 글자 크기 설정 */}
              <div className="fcst-display-section">
                <h3 className="fcst-display-label">글자 크기 설정</h3>
                <div className="fcst-fontsize-wrap">
                  <div className="fcst-fontsize-row">
                    <span className="fcst-fontsize-icon fcst-fontsize-icon--sm">가</span>
                    <input
                      type="range"
                      className="fcst-fontsize-slider"
                      min={0}
                      max={2}
                      step={1}
                      value={fontSizeValue}
                      onChange={(e) => {
                        const v = Number(e.target.value);
                        setFontSize(v === 0 ? 'small' : v === 1 ? 'medium' : 'large');
                      }}
                    />
                    <span className="fcst-fontsize-icon fcst-fontsize-icon--lg">가</span>
                  </div>
                  <div className="fcst-fontsize-labels">
                    <span className="fcst-fontsize-label--sm">작게</span>
                    <span className="fcst-fontsize-label--md">보통(기본)</span>
                    <span className="fcst-fontsize-label--lg">크게</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
