import { topMenuItems } from '../../store/menuData';
import { useThemeContext } from '../../contexts/ThemeContext';
import { useAuth } from '../../contexts/AuthContext';

interface HeaderProps {
  activeTopMenu: string;
  onTopMenuClick: (menuId: string) => void;
}

export default function Header({ activeTopMenu, onTopMenuClick }: HeaderProps) {
  const { theme, toggleTheme } = useThemeContext();
  const { logout } = useAuth();

  return (
    <header className="header">
      <div className="header-logo" onClick={() => onTopMenuClick(topMenuItems[0].id)}>
        <span className="header-logo-text">ROOT</span>
        <span className="header-logo-sub">System beyond Technology</span>
      </div>

      <nav className="header-nav">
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
        <span className="header-right-user">공동대표 (COCEO)</span>
        <span>관리자(본사)</span>
        <span>|</span>
        <button className="theme-toggle" onClick={toggleTheme} title={theme === 'light' ? '다크 모드' : '라이트 모드'}>
          {theme === 'light' ? '🌙' : '☀️'}
        </button>
        <span>|</span>
        <span style={{ cursor: 'pointer' }} title="메일">&#x1F4E7;</span>
        <span>|</span>
        <span style={{ cursor: 'pointer' }} title="비밀번호 변경">&#x1F512;</span>
        <span style={{ cursor: 'pointer', color: '#fff' }} onClick={logout}>로그아웃</span>
        <span>|</span>
        <span style={{ cursor: 'pointer' }} title="로그아웃" onClick={logout}>&#x25CB;&#x2192;</span>
      </div>
    </header>
  );
}
