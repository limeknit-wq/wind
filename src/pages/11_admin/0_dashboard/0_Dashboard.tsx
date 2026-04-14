import DataTable from '../../../components/shared/DataTable';

// --- Dummy data ---

const performanceColumns = [
  { key: 'division', label: '사업단', width: 100 },
  { key: 'contracts', label: '계약건수', width: 100, align: 'right' as const },
  { key: 'premium', label: '보험료', width: 120, align: 'right' as const },
  { key: 'commission', label: '수수료', width: 120, align: 'right' as const },
];

const performanceData = [
  { division: '1사업단', contracts: '128건', premium: '45,200,000', commission: '3,150,000' },
  { division: '2사업단', contracts: '95건', premium: '32,800,000', commission: '2,480,000' },
  { division: '3사업단', contracts: '112건', premium: '38,500,000', commission: '2,890,000' },
];

const inquiryColumns = [
  { key: 'inquiryNo', label: '문의번호', width: 90 },
  { key: 'title', label: '제목', width: 180 },
  { key: 'writer', label: '작성자', width: 80 },
  { key: 'status', label: '상태', width: 80, align: 'center' as const },
];

const inquiryData = [
  { inquiryNo: 'QA-0041', title: '수수료 정산 오류 문의', writer: '김설계', status: '대기' },
  { inquiryNo: 'QA-0040', title: '계약서 출력 불가', writer: '이영업', status: '처리중' },
  { inquiryNo: 'QA-0039', title: '비밀번호 초기화 요청', writer: '박대리', status: '대기' },
  { inquiryNo: 'QA-0038', title: '설계사 코드 변경 요청', writer: '최주임', status: '완료' },
];

const approvalColumns = [
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'requestType', label: '요청유형', width: 120 },
  { key: 'requestDate', label: '요청일', width: 100, align: 'center' as const },
];

const approvalData = [
  { plannerName: '홍길동', requestType: '신규등록', requestDate: '2026-04-12' },
  { plannerName: '김철수', requestType: '소속변경', requestDate: '2026-04-11' },
  { plannerName: '이영희', requestType: '퇴직처리', requestDate: '2026-04-10' },
];

const noticeColumns = [
  { key: 'title', label: '제목', width: 220 },
  { key: 'createdDate', label: '작성일', width: 100, align: 'center' as const },
  { key: 'views', label: '조회수', width: 80, align: 'right' as const },
];

const noticeData = [
  { title: '2026년 4월 수수료 정산 안내', createdDate: '2026-04-10', views: '152' },
  { title: '시스템 점검 안내 (4/20)', createdDate: '2026-04-08', views: '98' },
  { title: '신규 상품 출시 안내', createdDate: '2026-04-05', views: '234' },
  { title: '개인정보 보호교육 필수 이수', createdDate: '2026-04-01', views: '312' },
];

export default function Dashboard() {
  return (
    <div className="page-content">
      <div className="stat-bar">
        <div>
          <span className="stat-label">활동설계사</span>
          <span className="stat-value">1,234명</span>
        </div>
        <div>
          <span className="stat-label">이번달신규</span>
          <span className="stat-value">45명</span>
        </div>
        <div>
          <span className="stat-label">대기중승인</span>
          <span className="stat-value">12건</span>
        </div>
        <div>
          <span className="stat-label">미답변문의</span>
          <span className="stat-value">8건</span>
        </div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
        <div className="card">
          <div className="card-header">이번달 실적</div>
          <div className="card-body">
            <DataTable columns={performanceColumns} data={performanceData} />
          </div>
        </div>

        <div className="card">
          <div className="card-header">최근 문의</div>
          <div className="card-body">
            <DataTable columns={inquiryColumns} data={inquiryData} />
          </div>
        </div>

        <div className="card">
          <div className="card-header">설계사 승인대기</div>
          <div className="card-body">
            <DataTable columns={approvalColumns} data={approvalData} />
          </div>
        </div>

        <div className="card">
          <div className="card-header">공지사항</div>
          <div className="card-body">
            <DataTable columns={noticeColumns} data={noticeData} />
          </div>
        </div>
      </div>
    </div>
  );
}
