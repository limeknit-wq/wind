import { Outlet } from 'react-router-dom';
import PlannerSidebar from './PlannerSidebar';

export default function PlannerLayout() {
  return (
    <div className="planner-layout">
      <PlannerSidebar />
      <main className="planner-main">
        <Outlet />
      </main>
    </div>
  );
}
