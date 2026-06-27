import { portalSections } from '../../store/menuData';
import { useAuth } from '../../contexts/AuthContext';
import { useThemeContext } from '../../contexts/ThemeContext';

const RAIL_ORDER = [
  'messenger', 'community', 'hr', 'contract', 'stats',
  'commission', 'accounting', 'compliance', 'auto', 'hq-work', 'rag',
  'groupware', 'payment', 'notice',
];

interface Props {
  activeMenu: string | null;
  onMenuClick: (key: string) => void;
  onLogoClick: () => void;
}

export default function PortalRail({ activeMenu, onMenuClick, onLogoClick }: Props) {
  const { user, logout } = useAuth();
  const { theme, toggleTheme } = useThemeContext();
  const initial = user?.name?.charAt(0) || 'R';

  return (
    <nav className="portal-rail">
      <div className="portal-rail-logo" onClick={onLogoClick}>
        <img src="/logo_mega_m.svg" alt="MEGA" className="portal-rail-logo-img" />
      </div>

      {RAIL_ORDER.map((key) => {
        const sec = portalSections[key];
        if (!sec) return null;
        const disabled = key === 'community' || key === 'auto';
        return (
          <button
            key={key}
            className={`portal-rail-item${activeMenu === key ? ' on' : ''}${disabled ? ' disabled' : ''}`}
            onClick={() => { if (!disabled) onMenuClick(key); }}
            disabled={disabled}
            aria-disabled={disabled}
          >
            <svg viewBox="0 0 24 24" dangerouslySetInnerHTML={{ __html: sec.icon }} />
            <span>{sec.railLabel || sec.label}</span>
            {sec.badge != null && sec.badge > 0 && (
              <span className="portal-rail-badge">{sec.badge}</span>
            )}
          </button>
        );
      })}

      <div className="portal-rail-spacer" />
      <button
        className="portal-rail-theme"
        onClick={toggleTheme}
        title={theme === 'light' ? '다크 모드' : '라이트 모드'}
        aria-label={theme === 'light' ? '다크 모드로 전환' : '라이트 모드로 전환'}
      >
        {theme === 'light' ? (
          <svg viewBox="0 0 24 24">
            <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
          </svg>
        ) : (
          <svg viewBox="0 0 24 24">
            <circle cx="12" cy="12" r="4" />
            <path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41" />
          </svg>
        )}
        <span>{theme === 'light' ? '다크' : '라이트'}</span>
      </button>
      <div className="portal-rail-avatar">{initial}</div>
      <button className="portal-rail-logout" onClick={logout} title="로그아웃">
        <svg viewBox="0 0 24 24">
          <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
          <polyline points="16 17 21 12 16 7" />
          <line x1="21" y1="12" x2="9" y2="12" />
        </svg>
        <span>로그아웃</span>
      </button>
    </nav>
  );
}
