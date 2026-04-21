import { useNavigate, useLocation } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';

interface MenuItem {
  icon: string;
  label: string;
  path: string;
  badge?: number;
}

const menuItems: MenuItem[] = [
  { icon: 'dashboard', label: '대시보드', path: '/planner/dashboard' },
  { icon: 'campaign', label: '공지사항', path: '/planner/notice' },
  { icon: 'people', label: '고객관리', path: '/planner/customers' },
  { icon: 'store', label: 'DB스토어', path: '/planner/db-store' },
  { icon: 'calendar_month', label: '일정관리', path: '/planner/schedule', badge: 3 },
  { icon: 'school', label: '교육/특강', path: '/planner/education' },
  { icon: 'analytics', label: '보험분석', path: '/planner/design-request' },
  { icon: 'receipt_long', label: '보험청구', path: '/planner/claim' },
  { icon: 'bar_chart', label: '실적리포트', path: '/planner/report' },
  { icon: 'shield_person', label: '보험히어로', path: '/planner/hero' },
];

export default function PlannerSidebar() {
  const navigate = useNavigate();
  const location = useLocation();
  const { user, logout } = useAuth();

  return (
    <aside className="planner-sidebar">
      {/* Logo */}
      <div className="ps-logo" onClick={() => navigate('/planner/dashboard')}>
        <div className="ps-logo-mark">
          <span className="material-symbols-rounded">shield</span>
        </div>
        <div className="ps-logo-text-wrap">
          <span className="ps-logo-text">ROOT</span>
          <span className="ps-logo-sub">Sales OS</span>
        </div>
      </div>

      {/* Main nav */}
      <nav className="ps-nav">
        {menuItems.map((item) => (
          <button
            key={item.path}
            className={`ps-item${location.pathname === item.path ? ' active' : ''}`}
            onClick={() => navigate(item.path)}
          >
            <span className="material-symbols-rounded ps-item-icon">{item.icon}</span>
            <span className="ps-item-label">{item.label}</span>
            {item.badge != null && <span className="ps-badge">{item.badge}</span>}
          </button>
        ))}
      </nav>

      {/* Bottom */}
      <div className="ps-bottom">
        <button
          className={`ps-item${location.pathname === '/planner/settings' ? ' active' : ''}`}
          onClick={() => navigate('/planner/settings')}
        >
          <span className="material-symbols-rounded ps-item-icon">settings</span>
          <span className="ps-item-label">설정</span>
        </button>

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
