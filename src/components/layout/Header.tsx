import { topMenuItems } from '../../store/menuData';
import { useThemeContext } from '../../contexts/ThemeContext';
import { useAuth } from '../../contexts/AuthContext';
import { useFontScale } from '../../hooks/useFontScale';

interface HeaderProps {
  activeTopMenu: string;
  onTopMenuClick: (menuId: string) => void;
  onLogoClick: () => void;
}

const SunIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <circle cx="12" cy="12" r="4" />
    <path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41" />
  </svg>
);

const MoonIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
  </svg>
);

const MailIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <rect x="2" y="4" width="20" height="16" rx="2" />
    <path d="m22 7-10 5L2 7" />
  </svg>
);

const KeyIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <circle cx="7.5" cy="15.5" r="5.5" />
    <path d="m21 2-9.6 9.6" />
    <path d="m15.5 7.5 3 3L22 7l-3-3" />
  </svg>
);

const LogoutIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
    <polyline points="16 17 21 12 16 7" />
    <line x1="21" y1="12" x2="9" y2="12" />
  </svg>
);

const LayoutGridIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <rect x="3" y="3" width="7" height="7" />
    <rect x="14" y="3" width="7" height="7" />
    <rect x="14" y="14" width="7" height="7" />
    <rect x="3" y="14" width="7" height="7" />
  </svg>
);

export default function Header({ activeTopMenu, onTopMenuClick, onLogoClick }: HeaderProps) {
  const { theme, toggleTheme } = useThemeContext();
  const { logout, user } = useAuth();
  const { scale } = useFontScale('fontScale:headerNav', 1);

  return (
    <header className="header">
      <div className="header-logo" onClick={onLogoClick}>
        <span className="header-logo-text">ROOT</span>
        <span className="header-logo-sub">System beyond Technology</span>
      </div>

      <nav className="header-nav" style={{ ['--font-scale' as string]: scale } as React.CSSProperties}>
        {topMenuItems.map((item) => (
          <div
            key={item.id}
            className={`header-nav-item${activeTopMenu === item.id ? ' active' : ''}`}
            onClick={() => onTopMenuClick(item.id)}
          >
            <span className="nav-arrow">▶</span>
            {item.label}
          </div>
        ))}
      </nav>

      <div className="header-right">
        <span>{user?.admin ? '관리자(본사)' : (user?.authority || '')}</span>
        <div className="header-icon-group">
          {user?.authority === 'SUPER_ADMIN' && (
            <button
              type="button"
              className="header-icon-btn"
              title="화면 선택으로"
              onClick={() => {
                if (window.confirm('화면 선택으로 돌아가시겠습니까?')) {
                  localStorage.removeItem('selectedRole');
                  sessionStorage.setItem('skipFcAutoEntry', '1');
                  window.location.reload();
                }
              }}
            >
              <LayoutGridIcon />
            </button>
          )}
          <button
            type="button"
            className="header-icon-btn"
            onClick={toggleTheme}
            title={theme === 'light' ? '다크 모드' : '라이트 모드'}
          >
            {theme === 'light' ? <MoonIcon /> : <SunIcon />}
          </button>
          <button type="button" className="header-icon-btn" title="메일">
            <MailIcon />
          </button>
          <button type="button" className="header-icon-btn" title="비밀번호 변경">
            <KeyIcon />
          </button>
          <button
            type="button"
            className="header-icon-btn"
            onClick={logout}
            title="로그아웃"
          >
            <LogoutIcon />
          </button>
        </div>
      </div>
    </header>
  );
}
