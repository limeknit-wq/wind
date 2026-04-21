import { useEffect, useState } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';

interface SubItem {
  label: string;
  key: string;
}

interface MenuItem {
  icon: string;
  label: string;
  path: string;
  badge?: number;
  subItems?: SubItem[];
}

const menuItems: MenuItem[] = [
  { icon: 'dashboard', label: 'HOME', path: '/planner/dashboard' },
  { icon: 'campaign', label: 'AI공지사항', path: '/planner/notice' },
  { icon: 'people', label: 'AI영업지원', path: '/planner/customers' },
  {
    icon: 'store',
    label: 'DB 스토어',
    path: '/planner/db-store',
    subItems: [
      { label: '프리미엄 마켓 플레이스', key: 'market' },
      { label: '메가케어', key: 'megacare' },
      { label: '차금차금', key: 'charge' },
      { label: '다큐상조', key: 'daiku' },
      { label: '환급금 DB', key: 'refund' },
      { label: '지문적성 DB', key: 'fingerprint' },
    ],
  },
  { icon: 'calendar_month', label: 'AI일정관리', path: '/planner/schedule', badge: 3 },
  { icon: 'school', label: 'AI추천 교육특강', path: '/planner/education' },
  { icon: 'analytics', label: 'AI설계요청', path: '/planner/design-request' },
  { icon: 'receipt_long', label: 'AI보험청구', path: '/planner/claim' },
  { icon: 'bar_chart', label: '실적리포트', path: '/planner/report' },
  { icon: 'shield', label: '보험히어로', path: '/planner/hero' },
  { icon: 'settings', label: '설정', path: '/planner/settings' },
];

export default function PlannerSidebar() {
  const navigate = useNavigate();
  const location = useLocation();
  const { user, logout } = useAuth();

  const [openMenus, setOpenMenus] = useState<Record<string, boolean>>({});

  useEffect(() => {
    const next: Record<string, boolean> = {};
    for (const m of menuItems) {
      if (m.subItems && location.pathname.startsWith(m.path)) {
        next[m.path] = true;
      }
    }
    setOpenMenus((prev) => ({ ...prev, ...next }));
  }, [location.pathname]);

  const searchParams = new URLSearchParams(location.search);
  const activeSubKey = searchParams.get('item') ?? 'market';

  function toggleMenu(path: string) {
    setOpenMenus((prev) => ({ ...prev, [path]: !prev[path] }));
  }

  function handleItemClick(item: MenuItem) {
    if (item.subItems) {
      if (!location.pathname.startsWith(item.path)) {
        navigate(item.path);
      }
      toggleMenu(item.path);
      return;
    }
    navigate(item.path);
  }

  function handleSubItemClick(item: MenuItem, sub: SubItem) {
    navigate(`${item.path}?item=${sub.key}`);
  }

  return (
    <aside className="planner-sidebar">
      <div className="ps-logo" onClick={() => navigate('/planner/dashboard')}>
        <img className="ps-logo-mark" src="/logo_img.svg" alt="ROOT 로고 마크" width={28} height={28} />
        <img className="ps-logo-word" src="/logo.svg" alt="ROOT" />
      </div>

      <nav className="ps-nav">
        {menuItems.map((item) => {
          const hasSub = !!item.subItems;
          const isOnPath = location.pathname.startsWith(item.path);
          const isActive = hasSub ? isOnPath : location.pathname === item.path;
          const isOpen = hasSub && (openMenus[item.path] ?? isOnPath);

          return (
            <div key={item.path} className="ps-group">
              <button
                className={`ps-item${isActive ? ' active' : ''}${hasSub ? ' has-sub' : ''}`}
                onClick={() => handleItemClick(item)}
              >
                <span className="material-symbols-rounded ps-item-icon">{item.icon}</span>
                <span className="ps-item-label">{item.label}</span>
                {item.badge != null && <span className="ps-badge">{item.badge}</span>}
                {hasSub && (
                  <span className={`material-symbols-rounded ps-item-caret${isOpen ? ' open' : ''}`}>
                    keyboard_arrow_down
                  </span>
                )}
              </button>

              {hasSub && isOpen && (
                <div className="ps-submenu">
                  {item.subItems!.map((sub) => {
                    const isSubActive = isOnPath && activeSubKey === sub.key;
                    return (
                      <button
                        key={sub.key}
                        className={`ps-subitem${isSubActive ? ' active' : ''}`}
                        onClick={() => handleSubItemClick(item, sub)}
                      >
                        <span className="ps-subitem-label">{sub.label}</span>
                      </button>
                    );
                  })}
                </div>
              )}

              {(item.path === '/planner/db-store' || item.path === '/planner/report') && <div className="ps-divider" />}
            </div>
          );
        })}
      </nav>

      <div className="ps-bottom">
        <div className="ps-user">
          <div className="ps-avatar">
            <img src="/claim/fccl-user-avatar.png" alt="사용자 프로필" width={40} height={40} style={{ borderRadius: '50%', objectFit: 'cover', display: 'block' }} />
          </div>
          <div className="ps-user-info">
            <span className="ps-user-name">{user?.name || '김사라'} 팀장</span>
            <span className="ps-user-role">우수 설계사</span>
          </div>
          <button className="ps-logout-btn" onClick={logout} title="로그아웃">
            <span className="material-symbols-rounded">logout</span>
          </button>
        </div>
      </div>
    </aside>
  );
}
