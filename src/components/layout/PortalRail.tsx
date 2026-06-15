import { portalSections } from '../../store/menuData';
import { useAuth } from '../../contexts/AuthContext';

const RAIL_ORDER = [
  'my-root', 'community', 'hr', 'contract', 'stats',
  'commission', 'accounting', 'compliance', 'auto', 'hq-work', 'rag',
];

interface Props {
  activeMenu: string | null;
  onMenuClick: (key: string) => void;
  onLogoClick: () => void;
}

export default function PortalRail({ activeMenu, onMenuClick, onLogoClick }: Props) {
  const { user, logout } = useAuth();
  const initial = user?.name?.charAt(0) || 'R';

  return (
    <nav className="portal-rail">
      <div className="portal-rail-logo" onClick={onLogoClick}>R</div>

      {RAIL_ORDER.map((key) => {
        const sec = portalSections[key];
        if (!sec) return null;
        return (
          <button
            key={key}
            className={`portal-rail-item${activeMenu === key ? ' on' : ''}`}
            onClick={() => onMenuClick(key)}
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
