import { useParams, useNavigate } from 'react-router-dom';

/* ── Static Data ── */
interface NoticeDetail {
  id: number;
  badge?: 'urgent' | 'system';
  badgeLabel?: string;
  category: string;
  title: string;
  author: string;
  department: string;
  date: string;
  views: number;
  content: string;
  files?: { name: string }[];
}

const NOTICES: NoticeDetail[] = [
  {
    id: 1, badge: 'urgent', badgeLabel: '중요', category: '공지사항',
    title: '2024년 2분기 자동차 보험 약관 핵심 변경사항 안내',
    author: '관리자', department: '준법감시팀', date: '2025-12-01', views: 2451,
    content: '안녕하세요, ROOT 운영팀입니다.\n\n오는 6월 1일부터 적용되는 자동차 보험 약관 개정 사항에 대해 안내드립니다.\n이번 개정안은 고객의 권익 보호와 보상 범위의 현실화를 목적으로 하고 있습니다.\n\n[주요 변경 항목]\n• 대물 배상 한도 증액 및 특약 사항 변경\n• 친환경 차량 전용 보장 문구 신설\n• 사고 처리 프로세스 간소화 적용\n\n영업 일선에 계신 설계사 분들께서는 해당 내용을 필히 숙지하시어 고객 응대에 차질 없으시길 바랍니다.\n자세한 내용은 첨부된 매뉴얼 PDF 파일을 참고해 주시기 바랍니다.',
    files: [
      { name: '2024년_2분기_자동차보험약관_변경사항안내.pdf' },
      { name: '2024년_2분기_자동차보험약관_변경사항안내.pdf' },
    ],
  },
  {
    id: 2, badge: 'system', badgeLabel: '점검', category: '공지사항',
    title: '주말 정기 서버 점검 안내 (5/25 00:00 ~ 06:00)',
    author: '관리자', department: 'IT지원팀', date: '2025-12-01', views: 1102,
    content: '시스템 안정성 향상을 위한 정기 서버 점검이 예정되어 있습니다.\n\n점검 일시: 2025년 5월 25일(토) 00:00 ~ 06:00\n영향 범위: 전체 시스템 (앱, 웹, API)\n\n점검 시간 동안 서비스 이용이 불가하오니 양해 부탁드립니다.',
  },
  {
    id: 3, category: '영업자료',
    title: '3월 우수 설계사 판매 노하우 공유 및 인터뷰 자료',
    author: '관리자', department: '영업지원팀', date: '2025-12-01', views: 1102,
    content: '3월 우수 설계사들의 판매 노하우를 공유합니다.\n\n성공적인 영업 전략과 고객 응대 팁을 참고하시기 바랍니다.',
  },
  {
    id: 4, category: '이벤트',
    title: '가정의 달 맞이 고객 감사 이벤트 당첨자 발표',
    author: '관리자', department: '마케팅팀', date: '2025-12-01', views: 431,
    content: '가정의 달 맞이 고객 감사 이벤트 당첨자를 발표합니다.\n\n당첨자 명단은 개별 SMS로 발송됩니다.\n경품 발송은 5월 말까지 순차적으로 진행됩니다.',
    files: [{ name: '이벤트_당첨자_명단.pdf' }],
  },
  {
    id: 5, category: '공지사항',
    title: 'IMS Korea, 3년 연속 고객 만족도 1위 선정 쾌거',
    author: '관리자', department: '정보보안팀', date: '2025-12-01', views: 993,
    content: 'IMS Korea가 3년 연속 고객 만족도 1위에 선정되었습니다.\n\n고객 여러분의 성원에 감사드리며, 앞으로도 최고의 서비스를 제공하겠습니다.',
    files: [{ name: '보도자료_고객만족도1위.pdf' }],
  },
  {
    id: 6, category: '보도자료',
    title: '3월 우수 설계사 판매 노하우 공유 및 인터뷰 자료',
    author: '관리자', department: '홍보팀', date: '2025-12-01', views: 124,
    content: '3월 우수 설계사들의 판매 노하우와 인터뷰 자료를 공유합니다.\n\n우수 설계사들의 성공 비결을 참고하시기 바랍니다.',
  },
  {
    id: 7, category: '영업자료',
    title: '신규 암보험 상품 \'든든한 100세\' 상품 설명서 및 FAQ',
    author: '관리자', department: '상품개발팀', date: '2025-12-01', views: 1152,
    content: '신규 암보험 상품 \'든든한 100세\'의 상품 설명서 및 자주 묻는 질문을 안내드립니다.\n\n자세한 내용은 첨부 자료를 참고해 주시기 바랍니다.',
  },
];

/* ── Icon Components ── */
function PdfIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" style={{ color: '#b2b5bd' }}>
      <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
      <polyline points="14 2 14 8 20 8" />
    </svg>
  );
}

/* ── Main Component ── */
export default function PlannerNoticeDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const noticeId = Number(id);
  const notice = NOTICES.find((n) => n.id === noticeId);
  const currentIdx = NOTICES.findIndex((n) => n.id === noticeId);
  const prevNotice = currentIdx > 0 ? NOTICES[currentIdx - 1] : null;
  const nextNotice = currentIdx < NOTICES.length - 1 ? NOTICES[currentIdx + 1] : null;

  if (!notice) {
    return (
      <div className="fcn-page">
        <div className="fcn-content" style={{ padding: 40, textAlign: 'center', color: '#b2b5bd' }}>
          존재하지 않는 공지사항입니다.
        </div>
      </div>
    );
  }

  return (
    <div className="fcn-page">
      {/* ── Chatbot FAB ── */}
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <div className="fcn-topheader">
        <div className="fcn-breadcrumb">
          <span className="fcn-breadcrumb-home" onClick={() => navigate('/planner')}>홈</span>
          <span className="fcn-breadcrumb-sep">/</span>
          <span className="fcn-breadcrumb-current">주요 소식 &amp; 공지사항</span>
        </div>
        <div className="fcn-topheader-right">
          <div className="fcn-search-wrap">
            <input type="text" className="fcn-search-input" placeholder="통합 검색 (공지, 상품, 고객)..." />
            <span className="fcn-search-icon">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
          </div>
          <button className="fcn-icon-btn fcn-icon-btn--badge" aria-label="장바구니" onClick={() => navigate('/planner/cart')}>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z" /><line x1="3" y1="6" x2="21" y2="6" /><path d="M16 10a4 4 0 0 1-8 0" />
            </svg>
            <span className="fcn-header-badge">2</span>
          </button>
          <button className="fcn-icon-btn" aria-label="알림" onClick={() => navigate('/planner/notice')}>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" />
            </svg>
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fcn-content">
        {/* Page title */}
        <h1 className="fcn-title" style={{ marginBottom: 32 }}>주요 소식 &amp; 공지사항</h1>

        {/* Detail card */}
        <div className="fcnd-card">
          {/* Header */}
          <div className="fcnd-header">
            {notice.badge && (
              <span className={`fcn-row-badge fcn-row-badge--${notice.badge}`}>
                {notice.badgeLabel || (notice.badge === 'urgent' ? '중요' : '점검')}
              </span>
            )}
            <h2 className="fcnd-title">{notice.title}</h2>
            <div className="fcnd-meta">
              <span className="fcnd-meta-label">분류</span>
              <span>{notice.category}</span>
              <span className="fcnd-meta-sep">|</span>
              <span className="fcnd-meta-label">작성일</span>
              <span>{notice.date}</span>
              <span className="fcnd-meta-sep">|</span>
              <span className="fcnd-meta-label">작성자/부서</span>
              <span>{notice.department}</span>
              <span className="fcnd-meta-label" style={{ marginLeft: 16 }}>조회</span>
              <span>{notice.views.toLocaleString()}</span>
            </div>
          </div>

          {/* Body */}
          <div className="fcnd-body">
            {notice.content.split('\n').map((line, i) => (
              <p key={i} className="fcnd-line">{line || '\u00A0'}</p>
            ))}
          </div>

          {/* Attached files */}
          {notice.files && notice.files.length > 0 && (
            <div className="fcnd-files">
              <span className="fcnd-files-label">첨부파일</span>
              <div className="fcnd-files-list">
                {notice.files.map((file, i) => (
                  <a key={i} className="fcnd-file-item" href="#" onClick={(e) => e.preventDefault()}>
                    <PdfIcon />
                    <span>{file.name}</span>
                  </a>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* Prev / Next Navigation */}
        <div className="fcnd-nav">
          {prevNotice ? (
            <div className="fcnd-nav-row" onClick={() => navigate(`/planner/notice/${prevNotice.id}`)}>
              <span className="fcnd-nav-label">이전글</span>
              <span className="fcnd-nav-sep">|</span>
              <span className="fcnd-nav-title">{prevNotice.title}</span>
            </div>
          ) : (
            <div className="fcnd-nav-row fcnd-nav-row--empty" />
          )}
          {nextNotice ? (
            <div className="fcnd-nav-row fcnd-nav-row--next" onClick={() => navigate(`/planner/notice/${nextNotice.id}`)}>
              <span className="fcnd-nav-label">다음글</span>
              <span className="fcnd-nav-sep">|</span>
              <span className="fcnd-nav-title">{nextNotice.title}</span>
            </div>
          ) : (
            <div className="fcnd-nav-row fcnd-nav-row--empty" />
          )}
        </div>

        {/* Back to list button */}
        <div className="fcnd-back-to-list">
          <button className="fcnd-list-btn" onClick={() => navigate('/planner/notice')}>
            전체 목록 보기
          </button>
        </div>
      </div>
    </div>
  );
}
