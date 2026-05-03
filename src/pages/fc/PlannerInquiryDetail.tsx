import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeftIcon, PlusIcon } from '../../components/shared/icons';
import { PlannerTopBar } from '../../components/fc';

/* ── Types ── */
interface InquiryDetail {
  id: number;
  category: string;
  status: '답변대기' | '답변완료';
  title: string;
  date: string;
  content: string;
  image?: string;
  answer?: {
    author: string;
    time: string;
    content: string;
  };
}

/* ── Static Data ── */
const INQUIRIES: InquiryDetail[] = [
  {
    id: 1,
    category: '서비스',
    status: '답변대기',
    title: '플랫폼 이용 방법 및 파트너 등급 산정 기준 문의',
    date: '2025-12-01 10:30',
    content: '안녕하세요.\n플랫폼 이용 방법과 파트너 등급 산정 기준에 대해 궁금합니다.\n현재 실버 등급인데, 골드 등급으로 승급하려면 어떤 조건을 충족해야 하는지 상세히 알려주시면 감사하겠습니다.',
  },
  {
    id: 2,
    category: '서비스',
    status: '답변대기',
    title: '앱 알림 설정했는데 푸시가 오지 않습니다.',
    date: '2025-11-21 09:15',
    content: '앱 알림 설정을 모두 켜놨는데 푸시 알림이 오지 않습니다.\n기기 설정에서도 알림을 허용해놓은 상태입니다.',
    image: '/images/inquiry-thumb-1.png',
  },
  {
    id: 3,
    category: '계정 관리',
    status: '답변완료',
    title: '비밀번호 찾기 시 본인인증 문자가 발송되지 않아요.',
    date: '2025-11-13 14:22',
    content: '비밀번호 찾기 화면에서 휴대폰 인증을 시도하면 문자가 오지 않습니다. 여러 번 재시도해봤는데 동일한 증상이 반복됩니다. \n가입 시 등록한 번호가 맞는데 혹시 인증 시스템 쪽 문제인지 확인 부탁드립니다.',
    image: '/images/inquiry-detail-screenshot.png',
    answer: {
      author: 'ROOT 고객센터',
      time: '어제 오후 4:00',
      content: '안녕하세요, 문의 주셔서 감사합니다.  확인 결과, 해당 번호로의 문자 발송이 통신사 필터링에 의해 차단된 것으로 확인되었습니다. 이런 경우 아래 두 가지 방법으로 해결하실 수 있습니다.  1. 통신사 고객센터에 스팸 필터 해제 요청 2. 이메일 인증으로 임시 변경 후 로그인 → 마이페이지에서 인증 수단 재설정  추가로 어려움이 있으시면 언제든지 문의해 주세요. \n\n감사합니다.',
    },
  },
  {
    id: 4,
    category: 'DB',
    status: '답변완료',
    title: '특정 지역(수도권) 외에 지방 DB 필터링 기능이 있나요?',
    date: '2025-10-06 11:40',
    content: '현재 수도권 위주로 DB를 활용하고 있는데, 지방 지역의 DB를 따로 필터링할 수 있는 기능이 있는지 궁금합니다.',
    answer: {
      author: 'ROOT 고객센터',
      time: '2025-10-07 10:00',
      content: '안녕하세요. DB 스토어에서 지역 필터 기능을 통해 시/도 및 시/군/구 단위로 필터링이 가능합니다. DB 스토어 > 필터 설정 > 지역 선택에서 원하시는 지역을 선택하시면 됩니다.\n\n추가 문의사항이 있으시면 말씀해 주세요.',
    },
  },
  {
    id: 5,
    category: '주문/결제',
    status: '답변완료',
    title: '법인 카드 결제 시 세금계산서 발행 프로세스 문의',
    date: '2025-09-07 16:30',
    content: '법인 카드로 결제한 건에 대해 세금계산서 발행이 가능한지, 가능하다면 어떤 절차를 거쳐야 하는지 안내 부탁드립니다.',
    answer: {
      author: 'ROOT 고객센터',
      time: '2025-09-08 09:30',
      content: '법인 카드 결제 건에 대해서는 세금계산서 발행이 가능합니다. 마이페이지 > 결제내역에서 해당 건을 선택하신 후 "세금계산서 발행 요청" 버튼을 클릭해 주시면 됩니다.\n\n발행까지 영업일 기준 1-2일 소요됩니다.',
    },
  },
  {
    id: 6,
    category: '기타',
    status: '답변완료',
    title: '사이트 내 오타 및 UI 레이아웃 깨짐 현상 제보',
    date: '2025-08-11 13:20',
    content: '사이트 일부 페이지에서 오타와 레이아웃이 깨지는 현상을 발견했습니다.',
    image: '/images/inquiry-thumb-2.png',
    answer: {
      author: 'ROOT 고객센터',
      time: '2025-08-12 11:00',
      content: '제보해 주셔서 감사합니다. 해당 이슈를 확인하여 수정 반영하였습니다. 캐시를 삭제하시거나 강력 새로고침(Ctrl+Shift+R)을 하시면 정상적으로 보이실 겁니다.\n\n감사합니다.',
    },
  },
  {
    id: 7,
    category: 'DB',
    status: '답변완료',
    title: '어제 수령한 실손보험 DB 중 중복 데이터 건 확인 요청',
    date: '2025-07-01 08:50',
    content: '어제 수령한 실손보험 DB 중 동일 고객 정보가 2건 중복되어 있는 것으로 보입니다. 확인 및 보상 처리 부탁드립니다.',
    image: '/images/inquiry-thumb-3.png',
    answer: {
      author: 'ROOT 고객센터',
      time: '2025-07-02 14:00',
      content: '확인 결과, 시스템 오류로 인한 중복 발송이 맞습니다. 중복 건에 대해서는 크레딧으로 보상 처리해 드리겠습니다. 잔여 크레딧은 마이페이지에서 확인 가능합니다.\n\n불편을 드려 죄송합니다.',
    },
  },
];


/* ── ROOT Logo Icon (small) ── */
function RootLogoSmall() {
  return (
    <svg width="43" height="43" viewBox="0 0 43 43" fill="none">
      <circle cx="21.5" cy="21.5" r="21.5" fill="#191c23" />
      <circle cx="10" cy="10" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="21.5" cy="10" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="33" cy="10" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="10" cy="21.5" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="21.5" cy="21.5" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="33" cy="21.5" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="10" cy="33" r="2.2" fill="var(--db-card-accent)" />
      <circle cx="21.5" cy="33" r="3.5" fill="var(--db-card-accent)" />
      <circle cx="33" cy="33" r="2.2" fill="var(--db-card-accent)" />
    </svg>
  );
}

/* ── Main Component ── */
export default function PlannerInquiryDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const inquiry = INQUIRIES.find((i) => i.id === Number(id));

  if (!inquiry) {
    return (
      <div className="fcn-page">
        <div className="fcn-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          존재하지 않는 문의입니다.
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
      <PlannerTopBar
        breadcrumb={[
          { label: '홈', onClick: () => navigate('/planner') },
          { label: '주요 소식 & 공지사항', onClick: () => navigate('/planner/notice') },
          { label: '나의 문의이력' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Content ── */}
      <div className="fcn-content">
        {/* Back button */}
        <div className="fcid-back" onClick={() => navigate('/planner/inquiry')}>
          <span className="fcid-back-icon"><ArrowLeftIcon /></span>
          <span className="fcid-back-text">뒤로 가기</span>
        </div>

        {/* Main card */}
        <div className="fcid-card">
          {/* Top divider */}
          <div className="fcid-divider" />

          {/* Heading */}
          <div className="fcid-heading">
            <div className="fcid-title-row">
              <span className={`fcid-status-badge${inquiry.status === '답변완료' ? ' fcid-status-badge--done' : ''}`}>
                {inquiry.status}
              </span>
              <h2 className="fcid-title">{inquiry.title}</h2>
            </div>
            <div className="fcid-meta">
              <span className="fcid-meta-label">문의유형</span>
              <span className="fcid-meta-value">{inquiry.category}</span>
              <span className="fcid-meta-sep">|</span>
              <span className="fcid-meta-label">작성일</span>
              <span className="fcid-meta-value">{inquiry.date}</span>
            </div>
          </div>

          {/* Divider */}
          <div className="fcid-divider" />

          {/* Body */}
          <div className="fcid-body">
            {inquiry.content.split('\n').map((line, i) => (
              <p key={i} className="fcid-line">{line || '\u00A0'}</p>
            ))}
            {inquiry.image && (
              <div className="fcid-image-wrap">
                <img src={inquiry.image} alt="첨부 이미지" className="fcid-image" />
              </div>
            )}
          </div>

          {/* Divider */}
          <div className="fcid-divider" />

          {/* Answer card */}
          {inquiry.answer && (
            <>
              <div className="fcid-answer">
                <div className="fcid-answer-info">
                  <RootLogoSmall />
                  <div className="fcid-answer-meta">
                    <span className="fcid-answer-author">{inquiry.answer.author}</span>
                    <span className="fcid-answer-time">{inquiry.answer.time}</span>
                  </div>
                </div>
                <div className="fcid-answer-body">
                  {inquiry.answer.content.split('\n').map((line, i) => (
                    <p key={i} className="fcid-line">{line || '\u00A0'}</p>
                  ))}
                </div>
              </div>
              <div className="fcid-divider" />
            </>
          )}
        </div>

        {/* Additional inquiry button */}
        <div className="fcid-action">
          <button className="fcid-inquiry-btn" onClick={() => navigate('/planner/inquiry')}>
            <PlusIcon size={20} />
            추가 문의하기
          </button>
        </div>
      </div>
    </div>
  );
}
