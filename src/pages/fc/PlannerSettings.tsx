import { useEffect, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcModal, FcSelect } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon } from '../../components/shared/icons';
import { useThemeContext } from '../../contexts/ThemeContext';
import { plannerApi } from '../../api/100_planner';
import type { PlannerProfile } from '../../types';

/* ── Types ── */
type SettingsTab = '프로필 관리' | '결제 및 자산 관리' | '앱 환경 설정';
type PaymentFilter = '전체' | '충전' | 'DB 스토어' | '교육/특강';
type ThemeMode = 'dark' | 'light';
type FontSize = 'small' | 'medium' | 'large';

interface ProfileForm {
  name: string;
  deptPosition: string;
  phone: string;
  email: string;
  birthDate: string;
  birthTimeCity: string;
  bio: string;
}

const BIRTH_YEARS = Array.from({ length: 76 }, (_, i) => String(2025 - i));
const BIRTH_MONTHS = Array.from({ length: 12 }, (_, i) => String(i + 1).padStart(2, '0'));

function daysInMonth(year: string, month: string): number {
  return new Date(Number(year), Number(month), 0).getDate();
}
function buildBirthDays(year: string, month: string): string[] {
  return Array.from({ length: daysInMonth(year, month) }, (_, i) =>
    String(i + 1).padStart(2, '0'),
  );
}
const BIRTH_HOURS = Array.from({ length: 24 }, (_, i) => `${String(i).padStart(2, '0')}시`);

/** 백엔드의 휴대폰(숫자만) → "010-XXXX-XXXX" 표시용. 길이 안 맞으면 원본 반환. */
function formatPhoneHyphen(raw: string | null | undefined): string {
  if (!raw) return '';
  const d = raw.replace(/\D/g, '');
  if (d.length === 11) return `${d.slice(0, 3)}-${d.slice(3, 7)}-${d.slice(7)}`;
  if (d.length === 10) return `${d.slice(0, 3)}-${d.slice(3, 6)}-${d.slice(6)}`;
  return raw;
}

/** 백엔드의 YYYYMMDD → "YYYY.MM.DD" 표시용. 형식 안 맞으면 빈문자. */
function formatBirthDate(raw: string | null | undefined): string {
  if (!raw || !/^\d{8}$/.test(raw)) return '';
  return `${raw.slice(0, 4)}.${raw.slice(4, 6)}.${raw.slice(6, 8)}`;
}
const BIRTH_MINUTES = Array.from({ length: 60 }, (_, i) => `${String(i).padStart(2, '0')}분`);
const BIRTH_CITIES = ['서울', '부산', '인천', '대구', '대전', '광주', '울산', '세종', '수원', '청주', '전주', '제주', '춘천', '강릉', '포항', '창원'];

interface PaymentItem {
  iconSrc: string;
  name: string;
  date: string;
  method: string;
  status: string;
  statusType: 'pending' | 'completed';
  amount: string;
}

const SETTINGS_TABS: SettingsTab[] = ['프로필 관리', '결제 및 자산 관리', '앱 환경 설정'];
const PAYMENT_FILTERS: PaymentFilter[] = ['전체', '충전', 'DB 스토어', '교육/특강'];

const PAYMENT_ITEMS: PaymentItem[] = [
  { iconSrc: '/settings/icon-megacare.png', name: '메가케어 DB', date: '2026.05.22 14:32', method: 'DB 스토어', status: '입금대기', statusType: 'pending', amount: '120,000 원' },
  { iconSrc: '/settings/icon-charge.png', name: '포인트 100,000P 충전', date: '2026.05.21 10:05', method: '충전', status: '결제완료', statusType: 'completed', amount: '100,000 원' },
  { iconSrc: '/settings/icon-chageum.png', name: '차금차금 DB', date: '2026.05.20 09:18', method: 'DB 스토어', status: '결제완료', statusType: 'completed', amount: '6,300,000 원' },
  { iconSrc: '/dbstore/logo_docu.png', name: '다큐상조 DB', date: '2026.05.14 21:05', method: 'DB 스토어', status: '결제완료', statusType: 'completed', amount: '350,000 원' },
  { iconSrc: '/settings/icon-edu.png', name: '2024년 실손보험 개정 약관 완벽 분석', date: '2026.05.12 18:40', method: '교육/특강', status: '결제완료', statusType: 'completed', amount: '77,000 원' },
  { iconSrc: '/settings/icon-megacare.png', name: '메가케어 DB', date: '2026.05.10 11:47', method: 'DB 스토어', status: '입금대기', statusType: 'pending', amount: '120,000 원' },
  { iconSrc: '/settings/icon-chageum.png', name: '차금차금 DB', date: '2026.05.06 16:22', method: 'DB 스토어', status: '결제완료', statusType: 'completed', amount: '6,300,000 원' },
];

/* ── Component ── */
export default function PlannerSettings() {
  const navigate = useNavigate();
  const location = useLocation();
  const initialTab = (location.state as { tab?: SettingsTab } | null)?.tab ?? '프로필 관리';
  const [activeTab, setActiveTab] = useState<SettingsTab>(initialTab);

  /* 프로필 관리 state (1차: 사원마스터 연동) */
  const [profile, setProfile] = useState<PlannerProfile | null>(null);
  const [profileForm, setProfileForm] = useState<ProfileForm>({
    name: '',
    deptPosition: '-',
    phone: '',
    email: '',
    birthDate: '',
    birthTimeCity: '',  // 2차: 사주용, 사원마스터 아님
    bio: '',            // 2차: 별도 테이블 필요
  });
  const [profileSaving, setProfileSaving] = useState(false);
  const [profileError, setProfileError] = useState<string | null>(null);
  const [currentPw, setCurrentPw] = useState('');
  const [newPw, setNewPw] = useState('');

  // 마운트 시 본인 프로필 조회 → form 초기화
  useEffect(() => {
    plannerApi.profile.get()
      .then((res) => {
        const p = res.data;
        setProfile(p);
        setProfileForm({
          name: p.name || '',
          deptPosition: p.position || '-',
          phone: formatPhoneHyphen(p.phone),
          email: p.email || '',
          birthDate: formatBirthDate(p.birthDate),
          birthTimeCity: '',
          bio: '',
        });
        if (p.birthDate && /^\d{8}$/.test(p.birthDate)) {
          setBdYear(p.birthDate.slice(0, 4));
          setBdMonth(p.birthDate.slice(4, 6));
          setBdDay(p.birthDate.slice(6, 8));
        }
      })
      .catch((err) => setProfileError(err?.response?.data?.message || '프로필 조회에 실패했습니다.'));
  }, []);

  const handleProfileSave = async () => {
    setProfileError(null);
    setProfileSaving(true);
    try {
      const res = await plannerApi.profile.update({
        name: profileForm.name.trim(),
        email: profileForm.email.trim(),
        phone: profileForm.phone.replace(/\D/g, ''),
        birthDate: profileForm.birthDate ? profileForm.birthDate.replace(/\D/g, '') : '',
      });
      const p = res.data;
      setProfile(p);
      setProfileForm((prev) => ({
        ...prev,
        name: p.name || '',
        phone: formatPhoneHyphen(p.phone),
        email: p.email || '',
        birthDate: formatBirthDate(p.birthDate),
      }));
      alert('프로필이 저장되었습니다.');
    } catch (e: any) {
      setProfileError(e?.response?.data?.message || '프로필 저장에 실패했습니다.');
    } finally {
      setProfileSaving(false);
    }
  };

  /* 생년월일 팝업 state */
  const [birthDateOpen, setBirthDateOpen] = useState(false);
  const [bdYear, setBdYear] = useState('1990');
  const [bdMonth, setBdMonth] = useState('01');
  const [bdDay, setBdDay] = useState('01');

  const bdDayOptions = buildBirthDays(bdYear, bdMonth);
  const handleBdYearChange = (v: string) => {
    setBdYear(v);
    const max = daysInMonth(v, bdMonth);
    if (Number(bdDay) > max) setBdDay(String(max).padStart(2, '0'));
  };
  const handleBdMonthChange = (v: string) => {
    setBdMonth(v);
    const max = daysInMonth(bdYear, v);
    if (Number(bdDay) > max) setBdDay(String(max).padStart(2, '0'));
  };

  /* 태어난 시간/도시 팝업 state */
  const [birthTimeOpen, setBirthTimeOpen] = useState(false);
  const [btHour, setBtHour] = useState('12시');
  const [btMinute, setBtMinute] = useState('00분');
  const [btCity, setBtCity] = useState('서울');

  /* 결제 및 자산 관리 state */
  const [paymentFilter, setPaymentFilter] = useState<PaymentFilter>('전체');

  /* 앱 환경 설정 state */
  const [pushNotif, setPushNotif] = useState(true);
  const [emailNotif, setEmailNotif] = useState(true);
  const [marketingNotif, setMarketingNotif] = useState(false);
  const { theme, toggleTheme } = useThemeContext();
  const themeMode: ThemeMode = theme;
  const setThemeMode = (next: ThemeMode) => {
    if (next !== theme) toggleTheme();
  };
  const [fontSize, setFontSize] = useState<FontSize>('medium');

  const handleProfileChange = (key: keyof ProfileForm, value: string) => {
    setProfileForm((prev) => ({ ...prev, [key]: value }));
  };

  const fontSizeValue = fontSize === 'small' ? 0 : fontSize === 'medium' ? 1 : 2;

  return (
    <div className="fcst-page">
      <PlannerTopBar
        breadcrumb={[{ label: '환경 설정' }]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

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
                  <h3 className="fcst-profile-name">
                    {profile?.name || profileForm.name || '-'}
                    {profile?.position && profile.position !== '-' ? ` ${profile.position}` : ''}
                  </h3>
                  <p className="fcst-profile-dept">
                    메가라이프{profile?.position && profile.position !== '-' ? ` / ${profile.position}` : ''}
                  </p>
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
                    <input
                      type="text"
                      className="fcst-form-input"
                      value={profileForm.deptPosition}
                      readOnly
                      title="부서/직급은 관리자만 변경할 수 있습니다."
                    />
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
                  <div className="fcst-form-field">
                    <label className="fcst-form-label">생년월일</label>
                    <button
                      type="button"
                      className={`fcst-form-input fcst-form-input--picker${profileForm.birthDate ? '' : ' is-placeholder'}`}
                      onClick={() => setBirthDateOpen(true)}
                    >
                      {profileForm.birthDate || '생년월일을 선택해주세요'}
                    </button>
                  </div>
                  <div className="fcst-form-field">
                    <label className="fcst-form-label">태어난 시간/도시</label>
                    <button
                      type="button"
                      className={`fcst-form-input fcst-form-input--picker${profileForm.birthTimeCity ? '' : ' is-placeholder'}`}
                      onClick={() => setBirthTimeOpen(true)}
                    >
                      {profileForm.birthTimeCity || '태어난 시간/도시를 선택해주세요'}
                    </button>
                  </div>
                </div>
                <div className="fcst-form-section">
                  <div className="fcst-form-field fcst-form-field--full">
                    <label className="fcst-form-label">소개 문구</label>
                    <textarea className="fcst-form-input fcst-form-textarea" value={profileForm.bio} placeholder="자기 소개를 입력하세요" onChange={(e) => handleProfileChange('bio', e.target.value)} rows={3} />
                  </div>
                </div>
              </div>

              {profileError && (
                <p style={{ color: 'var(--text-danger, #e57373)', fontSize: 13, margin: '8px 0 0' }}>
                  {profileError}
                </p>
              )}
              <div className="fcst-form-actions">
                <button
                  className="fcst-btn-cancel"
                  type="button"
                  onClick={() => {
                    if (!profile) return;
                    setProfileForm((prev) => ({
                      ...prev,
                      name: profile.name || '',
                      deptPosition: profile.position || '-',
                      phone: formatPhoneHyphen(profile.phone),
                      email: profile.email || '',
                      birthDate: formatBirthDate(profile.birthDate),
                    }));
                    setProfileError(null);
                  }}
                >
                  취소
                </button>
                <button className="fcst-btn-save" type="button" onClick={handleProfileSave} disabled={profileSaving}>
                  {profileSaving ? '저장 중...' : '수정사항 저장'}
                </button>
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
                  <button
                    className="fcst-icon-btn-sm"
                    type="button"
                    aria-label="지갑"
                    style={{ width: 52, height: 52, background: 'transparent', padding: 0 }}
                  >
                    <img src="/dashboard/stat-revenue.png" alt="지갑" width={52} height={52} />
                  </button>
                </div>
                <div className="fcst-balance-amount">250,000 원</div>
                <div className="fcst-balance-actions">
                  <button className="fcst-btn-charge" type="button" onClick={() => navigate('/planner/point-charge')}>
                    <img src="/settings/icon-credit.png" alt="" width={16} height={16} /> 충전하기
                  </button>
                  <button className="fcst-btn-history" type="button" onClick={() => setPaymentFilter('충전')}>충전 이력 확인하기</button>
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
                    <span className="fcst-pay-name">
                      {item.name}
                      <span className={`fcst-pay-status fcst-pay-status--${item.statusType}`}>{item.status}</span>
                    </span>
                    <span className="fcst-pay-date">{item.date} | {item.method}</span>
                    <span className="fcst-pay-amount">{item.amount}</span>
                    <span className="fcst-pay-arrow"><img src="/settings/icon-chevron-right.png" alt="" width={16} height={16} /></span>
                  </button>
                ))}
              </div>

              <div className="fce-pagination">
                <button className="fce-page-btn fce-page-btn--nav" type="button"><ChevronLeftIcon /></button>
                {[1, 2, 3, '...', 12].map((p, i) => (
                  <button key={i} className={`fce-page-btn${p === 1 ? ' fce-page-btn--active' : ''}`} type="button">
                    {p}
                  </button>
                ))}
                <button className="fce-page-btn fce-page-btn--nav" type="button"><ChevronRightIcon /></button>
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
                </div>
                <div className="fcst-theme-options">
                  <button
                    className={`fcst-theme-opt${themeMode === 'light' ? ' fcst-theme-opt--active' : ''}`}
                    onClick={() => setThemeMode('light')}
                    type="button"
                  >
                    <div className="fcst-theme-opt-header">
                      <span className="fcst-theme-opt-name">라이트 모드(기본)</span>
                      <span className={`fcst-theme-radio${themeMode === 'light' ? ' fcst-theme-radio--checked' : ''}`} />
                    </div>
                    <span className="fcst-theme-opt-desc">밝은 화면의 테마 사용</span>
                    <img className="fcst-theme-preview" src="/settings/preview-light.png" alt="라이트 모드 미리보기" />
                  </button>
                  <button
                    className={`fcst-theme-opt${themeMode === 'dark' ? ' fcst-theme-opt--active' : ''}`}
                    onClick={() => setThemeMode('dark')}
                    type="button"
                  >
                    <div className="fcst-theme-opt-header">
                      <span className="fcst-theme-opt-name">다크 모드</span>
                      <span className={`fcst-theme-radio${themeMode === 'dark' ? ' fcst-theme-radio--checked' : ''}`} />
                    </div>
                    <span className="fcst-theme-opt-desc">야간 환경에 최적화된 테마 사용</span>
                    <img className="fcst-theme-preview" src="/settings/preview-dark.png" alt="다크 모드 미리보기" />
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

      {/* 생년월일 선택 팝업 */}
      <FcModal
        open={birthDateOpen}
        onClose={() => setBirthDateOpen(false)}
        title="생년월일 선택"
        size="md"
        className="fcst-picker-modal"
      >
        <div className="fcst-picker-grid">
          <div className="fcst-picker-field">
            <label className="fcst-form-label">년</label>
            <FcSelect value={bdYear} options={BIRTH_YEARS} onChange={handleBdYearChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcst-form-label">월</label>
            <FcSelect value={bdMonth} options={BIRTH_MONTHS} onChange={handleBdMonthChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcst-form-label">일</label>
            <FcSelect value={bdDay} options={bdDayOptions} onChange={setBdDay} />
          </div>
        </div>
        <div className="fcst-picker-actions">
          <button type="button" className="fcst-btn-cancel" onClick={() => setBirthDateOpen(false)}>취소</button>
          <button
            type="button"
            className="fcst-btn-save"
            onClick={() => {
              handleProfileChange('birthDate', `${bdYear}.${bdMonth}.${bdDay}`);
              setBirthDateOpen(false);
            }}
          >
            확인
          </button>
        </div>
      </FcModal>

      {/* 태어난 시간/도시 선택 팝업 */}
      <FcModal
        open={birthTimeOpen}
        onClose={() => setBirthTimeOpen(false)}
        title="태어난 시간/도시 선택"
        size="md"
        className="fcst-picker-modal fcst-picker-modal--narrow"
      >
        <div className="fcst-picker-grid fcst-picker-grid--2">
          <div className="fcst-picker-field">
            <label className="fcst-form-label">시</label>
            <FcSelect value={btHour} options={BIRTH_HOURS} onChange={setBtHour} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcst-form-label">분</label>
            <FcSelect value={btMinute} options={BIRTH_MINUTES} onChange={setBtMinute} />
          </div>
        </div>
        <div className="fcst-picker-field fcst-picker-field--mt12">
          <label className="fcst-form-label">도시</label>
          <FcSelect value={btCity} options={BIRTH_CITIES} onChange={setBtCity} />
        </div>
        <div className="fcst-picker-actions">
          <button type="button" className="fcst-btn-cancel" onClick={() => setBirthTimeOpen(false)}>취소</button>
          <button
            type="button"
            className="fcst-btn-save"
            onClick={() => {
              handleProfileChange('birthTimeCity', `${btHour} ${btMinute} · ${btCity}`);
              setBirthTimeOpen(false);
            }}
          >
            확인
          </button>
        </div>
      </FcModal>
    </div>
  );
}
