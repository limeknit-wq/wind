import { Outlet, useLocation, useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../fc';

export default function PlannerEducationLayout() {
  const location = useLocation();
  const navigate = useNavigate();

  const path = location.pathname;
  const isMyClassroom = path.startsWith('/planner/education/my-classroom');
  const isPlay = /^\/planner\/education\/\d+\/play/.test(path);
  const isDetail = !isPlay && /^\/planner\/education\/\d+/.test(path);

  const breadcrumb: { label: string; onClick?: () => void }[] = [
    { label: '교육 / 특강', onClick: () => navigate('/planner/education') },
  ];
  if (isMyClassroom) {
    breadcrumb.push({ label: '나의 강의실' });
  } else if (isPlay) {
    // 학습 화면 — 구매한 강의를 보는 경로라 나의 강의실에서 진입한 것으로 표시
    breadcrumb.push({ label: '나의 강의실', onClick: () => navigate('/planner/education/my-classroom') });
    breadcrumb.push({ label: '학습 중' });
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
