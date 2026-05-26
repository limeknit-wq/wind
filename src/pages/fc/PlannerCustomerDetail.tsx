import { useCallback, useEffect, useRef, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  ArrowLeftIcon,
  ArrowRightIcon,
  PersonIcon,
  TrashIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, FcSelect, CustomerFormModal } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerCustomerContactItem,
  PlannerCustomerDetail as PlannerCustomerDetailDto,
  PlannerCustomerProgressStatus,
  PlannerCustomerWriteRequest,
} from '../../types';
import type { CustomerDetailTab } from './_customersData';
import editIconUrl from '../../assets/edit.svg';
import phoneIconUrl from '../../assets/phone.svg';
import mailIconUrl from '../../assets/mail.svg';
import aiInsightIconUrl from '../../assets/ai_insight.png';
import starFillIconUrl from '../../assets/star_fill.svg';
import starEmptyIconUrl from '../../assets/star_empty.svg';
import refreshIconUrl from '../../assets/refresh.svg';
import cloudUploadIconUrl from '../../assets/cloud_upload.svg';
import trashIconUrl from '../../assets/trash.svg';
import sendIconUrl from '../../assets/send.svg';
import voiceIconUrl from '../../assets/voice.svg';

const DB_TYPE_OPTION_LIST = [
  { code: '지문적성db', label: '지문적성' },
  { code: '환급금db', label: '환급금' },
  { code: '차금차금db', label: '차금차금' },
  { code: '메가케어db', label: '메가케어' },
  { code: '다큐상조db', label: '다큐상조' },
  { code: '기타db', label: '기타' },
] as const;
const DB_TYPE_LABELS = DB_TYPE_OPTION_LIST.map((d) => d.label);
const DB_TYPE_LABEL_TO_CODE: Record<string, string> = Object.fromEntries(
  DB_TYPE_OPTION_LIST.map((d) => [d.label, d.code])
);
const DB_TYPE_CODE_TO_LABEL: Record<string, string> = Object.fromEntries(
  DB_TYPE_OPTION_LIST.map((d) => [d.code, d.label])
);

const PROGRESS_OPTIONS: PlannerCustomerProgressStatus[] = ['대기', '진행', '계약', '취소'];

export default function PlannerCustomerDetail() {
  const navigate = useNavigate();
  const { id } = useParams<{ id: string }>();
  const customerId = Number(id);

  const [customer, setCustomer] = useState<PlannerCustomerDetailDto | null>(null);
  const [customerLoading, setCustomerLoading] = useState(true);
  const [customerError, setCustomerError] = useState(false);

  const [activeTab, setActiveTab] = useState<CustomerDetailTab>('consult');
  const [timelineTab, setTimelineTab] = useState<'contact' | 'voice'>('contact');
  const [contactInput, setContactInput] = useState('');
  const [contactAttachment, setContactAttachment] = useState<File | null>(null);
  const [submittingContact, setSubmittingContact] = useState(false);
  const contactFileRef = useRef<HTMLInputElement | null>(null);
  const contactTimelineRef = useRef<HTMLDivElement | null>(null);
  const [timeline, setTimeline] = useState<PlannerCustomerContactItem[]>([]);

  const fetchCustomer = useCallback(async () => {
    if (!customerId || Number.isNaN(customerId)) {
      setCustomerError(true);
      setCustomerLoading(false);
      return;
    }
    try {
      setCustomerLoading(true);
      const res = await plannerApi.customer.getDetail(customerId);
      setCustomer(res.data);
      setCustomerError(false);
    } catch (err) {
      console.error(err);
      setCustomerError(true);
    } finally {
      setCustomerLoading(false);
    }
  }, [customerId]);

  const fetchTimeline = useCallback(async () => {
    if (!customerId || Number.isNaN(customerId)) return;
    try {
      const res = await plannerApi.customer.contact.getList(customerId);
      setTimeline(res.data as unknown as PlannerCustomerContactItem[]);
    } catch (err) {
      console.error(err);
    }
  }, [customerId]);

  useEffect(() => {
    void fetchCustomer();
    void fetchTimeline();
  }, [fetchCustomer, fetchTimeline]);

  const [editOpen, setEditOpen] = useState(false);
  const [aiLoading, setAiLoading] = useState(false);

  /** AI 추천 호출 (1명) — 접촉이력 변경/새로고침 버튼 트리거. */
  const triggerAi = useCallback(async (force: boolean) => {
    if (!customer || aiLoading) return;
    try {
      setAiLoading(true);
      await plannerApi.customer.recommendAi([customer.id], force);
      await fetchCustomer();
    } catch (err) {
      console.warn('AI 추천 호출 실패:', err);
    } finally {
      setAiLoading(false);
    }
  }, [customer, aiLoading, fetchCustomer]);

  /** 즐겨찾기 토글. */
  const handleToggleFavorite = async () => {
    if (!customer) return;
    try {
      await plannerApi.customer.toggleFavorite(customer.id);
      await fetchCustomer();
    } catch (err) {
      alert('즐겨찾기 변경 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  /** 접촉유형 — 기본 '기타'. 입력창 왼쪽 드롭다운에서 변경. */
  type ContactType = '전화' | '문자' | '방문' | '기타';
  const [contactType, setContactType] = useState<ContactType>('기타');

  const submitContact = async () => {
    const v = contactInput.trim();
    if (!v || submittingContact) return;
    try {
      setSubmittingContact(true);
      await plannerApi.customer.contact.create(
        customerId,
        { content: v, contactedAt: new Date().toISOString(), contactType },
        contactAttachment
      );
      setContactInput('');
      setContactAttachment(null);
      setContactType('기타');
      await fetchTimeline();
      // 접촉이력 추가 → AI 재계산 (백그라운드)
      void triggerAi(true);
    } catch (err) {
      alert('접촉이력 등록 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setSubmittingContact(false);
    }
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
  const [newMemo, setNewMemo] = useState('');
  const [memoSaving, setMemoSaving] = useState(false);
  const [statusSaving, setStatusSaving] = useState(false);

  // customer.memo 가 바뀌면 textarea도 동기화 (서버 fetch 결과 반영)
  useEffect(() => {
    setNewMemo(customer?.memo ?? '');
  }, [customer?.memo]);

  const handleStatusChange = async (next: PlannerCustomerProgressStatus) => {
    if (!customer || statusSaving) return;
    try {
      setStatusSaving(true);
      await plannerApi.customer.changeStatus(customer.id, { progressStatus: next });
      await fetchCustomer();
    } catch (err) {
      alert('상태 변경 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setStatusSaving(false);
    }
  };

  // 단일 필드(DB유형) 변경 — PUT은 모든 필드를 보내야 하므로 현재 customer를 base로 patch한 후 전송
  const handleDbTypeChange = async (label: string) => {
    if (!customer) return;
    const code = DB_TYPE_LABEL_TO_CODE[label];
    if (!code) return;
    const body: PlannerCustomerWriteRequest = {
      name: customer.name,
      phone: customer.phone,
      birthDate: customer.birthDate ?? '',
      gender: customer.gender === '모름' ? null : customer.gender,
      occupation: customer.occupation,
      email: customer.email,
      region: customer.region,
      addressMain: customer.addressMain,
      addressDetail: customer.addressDetail,
      dbTypeCode: code,
      progressStatus: customer.progressStatus,
      consultAt: customer.consultAt
        ? customer.consultAt.replace(' ', 'T') + ':00'
        : null,
      tags: customer.tags,
      memo: customer.memo,
    };
    try {
      await plannerApi.customer.update(customer.id, body);
      await fetchCustomer();
    } catch (err) {
      alert('DB유형 변경 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  const handleMemoSave = async () => {
    if (!customer || memoSaving) return;
    const body: PlannerCustomerWriteRequest = {
      name: customer.name,
      phone: customer.phone,
      birthDate: customer.birthDate ?? '',
      gender: customer.gender === '모름' ? null : customer.gender,
      occupation: customer.occupation,
      email: customer.email,
      region: customer.region,
      addressMain: customer.addressMain,
      addressDetail: customer.addressDetail,
      dbTypeCode: customer.dbTypeCode,
      progressStatus: customer.progressStatus,
      consultAt: customer.consultAt
        ? customer.consultAt.replace(' ', 'T') + ':00'
        : null,
      tags: customer.tags,
      memo: newMemo.trim() || null,
    };
    try {
      setMemoSaving(true);
      await plannerApi.customer.update(customer.id, body);
      await fetchCustomer();
    } catch (err) {
      alert('메모 저장 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setMemoSaving(false);
    }
  };

  /** 상세 진입 시 stale이면 자동 AI 호출 */
  useEffect(() => {
    if (customer && customer.todayActionStale && !aiLoading) {
      void triggerAi(false);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [customer?.id, customer?.todayActionStale]);

  const handleDeleteContact = async (contactId: number) => {
    if (!confirm('이 접촉이력을 삭제하시겠습니까?')) return;
    try {
      await plannerApi.customer.contact.remove(customerId, contactId);
      await fetchTimeline();
      void triggerAi(true);
    } catch (err) {
      alert('삭제 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  if (customerLoading) {
    return (
      <div className="fcc-page">
        <div className="fcc-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          불러오는 중...
        </div>
      </div>
    );
  }

  if (customerError || !customer) {
    return (
      <div className="fcc-page">
        <div className="fcc-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          존재하지 않는 고객입니다.
        </div>
      </div>
    );
  }

  const tabBtnClass = (tab: CustomerDetailTab) => `fcc-modal-tab${activeTab === tab ? ' fcc-modal-tab--active' : ''}`;

  return (
    <div className="fcc-page">
      <CustomerFormModal
        open={editOpen}
        onClose={() => setEditOpen(false)}
        mode="edit"
        customerId={customer.id}
        initial={customer}
        onSaved={() => void fetchCustomer()}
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
              <div style={{ display: 'inline-flex', alignItems: 'center', gap: 8 }}>
                <h2 className="fcid-aside-title" style={{ margin: 0 }}>기본 정보</h2>
                <button
                  type="button"
                  aria-label={customer.favorite ? '즐겨찾기 해제' : '즐겨찾기 추가'}
                  onClick={() => void handleToggleFavorite()}
                  style={{
                    background: 'transparent',
                    border: 'none',
                    cursor: 'pointer',
                    padding: 0,
                    display: 'inline-flex',
                    alignItems: 'center',
                    transform: 'translateY(1px)',
                  }}
                >
                  <img
                    src={customer.favorite ? starFillIconUrl : starEmptyIconUrl}
                    alt=""
                    width={22}
                    height={22}
                  />
                </button>
              </div>
              <button type="button" className="fcid-aside-edit" onClick={() => setEditOpen(true)}>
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
                <div className="fcc-modal-sub">{customer.age ?? '-'}세 ({customer.gender})</div>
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
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.email ?? '-'}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">직업</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">{customer.occupation ?? '-'}</div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">주소</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">
                  {[customer.addressMain, customer.addressDetail].filter(Boolean).join(' ') || customer.region || '-'}
                </div>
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
                    value={customer.progressStatus}
                    onChange={(v) => void handleStatusChange(v as PlannerCustomerProgressStatus)}
                    options={[...PROGRESS_OPTIONS]}
                  />
                </div>
                <div className="fcc-modal-filter">
                  <div className="fcc-modal-filter-label">DB 유형</div>
                  <FcSelect
                    className="fcc-modal-select-wrap"
                    value={DB_TYPE_CODE_TO_LABEL[customer.dbTypeCode] ?? customer.dbTypeLabel}
                    onChange={(v) => void handleDbTypeChange(v)}
                    options={[...DB_TYPE_LABELS]}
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
                  <button
                    type="button"
                    aria-label="AI 다시 분석"
                    onClick={() => void triggerAi(true)}
                    disabled={aiLoading}
                    style={{
                      background: 'var(--accent)',
                      border: 'none',
                      borderRadius: 8,
                      padding: '6px 14px',
                      fontSize: 13,
                      fontWeight: 600,
                      cursor: aiLoading ? 'wait' : 'pointer',
                      color: '#FFFFFF',
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: 6,
                      opacity: aiLoading ? 0.7 : 1,
                    }}
                  >
                    <img
                      src={refreshIconUrl}
                      alt=""
                      width={18}
                      height={18}
                      style={{ filter: 'brightness(0) invert(1)' }}
                    />
                    <span>{aiLoading ? '분석 중...' : '다시 분석'}</span>
                  </button>
                </div>

                <div className="fcc-modal-coach-list">
                  <div className="fcc-modal-coach-item">
                    <div>
                      <div
                        className="fcc-modal-coach-title"
                        style={{ fontSize: 16, display: 'inline-flex', alignItems: 'center', gap: 8 }}
                      >
                        오늘의 액션
                        {customer.todayRecommendedContact &&
                          customer.todayRecommendedContact !== '-' && (
                            <span
                              style={{
                                padding: '3px 10px',
                                borderRadius: 12,
                                fontSize: 12,
                                fontWeight: 600,
                                ...contactTypeBadgeStyle(
                                  customer.todayRecommendedContact as
                                    | '전화' | '문자' | '방문' | '일정' | '기타'
                                ),
                              }}
                            >
                              {customer.todayRecommendedContact}
                            </span>
                          )}
                      </div>
                      <div className="fcc-modal-coach-desc" style={{ fontSize: 14, lineHeight: 1.6, marginTop: 6 }}>
                        {aiLoading
                          ? 'AI 분석 중입니다...'
                          : (customer.todayAction || '아직 추천이 없습니다. 다시 분석을 눌러 분석을 시작하세요.')}
                      </div>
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
                      {timeline.length === 0 && (
                        <div style={{ padding: 16, color: 'var(--text-muted)', textAlign: 'center' }}>
                          접촉 이력이 없습니다.
                        </div>
                      )}
                      {timeline.map((it) => (
                        <div
                          key={it.id}
                          className="fcid-contact-item"
                          style={{ position: 'relative', paddingRight: 36 }}
                        >
                          <button
                            type="button"
                            aria-label="삭제"
                            onClick={() => void handleDeleteContact(it.id)}
                            style={{
                              position: 'absolute',
                              top: 10,
                              right: 10,
                              background: 'transparent',
                              border: 'none',
                              cursor: 'pointer',
                              padding: 4,
                              color: 'var(--text-muted)',
                              display: 'inline-flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                            }}
                          >
                            <TrashIcon size={18} />
                          </button>
                          <div className="fcid-contact-date">
                            {it.contactedAt}
                            {it.contactType && (
                              <span
                                style={{
                                  marginLeft: 10,
                                  padding: '3px 12px',
                                  borderRadius: 12,
                                  fontSize: 13,
                                  fontWeight: 600,
                                  ...contactTypeBadgeStyle(it.contactType),
                                }}
                              >
                                {it.contactType}
                              </span>
                            )}
                          </div>
                          <div className="fcid-contact-content">
                            {it.content}
                            {it.attachment && (
                              <span style={{ marginLeft: 8, color: 'var(--text-muted)', fontSize: 13 }}>
                                · 첨부: {it.attachment.fileName}
                              </span>
                            )}
                          </div>
                        </div>
                      ))}
                    </div>
                    <div className="fcid-contact-input">
                      <FcSelect
                        value={contactType}
                        onChange={(v) => setContactType(v as ContactType)}
                        options={['전화', '문자', '방문', '기타']}
                        width={90}
                        dropUp
                      />
                      <input
                        type="text"
                        className="fcid-contact-text"
                        value={contactInput}
                        onChange={(e) => setContactInput(e.target.value)}
                        onKeyDown={(e) => {
                          if (e.key === 'Enter' && !e.nativeEvent.isComposing) {
                            e.preventDefault();
                            void submitContact();
                          }
                        }}
                        placeholder="내용을 입력하세요"
                        disabled={submittingContact}
                      />
                      <input
                        ref={contactFileRef}
                        type="file"
                        hidden
                        onChange={(e) => {
                          const f = e.target.files?.[0];
                          if (f) setContactAttachment(f);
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
                      <button
                        type="button"
                        className="fcid-contact-send"
                        aria-label="보내기"
                        onClick={() => void submitContact()}
                        disabled={submittingContact}
                      >
                        <img src={sendIconUrl} alt="" width={16} height={16} />
                      </button>
                    </div>
                    {contactAttachment && (
                      <div className="fcid-contact-attached">첨부: {contactAttachment.name}</div>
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
                    onClick={() => void handleMemoSave()}
                    disabled={memoSaving}
                  >
                    {memoSaving ? '저장 중...' : '저장'}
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

/** 접촉유형 뱃지 색상 — '일정' 포함 (일정 모듈 연동 시 자동 사용). */
function contactTypeBadgeStyle(
  t: '전화' | '문자' | '방문' | '일정' | '기타'
): React.CSSProperties {
  switch (t) {
    case '전화': return { background: '#dbeafe', color: '#1d4ed8', borderColor: '#bfdbfe' };
    case '문자': return { background: '#dcfce7', color: '#15803d', borderColor: '#bbf7d0' };
    case '방문': return { background: '#fef3c7', color: '#a16207', borderColor: '#fde68a' };
    case '일정': return { background: '#fce7f3', color: '#be185d', borderColor: '#fbcfe8' };
    case '기타': return { background: '#f3e8ff', color: '#7e22ce', borderColor: '#e9d5ff' };
  }
}

