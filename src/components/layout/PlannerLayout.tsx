import { Outlet } from 'react-router-dom';
import PlannerSidebar from './PlannerSidebar';
import PlannerChatbotFab from '../fc/PlannerChatbotFab';
import RecordingBar from '../fc/RecordingBar';
import { PlannerCartProvider } from '../../contexts/PlannerCartContext';
import { SubscriptionProvider } from '../../contexts/SubscriptionContext';

export default function PlannerLayout() {
  return (
    <PlannerCartProvider>
      <SubscriptionProvider>
        <div className="planner-layout">
          <PlannerSidebar />
          <main className="planner-main">
            <Outlet />
          </main>
          <RecordingBar />
          <PlannerChatbotFab />
        </div>
      </SubscriptionProvider>
    </PlannerCartProvider>
  );
}
