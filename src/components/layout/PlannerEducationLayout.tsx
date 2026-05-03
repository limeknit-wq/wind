import { Outlet, useLocation, useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../fc';

export default function PlannerEducationLayout() {
  const location = useLocation();
  const navigate = useNavigate();

  const activeTabLabel =
    location.pathname.startsWith('/planner/education/my-classroom') ? '나의 강의실' : '전체 강의';

  return (
    <div className="fce-layout">
      <PlannerTopBar
        breadcrumb={[
          { label: '교육 / 특강', onClick: () => navigate('/planner/education') },
          { label: activeTabLabel },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <Outlet />
    </div>
  );
}
