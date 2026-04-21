import { useState } from 'react';

/* ── Types ── */
type SettingsTab = '프로필 설정' | '알림 설정' | '보안' | '연동 계정';

interface ProfileForm {
  name: string;
  team: string;
  position: string;
  email: string;
  phone: string;
}

interface NotificationSetting {
  id: string;
  label: string;
  description: string;
  enabled: boolean;
}

/* ── Static Data ── */
const SETTINGS_TABS: SettingsTab[] = ['프로필 설정', '알림 설정', '보안', '연동 계정'];

const INITIAL_NOTIFICATIONS: NotificationSetting[] = [
  { id: 'notice',   label: '공지사항 알림',       description: '새 공지사항 등록 시 알림을 받습니다.',         enabled: true  },
  { id: 'schedule', label: '일정 알림',            description: '등록된 일정 30분 전에 알림을 받습니다.',       enabled: true  },
  { id: 'db',       label: 'DB 신규 등록 알림',    description: '새 DB가 배정될 때 알림을 받습니다.',           enabled: true  },
  { id: 'claim',    label: '청구 상태 변경 알림',  description: '보험 청구 상태가 변경될 때 알림을 받습니다.', enabled: true  },
  { id: 'marketing',label: '마케팅 알림',           description: '이벤트 및 프로모션 알림을 받습니다.',          enabled: false },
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

function UserIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
      <circle cx="12" cy="7" r="4" />
    </svg>
  );
}

function NotifIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
      <path d="M13.73 21a2 2 0 0 1-3.46 0" />
    </svg>
  );
}

function LockIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
      <path d="M7 11V7a5 5 0 0 1 10 0v4" />
    </svg>
  );
}

function LinkIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71" />
      <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71" />
    </svg>
  );
}

function CameraIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z" />
      <circle cx="12" cy="13" r="4" />
    </svg>
  );
}

function SaveIcon() {
  return (
    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z" />
      <polyline points="17 21 17 13 7 13 7 21" />
      <polyline points="7 3 7 8 15 8" />
    </svg>
  );
}

const TAB_ICONS: Record<SettingsTab, React.ReactNode> = {
  '프로필 설정': <UserIcon />,
  '알림 설정':   <NotifIcon />,
  '보안':        <LockIcon />,
  '연동 계정':   <LinkIcon />,
};

/* ── Toggle Switch ── */
function Toggle({ enabled, onChange }: { enabled: boolean; onChange: () => void }) {
  return (
    <button
      className={`fcst-toggle${enabled ? ' fcst-toggle--on' : ''}`}
      onClick={onChange}
      type="button"
      role="switch"
      aria-checked={enabled}
    >
      <span className="fcst-toggle-knob" />
    </button>
  );
}

/* ── Profile Settings Panel ── */
function ProfilePanel() {
  const [form, setForm] = useState<ProfileForm>({
    name: '김사라',
    team: '영업 1팀',
    position: '팀장',
    email: 'sara.kim@root-ins.com',
    phone: '010-1234-5678',
  });
  const [saved, setSaved] = useState(false);

  const handleSave = () => {
    setSaved(true);
    setTimeout(() => setSaved(false), 2000);
  };

  const FIELDS: { label: string; key: keyof ProfileForm; type?: string; placeholder?: string }[] = [
    { label: '이름',    key: 'name',     placeholder: '이름을 입력하세요' },
    { label: '소속',    key: 'team',     placeholder: '소속 팀을 입력하세요' },
    { label: '직급',    key: 'position', placeholder: '직급을 입력하세요' },
    { label: '이메일',  key: 'email',    type: 'email', placeholder: '이메일 주소를 입력하세요' },
    { label: '연락처',  key: 'phone',    type: 'tel',   placeholder: '000-0000-0000' },
  ];

  return (
    <div className="fcst-panel">
      <h2 className="fcst-panel-title">프로필 설정</h2>
      <p className="fcst-panel-desc">개인 정보 및 소속 정보를 관리합니다.</p>

      {/* Avatar section */}
      <div className="fcst-avatar-section">
        <div className="fcst-avatar-wrap">
          <div className="fcst-avatar">
            <span className="fcst-avatar-initial">{form.name[0]}</span>
          </div>
          <button className="fcst-avatar-btn" type="button">
            <CameraIcon />
            사진 변경
          </button>
        </div>
        <div className="fcst-avatar-hint">
          JPG, PNG 파일 · 최대 5MB
        </div>
      </div>

      {/* Form fields */}
      <div className="fcst-form">
        {FIELDS.map(({ label, key, type = 'text', placeholder }) => (
          <div key={key} className="fcst-form-row">
            <label className="fcst-form-label">{label}</label>
            <input
              type={type}
              className="fcst-form-input"
              value={form[key]}
              placeholder={placeholder}
              onChange={(e) => setForm({ ...form, [key]: e.target.value })}
            />
          </div>
        ))}
      </div>

      {/* Save button */}
      <div className="fcst-form-actions">
        <button className={`fcst-save-btn${saved ? ' fcst-save-btn--saved' : ''}`} onClick={handleSave} type="button">
          <SaveIcon />
          {saved ? '저장 완료!' : '저장하기'}
        </button>
      </div>
    </div>
  );
}

/* ── Notification Settings Panel ── */
function NotificationPanel() {
  const [notifications, setNotifications] = useState<NotificationSetting[]>(INITIAL_NOTIFICATIONS);

  const toggle = (id: string) => {
    setNotifications((prev) =>
      prev.map((n) => (n.id === id ? { ...n, enabled: !n.enabled } : n))
    );
  };

  return (
    <div className="fcst-panel">
      <h2 className="fcst-panel-title">알림 설정</h2>
      <p className="fcst-panel-desc">받고 싶은 알림 유형을 선택하세요.</p>

      <div className="fcst-notif-list">
        {notifications.map((n) => (
          <div key={n.id} className="fcst-notif-row">
            <div className="fcst-notif-info">
              <div className="fcst-notif-label">{n.label}</div>
              <div className="fcst-notif-desc">{n.description}</div>
            </div>
            <Toggle enabled={n.enabled} onChange={() => toggle(n.id)} />
          </div>
        ))}
      </div>
    </div>
  );
}

/* ── Security Panel ── */
function SecurityPanel() {
  return (
    <div className="fcst-panel">
      <h2 className="fcst-panel-title">보안</h2>
      <p className="fcst-panel-desc">비밀번호 및 로그인 보안을 관리합니다.</p>

      <div className="fcst-security-section">
        <div className="fcst-security-item">
          <div className="fcst-security-info">
            <div className="fcst-security-label">비밀번호 변경</div>
            <div className="fcst-security-meta">마지막 변경: 2024.03.10</div>
          </div>
          <button className="fcst-outline-btn" type="button">변경하기</button>
        </div>
        <div className="fcst-security-item">
          <div className="fcst-security-info">
            <div className="fcst-security-label">2단계 인증</div>
            <div className="fcst-security-meta">SMS 인증 설정됨</div>
          </div>
          <button className="fcst-outline-btn" type="button">관리</button>
        </div>
        <div className="fcst-security-item">
          <div className="fcst-security-info">
            <div className="fcst-security-label">로그인 기록</div>
            <div className="fcst-security-meta">최근 7일 활동 내역</div>
          </div>
          <button className="fcst-outline-btn" type="button">보기</button>
        </div>
      </div>
    </div>
  );
}

/* ── Connected Accounts Panel ── */
function LinkedAccountsPanel() {
  return (
    <div className="fcst-panel">
      <h2 className="fcst-panel-title">연동 계정</h2>
      <p className="fcst-panel-desc">외부 서비스와의 연동을 관리합니다.</p>

      <div className="fcst-linked-list">
        {[
          { name: 'Google', connected: true,  icon: '🔴' },
          { name: 'Kakao',  connected: false, icon: '🟡' },
          { name: 'Naver',  connected: false, icon: '🟢' },
        ].map((acc) => (
          <div key={acc.name} className="fcst-linked-item">
            <div className="fcst-linked-icon">{acc.icon}</div>
            <div className="fcst-linked-info">
              <div className="fcst-linked-name">{acc.name}</div>
              <div className={`fcst-linked-status${acc.connected ? ' fcst-linked-status--on' : ''}`}>
                {acc.connected ? '연동됨' : '미연동'}
              </div>
            </div>
            <button
              className={acc.connected ? 'fcst-disconnect-btn' : 'fcst-connect-btn'}
              type="button"
            >
              {acc.connected ? '연동 해제' : '연동하기'}
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}

/* ── Panel Renderer ── */
function ActivePanel({ tab }: { tab: SettingsTab }) {
  switch (tab) {
    case '프로필 설정': return <ProfilePanel />;
    case '알림 설정':   return <NotificationPanel />;
    case '보안':        return <SecurityPanel />;
    case '연동 계정':   return <LinkedAccountsPanel />;
  }
}

/* ── Main Component ── */
export default function PlannerSettings() {
  const [activeTab, setActiveTab] = useState<SettingsTab>('프로필 설정');

  return (
    <div className="fcst-page">
      {/* ── Top Header ── */}
      <div className="fcst-topheader">
        <div className="fcst-breadcrumb">
          <span className="fcst-breadcrumb-home">홈</span>
          <span className="fcst-breadcrumb-sep">/</span>
          <span className="fcst-breadcrumb-current">설정</span>
        </div>
        <div className="fcst-topheader-right">
          <div className="fcst-search-wrap">
            <span className="fcst-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcst-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcst-icon-btn" aria-label="알림">
            <BellIcon />
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcst-content">
        {/* Page Header */}
        <div className="fcst-page-header">
          <h1 className="fcst-title">설정</h1>
          <p className="fcst-subtitle">계정 정보, 알림, 보안 설정을 관리하세요.</p>
        </div>

        {/* Two-column layout */}
        <div className="fcst-layout">
          {/* Left nav */}
          <nav className="fcst-nav">
            {SETTINGS_TABS.map((tab) => (
              <button
                key={tab}
                className={`fcst-nav-item${activeTab === tab ? ' fcst-nav-item--active' : ''}`}
                onClick={() => setActiveTab(tab)}
                type="button"
              >
                <span className="fcst-nav-icon">{TAB_ICONS[tab]}</span>
                <span className="fcst-nav-label">{tab}</span>
              </button>
            ))}
          </nav>

          {/* Right content */}
          <div className="fcst-content-area">
            <ActivePanel tab={activeTab} />
          </div>
        </div>
      </div>
    </div>
  );
}
