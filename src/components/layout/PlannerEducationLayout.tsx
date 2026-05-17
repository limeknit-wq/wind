import { Outlet, useLocation, useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../fc';

export default function PlannerEducationLayout() {
  const location = useLocation();
  const navigate = useNavigate();

  const path = location.pathname;
  const isMyClassroom = path.startsWith('/planner/education/my-classroom');
  const isDetail = /^\/planner\/education\/\d+/.test(path);

  const breadcrumb: { label: string; onClick?: () => void }[] = [
    { label: '교육 / 특강', onClick: () => navigate('/planner/education') },
  ];
  if (isMyClassroom) {
    breadcrumb.push({ label: '나의 강의실' });
  } else if (isDetail) {
    breadcrumb.push({ label: '전체 강의', onClick: () => navigate('/planner/education') });
    breadcrumb.push({ label: '강의 상세' });
  } else {
    breadcrumb.push({ label: '전체 강의' });
  }

  return (
    <div className="fce-layout">
      <PlannerTopBar
        breadcrumb={breadcrumb}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <Outlet />
    </div>
  );
}
