import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';

export default function PlannerPremiumCompare() {
  const navigate = useNavigate();

  return (
    <div className="fcn-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '설계 요청', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: '보험료 비교' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcn-content">
        <PlannerPageHeader
          title="보험료 비교"
          subtitle="여러 보험사의 보험료를 비교하고 추천 상품을 확인하세요."
        />

        <div style={{ padding: 60, textAlign: 'center', color: 'var(--text-muted)' }}>
          준비 중입니다.
        </div>
      </div>
    </div>
  );
}
