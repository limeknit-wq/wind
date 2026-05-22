import { useEffect, useRef, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  ArrowLeftIcon,
  ArrowRightIcon,
  BrainIcon,
  CalendarIcon,
  ChatBubbleIcon,
  ChevronDownIcon as SharedChevronDownIcon,
  ChevronRightIcon,
  CopyIcon,
  HistoryIcon,
  LightbulbIcon,
  PersonIcon,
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
import editIconUrl from '../../assets/edit.svg';
import phoneIconUrl from '../../assets/phone.svg';
import mailIconUrl from '../../assets/mail.svg';
import aiInsightIconUrl from '../../assets/ai_insight.png';
import cloudUploadIconUrl from '../../assets/cloud_upload.svg';
import trashIconUrl from '../../assets/trash.svg';
import sendIconUrl from '../../assets/send.svg';
import voiceIconUrl from '../../assets/voice.svg';

interface ContactTimelineItem { id: string; date: string; content: string }
const INITIAL_TIMELINE: ContactTimelineItem[] = [
  { id: 't1', date: '2025-12-01 11:43', content: '계약 갱신 안내 통화 — 다음 주 방문 일정 협의' },
  { id: 't2', date: '2025-11-28 09:15', content: '청구서류 작성 가이드 발송' },
  { id: 't3', date: '2025-11-22 14:20', content: '자택 방문 상담 — 종신보험 리뉴얼 제안' },
  { id: 't4', date: '2025-11-15 10:08', content: '해피콜 부재중 → 콜백 예약' },
  { id: 't5', date: '2025-11-10 16:32', content: '맞춤 보장 분석 리포트 PDF 전송' },
  { id: 't6', date: '2025-11-05 09:50', content: '간 수치 검진 결과 공유 — 암보험 특약 관심 표명' },
  { id: 't7', date: '2025-10-30 13:05', content: '사무실 내방 상담 — 자녀 어린이보험 견적 안내' },
  { id: 't8', date: '2025-10-22 11:12', content: '생일 축하 메시지 + 쿠폰 발송' },
  { id: 't9', date: '2025-10-15 15:48', content: '갱신형 vs 비갱신형 차이 설명 — 자료 추가 요청' },
  { id: 't10', date: '2025-10-08 10:25', content: '보험료 자동이체 등록 안내' },
];
function formatTimelineNow(): string {
  const d = new Date();
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
}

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
  const [timelineTab, setTimelineTab] = useState<'contact' | 'voice'>('contact');
  const [contactInput, setContactInput] = useState('');
  const [contactAttachment, setContactAttachment] = useState<string | null>(null);
  const contactFileRef = useRef<HTMLInputElement | null>(null);
  const contactTimelineRef = useRef<HTMLDivElement | null>(null);
  const [timeline, setTimeline] = useState<ContactTimelineItem[]>(INITIAL_TIMELINE);
  const sortedTimeline = [...timeline].sort((a, b) => a.date.localeCompare(b.date));
  const submitContact = () => {
    const v = contactInput.trim();
    if (!v) return;
    setTimeline((prev) => [
      ...prev,
      { id: `t-${Date.now()}`, date: formatTimelineNow(), content: v },
    ]);
    setContactInput('');
    setContactAttachment(null);
  };
  useEffect(() => {
    if (timelineTab !== 'contact') return;
    const el = contactTimelineRef.current;
    if (!el) return;
    el.scrollTop = el.scrollHeight;
  }, [timelineTab, timeline.length]);
  const [mp3Files, setMp3Files] = useState<{ id: string; name: string; size: number; duration?: number }[]>([]);
  const [aiScript, setAiScript] = useState('');
  const fileInputRef = useRef<HTMLInputElement | null>(null);
  const handleMp3Upload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files ?? []);
    if (files.length === 0) return;
    const items = files.map((f) => ({
      id: `${Date.now()}-${f.name}-${Math.random().toString(36).slice(2, 8)}`,
      name: f.name,
      size: f.size,
    }));
    setMp3Files((prev) => [...prev, ...items]);
    items.forEach((item, idx) => {
      const file = files[idx];
      const url = URL.createObjectURL(file);
      const audio = new Audio();
      audio.preload = 'metadata';
      let settled = false;
      const finish = (duration: number | undefined) => {
        if (settled) return;
        settled = true;
        setMp3Files((prev) => prev.map((f) => (f.id === item.id ? { ...f, duration } : f)));
        URL.revokeObjectURL(url);
      };
      audio.addEventListener('loadedmetadata', () => {
        if (isFinite(audio.duration) && audio.duration > 0) {
          finish(audio.duration);
        } else {
          // m4a 등 streaming container 워크어라운드: 끝까지 seek → durationchange 후 진짜 값 획득
          audio.currentTime = 1e10;
          audio.addEventListener('durationchange', () => {
            if (isFinite(audio.duration) && audio.duration > 0) {
              finish(audio.duration);
              audio.currentTime = 0;
            }
          });
        }
      });
      audio.addEventListener('error', () => finish(undefined));
      audio.src = url;
    });
    e.target.value = '';
  };
  const removeMp3 = (id: string) => setMp3Files((prev) => prev.filter((f) => f.id !== id));
  const formatFileSize = (bytes: number) => {
    const mb = bytes / (1024 * 1024);
    if (mb >= 1) return `${mb.toFixed(1)} MB`;
    const kb = bytes / 1024;
    return `${kb.toFixed(0)} KB`;
  };
  const formatDuration = (seconds?: number) => {
    if (seconds == null || !isFinite(seconds)) return '--';
    const m = Math.floor(seconds / 60);
    const s = Math.floor(seconds % 60);
    return `${m}분 ${s}초`;
  };
  const handleAnalyze = () => {
    if (mp3Files.length === 0) {
      alert('분석할 음성 파일을 업로드해주세요.');
      return;
    }
    setAiScript(
      '고객님, 지난 통화에서 자녀 교육비 부담에 대해 말씀하신 부분이 인상 깊었습니다. ' +
        '말씀해주신 상황을 토대로 어린이 교육·의료비 보장을 함께 준비할 수 있는 플랜을 정리해두었는데요, ' +
        '5분만 시간을 내주시면 핵심 포인트만 빠르게 안내드리겠습니다.',
    );
  };
  const [memoPanelOpen, setMemoPanelOpen] = useState(false);
  const [filterProgress, setFilterProgress] = useState<string>('대기');
  const [filterDetailStatus, setFilterDetailStatus] = useState<string>('취소');
  const [filterDbType, setFilterDbType] = useState<string>('지문적성 DB');
  const [memos, setMemos] = useState<MemoItem[]>([]);
  const [newMemo, setNewMemo] = useState('');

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
            <div className="fcid-aside-head">
              <h2 className="fcid-aside-title">기본 정보</h2>
              <button type="button" className="fcid-aside-edit">
                <img src={editIconUrl} alt="" className="fcid-aside-edit-icon" />
                수정
              </button>
            </div>
            <div className="fcc-modal-profile">
              <div className="fcc-modal-avatar" aria-hidden="true">
                <PersonIcon size={32} />
              </div>
              <div className="fcc-modal-profile-text">
                <div className="fcc-modal-name">{customer.name}</div>
                <div className="fcc-modal-sub">{customer.age}세 ({customer.gender})</div>
              </div>
            </div>

            <div className="fcid-aside-tags">
              {customer.tags.map((t) => (
                <span key={t} className="fcc-modal-tag">#{t}</span>
              ))}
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
                <div className="fcc-modal-kv-label">직업</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.occupation}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">주소</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.address}</div>
              </div>
            </div>

            <div className="fcc-modal-divider" />

            <div className="fcc-modal-contact">
              <button type="button" className="fcc-modal-contact-btn fcc-modal-contact-btn--call">
                <img src={phoneIconUrl} alt="" width={18} height={18} />
                <span>전화하기</span>
              </button>
              <button type="button" className="fcc-modal-contact-btn fcc-modal-contact-btn--chat">
                <img src={mailIconUrl} alt="" width={19.44} height={19.44} />
                <span>문자하기</span>
              </button>
            </div>

          </aside>

          <section className="fcc-modal-main">
            <div className="fcid-status-card">
              <div className="fcid-status-card-title">상태 관리</div>
              <div className="fcid-status-card-body">
                <div className="fcc-modal-filter">
                  <div className="fcc-modal-filter-label">진행 상태</div>
                  <FcSelect
                    className="fcc-modal-select-wrap"
                    value={filterProgress}
                    onChange={setFilterProgress}
                    options={['대기', '진행', '계약', '취소']}
                  />
                </div>
                <div className="fcc-modal-filter">
                  <div className="fcc-modal-filter-label">DB 유형</div>
                  <FcSelect
                    className="fcc-modal-select-wrap"
                    value={filterDbType}
                    onChange={setFilterDbType}
                    options={['지문적성 DB', '환급금 DB', '차금차금 DB']}
                  />
                </div>
              </div>
            </div>

            <div className="fcc-modal-grid">
              <div className="fcc-modal-grid-row fcc-modal-grid-row--single">
              <div className="fcc-modal-panel-card fcc-modal-panel-card--gradient">
                <div className="fcc-modal-card-head">
                  <div className="fcc-modal-card-head-left">
                    <span className="fcc-modal-card-icon">
                      <img src={aiInsightIconUrl} alt="" width={22} height={22} />
                    </span>
                    <div className="fcc-modal-card-title">AI 인사이트</div>
                  </div>
                </div>

                <div className="fcc-modal-coach-list">
                  <div className="fcc-modal-coach-item">
                    <div>
                      <div className="fcc-modal-coach-title">오늘의 액션</div>
                      <div className="fcc-modal-coach-desc">최근 건강검진 결과에서 <strong>간 수치 상승</strong>이 확인되었습니다. 이를 언급하며 관련 보장을 제안하세요.</div>
                    </div>
                  </div>
                </div>

                <div className="fcdd-tabs fcid-detail-tabs">
                  <button
                    type="button"
                    className={`fcdd-tab${timelineTab === 'contact' ? ' active' : ''}`}
                    onClick={() => setTimelineTab('contact')}
                  >
                    접촉 타임라인
                  </button>
                  <button
                    type="button"
                    className={`fcdd-tab${timelineTab === 'voice' ? ' active' : ''}`}
                    onClick={() => setTimelineTab('voice')}
                  >
                    음성분석
                  </button>
                </div>

                {timelineTab === 'contact' && (
                  <div className="fcid-contact">
                    <div className="fcid-contact-timeline" ref={contactTimelineRef}>
                      {sortedTimeline.map((it) => (
                        <div key={it.id} className="fcid-contact-item">
                          <div className="fcid-contact-date">{it.date}</div>
                          <div className="fcid-contact-content">{it.content}</div>
                        </div>
                      ))}
                    </div>
                    <div className="fcid-contact-input">
                      <input
                        type="text"
                        className="fcid-contact-text"
                        value={contactInput}
                        onChange={(e) => setContactInput(e.target.value)}
                        onKeyDown={(e) => {
                          if (e.key === 'Enter' && !e.nativeEvent.isComposing) {
                            e.preventDefault();
                            submitContact();
                          }
                        }}
                        placeholder="내용을 입력하세요"
                      />
                      <input
                        ref={contactFileRef}
                        type="file"
                        hidden
                        onChange={(e) => {
                          const f = e.target.files?.[0];
                          if (f) setContactAttachment(f.name);
                          e.target.value = '';
                        }}
                      />
                      <button
                        type="button"
                        className="fcid-contact-attach"
                        aria-label="파일 첨부"
                        onClick={() => contactFileRef.current?.click()}
                      >
                        <img src={voiceIconUrl} alt="" width={18} height={18} />
                      </button>
                      <button type="button" className="fcid-contact-send" aria-label="보내기" onClick={submitContact}>
                        <img src={sendIconUrl} alt="" width={16} height={16} />
                      </button>
                    </div>
                    {contactAttachment && (
                      <div className="fcid-contact-attached">첨부: {contactAttachment}</div>
                    )}
                  </div>
                )}

                {timelineTab === 'voice' && (
                  <div className="fcid-voice">
                    <div className="fcid-voice-left">
                      <input
                        ref={fileInputRef}
                        type="file"
                        accept="audio/mpeg,audio/mp3,audio/wav,audio/x-wav,audio/mp4,audio/x-m4a,audio/m4a,.mp3,.wav,.m4a"
                        multiple
                        hidden
                        onChange={handleMp3Upload}
                      />
                      <div className="fcid-voice-upload-row">
                        <button
                          type="button"
                          className="fcid-voice-upload"
                          onClick={() => fileInputRef.current?.click()}
                        >
                          <img src={cloudUploadIconUrl} alt="" className="fcid-voice-upload-icon" />
                          직접 업로드
                        </button>
                        <span className="fcid-voice-upload-hint">MP3, WAV, M4A 확장자, 최대 10MB</span>
                      </div>
                      <div className="fcid-voice-files">
                        {mp3Files.length === 0 ? (
                          <div className="fcid-voice-files-empty">업로드된 파일이 없습니다.</div>
                        ) : (
                          mp3Files.map((f) => (
                            <div key={f.id} className="fcid-voice-file">
                              <div className="fcid-voice-file-info">
                                <div className="fcid-voice-file-name" title={f.name}>{f.name}</div>
                                <div className="fcid-voice-file-meta">
                                  {formatFileSize(f.size)} • {formatDuration(f.duration)}
                                </div>
                              </div>
                              <button
                                type="button"
                                className="fcid-voice-file-remove"
                                aria-label="삭제"
                                onClick={() => removeMp3(f.id)}
                              >
                                <img src={trashIconUrl} alt="" width={32} height={32} />
                              </button>
                            </div>
                          ))
                        )}
                      </div>
                      <button type="button" className="fcid-voice-analyze" onClick={handleAnalyze}>
                        <span>음성 분석하기</span>
                        <ArrowRightIcon size={16} />
                      </button>
                    </div>
                    <div className="fcid-voice-right">
                      <div className={`fcid-voice-script${aiScript ? '' : ' is-empty'}`}>
                        <div className="fcid-voice-script-title">
                          <img src={aiInsightIconUrl} alt="" className="fcid-voice-script-icon" />
                          추천 스크립트
                        </div>
                        <div className="fcid-voice-script-body">
                          {aiScript || '음성분석을 시작하면 추천 스크립트가 표시됩니다.'}
                        </div>
                      </div>
                    </div>
                  </div>
                )}
              </div>
              </div>

              <div className="fcid-status-card">
                <div className="fcid-memo-head">
                  <div className="fcid-memo-head-title">메모</div>
                  <button
                    type="button"
                    className="fcid-memo-save"
                    onClick={() => {
                      const v = newMemo.trim();
                      if (!v) return;
                      addMemo(v);
                      setNewMemo('');
                    }}
                  >
                    저장
                  </button>
                </div>
                <textarea
                  className="fcid-memo-textarea"
                  value={newMemo}
                  onChange={(e) => setNewMemo(e.target.value)}
                  placeholder="메모를 작성해 주세요."
                  rows={4}
                />
              </div>
            </div>
          </section>
        </div>
      </div>
    </div>
  );
}
