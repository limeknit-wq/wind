import { useEffect, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcModal, FcSelect, PaymentDetailModal } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon } from '../../components/shared/icons';
import { useThemeContext } from '../../contexts/ThemeContext';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerProfile,
  PlannerPaymentListItem,
  PlannerPaymentPurpose,
} from '../../types';
import { formatPhoneNumber } from '../../utils/phone';

/* ── Types ── */
type SettingsTab = '프로필 관리' | '결제 및 자산 관리' | '앱 환경 설정';
type PaymentFilter = '전체' | '충전' | 'DB 스토어' | '교육/특강' | '구독';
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

/** 백엔드의 휴대폰(숫자만) → dash 포맷 표시용. 빈값이면 빈문자열. 공통 유틸 위임. */
function formatPhoneHyphen(raw: string | null | undefined): string {
  if (!raw) return '';
  return formatPhoneNumber(raw);
}

/** 백엔드의 YYYYMMDD → "YYYY.MM.DD" 표시용. 형식 안 맞으면 빈문자. */
function formatBirthDate(raw: string | null | undefined): string {
  if (!raw || !/^\d{8}$/.test(raw)) return '';
  return `${raw.slice(0, 4)}.${raw.slice(4, 6)}.${raw.slice(6, 8)}`;
}
const BIRTH_MINUTES = Array.from({ length: 60 }, (_, i) => `${String(i).padStart(2, '0')}분`);
const BIRTH_CITIES = ['서울', '부산', '인천', '대구', '대전', '광주', '울산', '세종', '수원', '청주', '전주', '제주', '춘천', '강릉', '포항', '창원'];

const SETTINGS_TABS: SettingsTab[] = ['프로필 관리', '결제 및 자산 관리', '앱 환경 설정'];
const PAYMENT_FILTERS: PaymentFilter[] = ['전체', '충전', 'DB 스토어', '교육/특강', '구독'];
const PAYMENT_PAGE_SIZE = 10;

/** UI 필터 → 백엔드 purpose enum. '전체'는 undefined(필터 없음). */
function filterToPurpose(f: PaymentFilter): PlannerPaymentPurpose | undefined {
  switch (f) {
    case '충전': return 'POINT_CHARGE';
    case 'DB 스토어': return 'DB_PURCHASE';
    case '교육/특강': return 'EDU_PURCHASE';
    case '구독': return 'SUBSCRIPTION';
    default: return undefined;
  }
}

/** purpose enum → UI 한글 라벨. */
function purposeKor(p: PlannerPaymentListItem['purpose']): string {
  switch (p) {
    case 'POINT_CHARGE': return '충전';
    case 'DB_PURCHASE': return 'DB 스토어';
    case 'EDU_PURCHASE': return '교육/특강';
    case 'SUBSCRIPTION': return '구독';
    default: return '-';
  }
}

/** purpose별 아이콘. 향후 상세 상품별 아이콘이 필요하면 orderName 패턴으로 분기. */
function purposeIcon(p: PlannerPaymentListItem['purpose']): string {
  switch (p) {
    case 'POINT_CHARGE': return '/settings/icon-charge.png';
    case 'DB_PURCHASE': return '/settings/icon-chageum.png';
    case 'EDU_PURCHASE': return '/settings/icon-edu.png';
    case 'SUBSCRIPTION': return '/settings/icon-subscription.svg';
    default: return '/settings/icon-megacare.png';
  }
}

/** 백엔드 결제 status → 표시 텍스트 + 색 분류. */
function statusKor(s: PlannerPaymentListItem['status']): { text: string; type: 'completed' | 'pending' | 'failed' } {
  switch (s) {
    case 'DONE': return { text: '결제완료', type: 'completed' };
    case 'WAITING_FOR_DEPOSIT': return { text: '입금대기', type: 'pending' };
    case 'READY':
    case 'IN_PROGRESS': return { text: '결제중', type: 'pending' };
    case 'CANCELED': return { text: '취소', type: 'failed' };
    case 'PARTIAL_CANCELED': return { text: '부분취소', type: 'failed' };
    case 'FAILED':
    case 'ABORTED':
    case 'EXPIRED': return { text: '실패', type: 'failed' };
    default: return { text: String(s), type: 'failed' };
  }
}

/** "2026-05-27 18:43:42" → "2026.05.27 18:43". null/빈값이면 '-'. */
function formatPaymentDate(raw: string | null): string {
  if (!raw) return '-';
  const m = raw.match(/^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})/);
  if (!m) return raw;
  return `${m[1]}.${m[2]}.${m[3]} ${m[4]}:${m[5]}`;
}

/**
 * 결제 목록 표시용 주문명.
 * - 구독("Basic 구독 (월결제)") → 결제주기를 앞으로: "월결제 Basic 구독"
 * - 그 외: 끝의 "(포인트 X P 사용)" 같은 부가 정보는 숨김
 */
function displayOrderName(raw: string): string {
  const cycle = raw.match(/\((월결제|연결제)\)\s*$/);
  if (cycle) {
    const base = raw.replace(/\s*\((월결제|연결제)\)\s*$/, '').trim();
    return `${cycle[1]} ${base}`;
  }
  return raw.replace(/\s*\([^()]*\)\s*$/, '').trim() || raw;
}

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
  const [pointBalance, setPointBalance] = useState<number>(0);
  const [payments, setPayments] = useState<PlannerPaymentListItem[]>([]);
  const [paymentsPage, setPaymentsPage] = useState<number>(0); // 0-based
  const [paymentsTotalPages, setPaymentsTotalPages] = useState<number>(1);
  const [paymentsLoading, setPaymentsLoading] = useState<boolean>(false);
  const [paymentsError, setPaymentsError] = useState<string | null>(null);
  const [detailOrderId, setDetailOrderId] = useState<string | null>(null);
  const [paymentsReloadTick, setPaymentsReloadTick] = useState<number>(0);

  // 결제 탭 진입 시 잔액 조회
  useEffect(() => {
    if (activeTab !== '결제 및 자산 관리') return;
    plannerApi.points.getBalance()
      .then((res) => setPointBalance(res.data.balance ?? 0))
      .catch(() => setPointBalance(0));
  }, [activeTab]);

  // 필터 변경 시 page=0 으로 리셋 (페이지 갱신은 아래 fetch effect에서)
  useEffect(() => {
    setPaymentsPage(0);
  }, [paymentFilter]);

  // 결제 이력 조회 (필터 또는 페이지 변경 시)
  useEffect(() => {
    if (activeTab !== '결제 및 자산 관리') return;
    let cancelled = false;
    setPaymentsLoading(true);
    setPaymentsError(null);
    plannerApi.payment.getList({
      purpose: filterToPurpose(paymentFilter),
      page: paymentsPage,
      size: PAYMENT_PAGE_SIZE,
    })
      .then((res) => {
        if (cancelled) return;
        setPayments(res.data.content);
        setPaymentsTotalPages(Math.max(1, res.data.totalPages));
      })
      .catch((e) => {
        if (cancelled) return;
        setPaymentsError(e instanceof Error ? e.message : '결제 이력 조회 실패');
        setPayments([]);
        setPaymentsTotalPages(1);
      })
      .finally(() => { if (!cancelled) setPaymentsLoading(false); });
    return () => { cancelled = true; };
  }, [activeTab, paymentFilter, paymentsPage, paymentsReloadTick]);

  // 페이지네이션 표시용 — 1~5는 모두 노출, 6+ 부터 양 끝 + 현재 주변만
  const paymentsPaginationPages: (number | '...')[] = (() => {
    const total = paymentsTotalPages;
    const current = paymentsPage + 1; // 1-based 표시
    if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
    if (current <= 3) return [1, 2, 3, '...', total];
    if (current >= total - 2) return [1, '...', total - 2, total - 1, total];
    return [1, '...', current, '...', total];
  })();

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
                <div className="fcst-balance-amount">{pointBalance.toLocaleString()} P</div>
                <div className="fcst-balance-actions">
                  <button className="fcst-btn-charge" type="button" onClick={() => navigate('/planner/point-charge')}>
                    <img src="/settings/icon-credit.png" alt="" width={16} height={16} /> 충전하기
                  </button>
                  <button className="fcst-btn-history" type="button" onClick={() => navigate('/planner/point-history')}>포인트 이력 확인하기</button>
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
                {paymentsLoading && (
                  <div className="fcst-pay-empty">불러오는 중...</div>
                )}
                {!paymentsLoading && paymentsError && (
                  <div className="fcst-pay-empty" style={{ color: 'var(--text-danger, #e57373)' }}>
                    {paymentsError}
                  </div>
                )}
                {!paymentsLoading && !paymentsError && payments.length === 0 && (
                  <div className="fcst-pay-empty">결제 내역이 없습니다.</div>
                )}
                {!paymentsLoading && !paymentsError && payments.map((item) => {
                  const st = statusKor(item.status);
                  // 표시 금액: 토스로 결제된 금액(approvedAmount) 우선, 아직 승인 안 됐으면 requestedAmount
                  const amount = item.approvedAmount ?? item.requestedAmount;
                  return (
                    <button
                      key={item.id}
                      className="fcst-pay-item"
                      type="button"
                      onClick={() => setDetailOrderId(item.orderId)}
                    >
                      <span className="fcst-pay-icon">
                        <img src={purposeIcon(item.purpose)} alt={item.orderName} width={40} height={40} />
                      </span>
                      <span className="fcst-pay-name">
                        {displayOrderName(item.orderName)}
                        <span className={`fcst-pay-status fcst-pay-status--${st.type}`}>{st.text}</span>
                      </span>
                      <span className="fcst-pay-date">
                        {formatPaymentDate(item.approvedAt ?? item.requestedAt)} | {purposeKor(item.purpose)}
                      </span>
                      <span className="fcst-pay-amount">{amount.toLocaleString()} 원</span>
                      <span className="fcst-pay-arrow">
                        <img src="/settings/icon-chevron-right.png" alt="" width={16} height={16} />
                      </span>
                    </button>
                  );
                })}
              </div>

              {paymentsTotalPages > 1 && (
                <div className="fce-pagination">
                  <button
                    className="fce-page-btn fce-page-btn--nav"
                    type="button"
                    onClick={() => setPaymentsPage((p) => Math.max(0, p - 1))}
                    disabled={paymentsPage === 0}
                  >
                    <ChevronLeftIcon />
                  </button>
                  {paymentsPaginationPages.map((p, i) =>
                    p === '...' ? (
                      <span key={`dots-${i}`} className="fce-page-btn">...</span>
                    ) : (
                      <button
                        key={p}
                        className={`fce-page-btn${paymentsPage + 1 === p ? ' fce-page-btn--active' : ''}`}
                        type="button"
                        onClick={() => setPaymentsPage(p - 1)}
                      >
                        {p}
                      </button>
                    )
                  )}
                  <button
                    className="fce-page-btn fce-page-btn--nav"
                    type="button"
                    onClick={() => setPaymentsPage((p) => Math.min(paymentsTotalPages - 1, p + 1))}
                    disabled={paymentsPage === paymentsTotalPages - 1}
                  >
                    <ChevronRightIcon />
                  </button>
                </div>
              )}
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

      <PaymentDetailModal
        orderId={detailOrderId}
        open={detailOrderId !== null}
        onClose={() => setDetailOrderId(null)}
        onAfterCancel={() => setPaymentsReloadTick((n) => n + 1)}
      />
    </div>
  );
}
