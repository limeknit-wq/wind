import { topMenuItems } from '../../store/menuData';

interface HeaderProps {
  activeTopMenu: string;
  onTopMenuClick: (menuId: string) => void;
}

export default function Header({ activeTopMenu, onTopMenuClick }: HeaderProps) {
  return (
    <header className="header">
      <div className="header-logo" onClick={() => onTopMenuClick(topMenuItems[0].id)}>
        <span className="header-logo-text">MEGA</span>
        <span className="header-logo-sub">Member of Excellent General Agency</span>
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
        <span style={{ cursor: 'pointer' }} title="메일">&#x1F4E7;</span>
        <span>|</span>
        <span style={{ cursor: 'pointer' }} title="비밀번호 변경">&#x1F512;</span>
        <span style={{ cursor: 'pointer' }}>로그아웃</span>
        <span>|</span>
        <span style={{ cursor: 'pointer' }} title="로그아웃">&#x25CB;&#x2192;</span>
      </div>
    </header>
  );
}
