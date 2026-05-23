import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import downloadIconUrl from '../../assets/download.svg';

export default function PlannerInsuranceReport() {
  const navigate = useNavigate();

  return (
    <div className="fcid-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '설계 요청', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: 'AI 보험 분석', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: '보고서 출력' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcid-content">
        <PlannerPageHeader
          title="AI 보험분석 보고서 출력"
          subtitle="고객 정보와 건강 데이터를 연결하세요."
        />

        <div className="fcid-card">
          <h2 className="fcid-card-title">미리보기</h2>
          <div className="fcid-pdf-placeholder" />
          <div className="fcid-report-actions">
            <button type="button" className="fcc-excel-btn fcc-excel-btn--download">
              <img src={downloadIconUrl} alt="" className="fcc-excel-btn-icon" />
              다운로드
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
