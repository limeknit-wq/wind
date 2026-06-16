import { Outlet } from 'react-router-dom';
import PlannerSidebar from './PlannerSidebar';
import PlannerChatbotFab from '../fc/PlannerChatbotFab';
import { PlannerCartProvider } from '../../contexts/PlannerCartContext';

export default function PlannerLayout() {
  return (
    <PlannerCartProvider>
      <div className="planner-layout">
        <PlannerSidebar />
        <main className="planner-main">
          <Outlet />
        </main>
        <PlannerChatbotFab />
      </div>
    </PlannerCartProvider>
  );
}
