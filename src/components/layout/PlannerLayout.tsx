import { Outlet } from 'react-router-dom';
import PlannerSidebar from './PlannerSidebar';
import PlannerChatbotFab from '../fc/PlannerChatbotFab';

export default function PlannerLayout() {
  return (
    <div className="planner-layout">
      <PlannerSidebar />
      <main className="planner-main">
        <Outlet />
      </main>
      <PlannerChatbotFab />
    </div>
  );
}
