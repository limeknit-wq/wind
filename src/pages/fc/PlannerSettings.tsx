import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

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

/* ── Component ── */
export default function PlannerSettings() {
  const navigate = useNavigate();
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
            <span className="fcst-search-icon"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" /></svg></span>
            <input type="text" className="fcst-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
          </div>
          <button className="fcst-icon-btn" aria-label="장바구니" style={{ position: 'relative' }} onClick={() => navigate('/planner/cart')}>
            <img src="/settings/icon-cart.png" alt="장바구니" width={18} height={18} />
            <span style={{ position: 'absolute', top: 6, right: 6, width: 12, height: 12, borderRadius: 9999, background: 'var(--color-danger)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 9, fontWeight: 700, color: 'var(--text-on-accent)', fontFamily: "'Pretendard', sans-serif", lineHeight: 1 }}>2</span>
          </button>
          <button className="fcst-icon-btn" aria-label="알림" onClick={() => navigate('/planner/notice')}>
            <img src="/settings/icon-notification.png" alt="알림" width={18} height={18} />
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
                    <img src="/settings/icon-camera.png" alt="편집" width={24} height={24} />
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
                    <img src="/settings/icon-wallet-btn.png" alt="지갑" width={36} height={36} />
                  </button>
                </div>
                <div className="fcst-balance-amount">250,000 원</div>
                <div className="fcst-balance-actions">
                  <button className="fcst-btn-charge" type="button">
                    <img src="/settings/icon-credit.png" alt="" width={16} height={16} /> 충전하기
                  </button>
                  <button className="fcst-btn-history" type="button">충전 이력 확인하기</button>
                </div>
              </div>

              {/* 결제수단 관리 */}
              <div className="fcst-card">
                <div className="fcst-card-header-row">
                  <h2 className="fcst-card-title">결제수단 관리</h2>
                  <button className="fcst-btn-outline-sm" type="button">
                    <img src="/settings/icon-credit.png" alt="" width={16} height={16} /> 카드 등록 / 변경
                  </button>
                </div>
                <div className="fcst-creditcard-row">
                  <div className="fcst-creditcard">
                    <div className="fcst-creditcard-top">
                      <span className="fcst-creditcard-badge">기본 결제수단</span>
                      <div className="fcst-creditcard-logo">
                        <img src="/settings/icon-wallet.png" alt="카드" width={32} height={20} />
                      </div>
                    </div>
                    <div className="fcst-creditcard-bottom">
                      <span className="fcst-creditcard-exp">03/30</span>
                      <div className="fcst-creditcard-number-row">
                        <span className="fcst-creditcard-number">**** **** **** 0886</span>
                        <button className="fcst-creditcard-menu" type="button" aria-label="더보기">
                          <img src="/settings/icon-edit.png" alt="더보기" width={25} height={25} />
                        </button>
                      </div>
                    </div>
                  </div>
                  <button className="fcst-creditcard-add" type="button" aria-label="카드 추가">
                    <img src="/settings/icon-add-large.png" alt="카드 추가" width={48} height={48} />
                  </button>
                </div>
              </div>
            </div>

            {/* Right column — 결제 내역 */}
            <div className="fcst-card fcst-card--payhistory">
              <div className="fcst-card-header-row">
                <h2 className="fcst-card-title">결제 내역</h2>
                <button className="fcst-icon-btn-sm" type="button" aria-label="전체보기">
                  <img src="/settings/icon-right-arrow-btn.png" alt="전체보기" width={36} height={36} />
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
                    <span className="fcst-pay-arrow"><img src="/settings/icon-chevron-right.png" alt="" width={16} height={16} /></span>
                  </button>
                ))}
              </div>

              <div className="fcst-pay-more">
                <button type="button">내역 전체 보기 <img src="/settings/icon-right-arrow.png" alt="" width={14} height={14} /></button>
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
                    <img className="fcst-theme-preview" src="/settings/preview-dark.png" alt="다크 모드 미리보기" />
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
                    <img className="fcst-theme-preview" src="/settings/preview-light.png" alt="라이트 모드 미리보기" />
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
