import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  ArrowLeftIcon,
  BrainIcon,
  CalendarIcon,
  ChatBubbleIcon,
  ChevronDownIcon as SharedChevronDownIcon,
  ChevronRightIcon,
  CopyIcon,
  HistoryIcon,
  LightbulbIcon,
  PhoneCallIcon,
  RecommendScriptIcon,
  SearchIcon,
  SparklesIcon,
  AutoScheduleIcon,
  TrashIcon,
  UploadIcon,
  XIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, FcSelect } from '../../components/fc';
import { CUSTOMERS, type CustomerDetailTab, type MemoItem } from './_customersData';

/* ── 메모 슬라이드 패널 ── */
function MemoPanel({
  open,
  onClose,
  memos,
  onAddMemo,
  onDeleteMemo,
}: {
  open: boolean;
  onClose: () => void;
  memos: MemoItem[];
  onAddMemo: (text: string) => void;
  onDeleteMemo: (id: string) => void;
}) {
  const [newMemo, setNewMemo] = useState('');
  const [memoSearch, setMemoSearch] = useState('');

  if (!open) return null;

  const filtered = memoSearch.trim()
    ? memos.filter((m) => m.text.toLowerCase().includes(memoSearch.trim().toLowerCase()))
    : memos;

  return (
    <div
      className="fcc-memo-panel-overlay"
      onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}
    >
      <div className="fcc-memo-panel">
        <div className="fcc-memo-panel-header">
          <h3 className="fcc-memo-panel-title">메모 관리</h3>
          <button className="fcc-memo-panel-close" onClick={onClose} aria-label="닫기">
            <XIcon size={18} />
          </button>
        </div>

        <div className="fcc-memo-panel-search">
          <SearchIcon />
          <input
            className="fcc-memo-panel-search-input"
            placeholder="메모 검색..."
            value={memoSearch}
            onChange={(e) => setMemoSearch(e.target.value)}
          />
        </div>

        <div className="fcc-memo-list">
          {filtered.length === 0 ? (
            <div className="fcc-memo-empty">메모가 없습니다.</div>
          ) : (
            filtered.map((m) => (
              <div key={m.id} className="fcc-modal-memo-row">
                <div className="fcc-modal-memo-text">{m.text}</div>
                <div className="fcc-modal-memo-bottom">
                  <div className="fcc-modal-memo-date">{m.date}</div>
                  <button className="fcc-modal-trash" type="button" aria-label="삭제" onClick={() => onDeleteMemo(m.id)}>
                    <TrashIcon size={18} />
                  </button>
                </div>
              </div>
            ))
          )}
        </div>

        <div className="fcc-memo-panel-input">
          <textarea
            className="fcc-memo-panel-textarea"
            placeholder="새 메모를 작성하세요..."
            rows={3}
            value={newMemo}
            onChange={(e) => setNewMemo(e.target.value)}
          />
          <button
            type="button"
            className="fcc-modal-btn fcc-modal-btn--primary"
            onClick={() => {
              if (newMemo.trim()) {
                onAddMemo(newMemo.trim());
                setNewMemo('');
              }
            }}
          >
            저장
          </button>
        </div>
      </div>
    </div>
  );
}

export default function PlannerCustomerDetail() {
  const navigate = useNavigate();
  const { id } = useParams<{ id: string }>();
  const customer = CUSTOMERS.find((c) => c.id === Number(id));

  const [activeTab, setActiveTab] = useState<CustomerDetailTab>('consult');
  const [memoPanelOpen, setMemoPanelOpen] = useState(false);
  const [filterProgress, setFilterProgress] = useState<string>('접수');
  const [filterDetailStatus, setFilterDetailStatus] = useState<string>('취소');
  const [filterDbType, setFilterDbType] = useState<string>(customer?.dbType ?? '지문적성 DB');
  const [memos, setMemos] = useState<MemoItem[]>([
    { id: '1', text: '기존 암보험 보장 범위에 대해 문의하심. 표적항암약물 허가 치료비 특약 추가 제안하였고, 긍정적인 반응 보임. 다음 통화 시 상세 견적서 안내하기로 함.', date: '2024. 10. 18 10:15' },
    { id: '2', text: '해피콜 시도, 전화 연결 안됨. 부재중 문자 남김.', date: '2024. 10. 18 10:15' },
  ]);

  if (!customer) {
    return (
      <div className="fcc-page">
        <div className="fcc-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          존재하지 않는 고객입니다.
        </div>
      </div>
    );
  }

  const tabBtnClass = (tab: CustomerDetailTab) => `fcc-modal-tab${activeTab === tab ? ' fcc-modal-tab--active' : ''}`;

  const addMemo = (text: string) => {
    setMemos((prev) => [
      {
        id: `${Date.now()}`,
        text,
        date: new Date().toLocaleString('ko-KR', { year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit' }).replace(/\./g, '.'),
      },
      ...prev,
    ]);
  };

  const deleteMemo = (id: string) => {
    setMemos((prev) => prev.filter((m) => m.id !== id));
  };

  return (
    <div className="fcc-page">
      <MemoPanel
        open={memoPanelOpen}
        onClose={() => setMemoPanelOpen(false)}
        memos={memos}
        onAddMemo={addMemo}
        onDeleteMemo={deleteMemo}
      />

      <PlannerTopBar
        breadcrumb={[
          { label: '고객 관리', onClick: () => navigate('/planner/customers') },
          { label: '고객 상세 정보' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcc-content">
        <div className="fcid-back" onClick={() => navigate('/planner/customers')}>
          <span className="fcid-back-icon"><ArrowLeftIcon /></span>
          <span className="fcid-back-text">뒤로 가기</span>
        </div>

        <div className="fcc-modal-body">
          <aside className="fcc-modal-aside">
            <div className="fcc-modal-profile">
              <div className="fcc-modal-avatar" aria-hidden="true" />
              <div className="fcc-modal-profile-text">
                <div className="fcc-modal-name">{customer.name}</div>
                <div className="fcc-modal-sub">42세 (남성) • 대기업 직장인</div>
                <div className="fcc-modal-tags">
                  <span className="fcc-modal-tag">#건강관심</span>
                  <span className="fcc-modal-tag">#자녀2명</span>
                </div>
              </div>
            </div>

            <div className="fcc-modal-kv">
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">등록일</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--readonly">{customer.registeredAt}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">휴대전화</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.phone}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">이메일</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">kim.cs@example.com</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">주소</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.address}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">상담사</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.manager} FC</div>
              </div>
            </div>

            <div className="fcc-modal-divider" />

            <div className="fcc-modal-contact">
              <button type="button" className="fcc-modal-contact-btn fcc-modal-contact-btn--call">
                <img src="/customers/call.png" alt="" width={18} height={18} />
                <span>전화 연결</span>
              </button>
              <button type="button" className="fcc-modal-contact-btn fcc-modal-contact-btn--chat">
                <img src="/customers/chat.png" alt="" width={18} height={18} />
                <span>카톡/문자</span>
              </button>
            </div>

            <div className="fcc-modal-divider" />

            <div className="fcc-modal-field">
              <div className="fcc-modal-field-label">차기 상담 일정</div>
              <div className="fcc-modal-field-input">
                <span className="fcc-modal-field-placeholder">연도-월-일 -- --:--</span>
                <span className="fcc-modal-field-icon">
                  <CalendarIcon size={18} />
                </span>
              </div>
            </div>

            <div className="fcc-modal-divider" />

            <div className="fcc-modal-field">
              <div className="fcc-modal-field-label">변경이력</div>
              <div className="fcc-modal-field-muted">이력이 없습니다.</div>
            </div>
          </aside>

          <section className="fcc-modal-main">
            {/* Top filter row */}
            <div className="fcc-modal-filterbar">
              <div className="fcc-modal-filter">
                <div className="fcc-modal-filter-label">진행 단계</div>
                <FcSelect
                  className="fcc-modal-select-wrap"
                  value={filterProgress}
                  onChange={setFilterProgress}
                  options={['접수', '진행', '완료', '취소']}
                />
              </div>
              <div className="fcc-modal-filter">
                <div className="fcc-modal-filter-label">세부 상태</div>
                <FcSelect
                  className="fcc-modal-select-wrap"
                  value={filterDetailStatus}
                  onChange={setFilterDetailStatus}
                  options={['상담 예정', '계약 완료', '보류', '취소']}
                />
              </div>
              <div className="fcc-modal-filter">
                <div className="fcc-modal-filter-label">DB 유형</div>
                <FcSelect
                  className="fcc-modal-select-wrap"
                  value={filterDbType}
                  onChange={setFilterDbType}
                  options={['지문적성 DB', '온라인', '암보험', '운전자보험', '종신보험']}
                />
              </div>
              <button className="fcc-modal-url-btn" type="button">
                파일 업로드
                <img src="/customers/upload.svg" alt="" width={18} height={18} />
              </button>
            </div>

            <div className="fcc-modal-grid">
              <div className="fcc-modal-grid-row fcc-modal-grid-row--top">
              <div className="fcc-modal-panel-card fcc-modal-panel-card--gradient">
                <div className="fcc-modal-card-head">
                  <div className="fcc-modal-card-head-left">
                    <span className="fcc-modal-card-icon">
                      <img src="/customers/star.png" alt="" width={22} height={22} />
                    </span>
                    <div className="fcc-modal-card-title">AI 실시간 코칭</div>
                  </div>
                </div>

                <div className="fcc-modal-coach-list">
                  <div className="fcc-modal-coach-item">
                    <div>
                      <div className="fcc-modal-coach-title">암보험 니즈 자극 필요</div>
                      <div className="fcc-modal-coach-desc">최근 건강검진 결과에서 <strong>간 수치 상승</strong>이 확인되었습니다. 이를 언급하며 관련 보장을 제안하세요.</div>
                    </div>
                  </div>
                  <div className="fcc-modal-coach-item">
                    <div>
                      <div className="fcc-modal-coach-title">가족력 확인</div>
                      <div className="fcc-modal-coach-desc">부모님의 고혈압 이력이 있습니다. 유전적 요인을 강조하여 사전 대비를 유도하세요.</div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="fcc-modal-panel-card fcc-modal-panel-card--gradient-line">
                <div className="fcc-modal-card-head">
                  <div className="fcc-modal-card-head-left">
                    <span className="fcc-modal-card-icon">
                      <img src="/customers/message.png" alt="" width={22} height={22} />
                    </span>
                    <div className="fcc-modal-card-title">추천 스크립트</div>
                  </div>
                  <button
                    type="button"
                    className="fcc-modal-copy-btn"
                    onClick={() => navigator.clipboard?.writeText('고객님, 지난번 건강검진 결과는 확인해보셨나요? ...')}
                  >
                    <img src="/customers/copy.svg" alt="" width={9.92} height={11.67} />
                    복사
                  </button>
                </div>
                <div className="fcc-modal-script-box">
                  고객님, 지난번 건강검진 결과는 확인해보셨나요? 특히 40대부터는 간 건강 관리가 필수적인데,
                  이번 기회에 부족한 보장을 점검해 보시는 건 어떨까요? 제가 준비한 맞춤 플랜을 5분만 설명드리고 싶습니다.
                </div>
              </div>
              </div>

              <div className="fcc-modal-grid-row fcc-modal-grid-row--bottom">
              <div className="fcc-modal-panel-card">
                <div className="fcc-modal-card-head fcc-modal-card-head--spaced">
                  <div className="fcc-modal-card-head-left">
                    <div className="fcc-modal-card-title">자동 관리 일정</div>
                  </div>
                  <button type="button" className="fcc-modal-link-btn">
                    전체보기
                  </button>
                </div>

                <div className="fcc-modal-timeline">
                  <div className="fcc-modal-timeline-item fcc-modal-timeline-item--active">
                    <div className="fcc-modal-timeline-pill">
                      <div className="fcc-modal-timeline-pill-main">오늘 14:00</div>
                      <div className="fcc-modal-timeline-pill-sub">(예정)</div>
                    </div>
                    <div className="fcc-modal-timeline-content">
                      <div className="fcc-modal-timeline-title">보장 분석: 종신보험</div>
                      <div className="fcc-modal-timeline-sub">스크립트 #3 활용 권장</div>
                    </div>
                  </div>
                  <div className="fcc-modal-timeline-item">
                    <div className="fcc-modal-timeline-pill">
                      <div className="fcc-modal-timeline-pill-main">10월 28일</div>
                      <div className="fcc-modal-timeline-pill-sub">(월)</div>
                    </div>
                    <div className="fcc-modal-timeline-content">
                      <div className="fcc-modal-timeline-title">보험료 납입 안내 문자 발송</div>
                      <div className="fcc-modal-timeline-sub">시스템 자동 발송 예정</div>
                    </div>
                  </div>
                  <div className="fcc-modal-timeline-item">
                    <div className="fcc-modal-timeline-pill">
                      <div className="fcc-modal-timeline-pill-main">11월 05일</div>
                      <div className="fcc-modal-timeline-pill-sub">(화)</div>
                    </div>
                    <div className="fcc-modal-timeline-content">
                      <div className="fcc-modal-timeline-title">생일 축하 메시지</div>
                      <div className="fcc-modal-timeline-sub">쿠폰 포함 발송</div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="fcc-modal-panel-card">
                <div className="fcc-modal-tabs" role="tablist" aria-label="고객 상세 탭">
                  <button type="button" className={tabBtnClass('consult')} role="tab" aria-selected={activeTab === 'consult'} onClick={() => setActiveTab('consult')}>
                    상담 이력
                  </button>
                  <button type="button" className={tabBtnClass('memo')} role="tab" aria-selected={activeTab === 'memo'} onClick={() => { setMemoPanelOpen(true); }}>
                    메모
                  </button>
                  <button type="button" className={tabBtnClass('admin')} role="tab" aria-selected={activeTab === 'admin'} onClick={() => setActiveTab('admin')}>
                    관리자 코멘트
                  </button>
                </div>

                <div className="fcc-modal-panel" role="tabpanel">
                  {activeTab === 'consult' ? (
                    <div className="fcc-modal-panel-inner">
                      <div className="fcc-modal-consult-box">
                        <div className="fcc-modal-card-pre">
                          {'<환급금 DB > \n\n2025-11-10\n\n■ 이 름 : 김철수\n■ 연락처 : 010-2278-5410\n■ 나이 : 40대\n■ 보혐료 : \n■ 방문주소: 경기도 안산시 감골2로 12 \n■ 특이사항: 날짜는 상관없고 오후 자택근처카페 방문 희망 / 담당자 일정 조율차 연락드리겠다 함 / 발바닥 염증 치료중'}
                        </div>
                      </div>
                      <div className="fcc-modal-actions">
                        <button type="button" className="fcc-modal-btn fcc-modal-btn--ghost">
                          <HistoryIcon size={18} />
                          타임스탬프 추가
                        </button>
                        <button type="button" className="fcc-modal-btn fcc-modal-btn--primary">
                          저장
                        </button>
                      </div>
                    </div>
                  ) : (
                    <div className="fcc-modal-panel-inner">
                      <div className="fcc-modal-admin-note">
                        &lt;지문적성 DB&gt;{'\n\n'}2025-12-01{'\n'}관리자 코멘트(조회전용)
                      </div>
                    </div>
                  )}
                </div>
              </div>
              </div>
            </div>
          </section>
        </div>
      </div>
    </div>
  );
}
