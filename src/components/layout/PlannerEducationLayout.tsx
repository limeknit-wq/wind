import { NavLink, Outlet, useLocation } from 'react-router-dom';

const EDU_TABS = [
  { label: '전체 강의', path: '/planner/education' },
  { label: '나의 강의실', path: '/planner/education/my-classroom' },
] as const;

export default function PlannerEducationLayout() {
  const location = useLocation();

  // 강의 상세/플레이어 페이지에서는 공통 탭을 보여주지 않음
  const isDetailPage = /\/planner\/education\/\d+/.test(location.pathname);
  if (isDetailPage) {
    return <Outlet />;
  }

  return (
    <div className="fce-layout">
      <div className="fce-layout-header">
        <h1 className="fce-layout-title">
          교육 / 특강 <span className="fce-beta">BETA</span>
        </h1>
        <div className="fce-layout-tabs">
          {EDU_TABS.map((tab) => (
            <NavLink
              key={tab.path}
              to={tab.path}
              end
              className={({ isActive }) => `fce-layout-tab${isActive ? ' fce-layout-tab--active' : ''}`}
            >
              {tab.label}
            </NavLink>
          ))}
        </div>
      </div>
      <Outlet />
    </div>
  );
}
