import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { useNavigate, useParams, useSearchParams } from 'react-router-dom';
import {
  ArrowLeftIcon,
  ArrowRightIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  DownloadIcon,
  MicIcon,
  PersonIcon,
  TrashIcon,
} from '../../components/shared/icons';
import { recordingStore, useRecording } from '../../store/recordingStore';
import { PlannerTopBar, FcSelect, CustomerFormModal } from '../../components/fc';
import { AiCoachingPdfDocument } from '../../components/fc/AiCoachingPdf';
import { pdf } from '@react-pdf/renderer';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerCustomerContactItem,
  PlannerCustomerDetail as PlannerCustomerDetailDto,
  PlannerCustomerProgressStatus,
  PlannerCustomerVoiceItem,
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

/**
 * 음성 분석 진행 단계 표시.
 * 백엔드는 단일 PROCESSING 상태로만 노출하므로 단계는 elapsed 기준으로 추정 — 사용자 인지 부담 완화용.
 * Pro 모델은 응답이 30~60초까지 걸릴 수 있어 elapsed 단계 기준을 늘림.
 */
function VoiceAnalyzeProgress({ elapsedSec }: { elapsedSec: number }) {
  const stage = elapsedSec <= 2 ? 0 : elapsedSec <= 40 ? 1 : 2;
  const steps = [
    { label: '음성 업로드 확인' },
    { label: 'AI가 음성을 듣고 있어요' },
    { label: 'AI 코칭 정리 중' },
  ];
  return (
    <div className="fcid-voice-progress">
      <div className="fcid-voice-progress-steps">
        {steps.map((s, i) => {
          const state = i < stage ? 'done' : i === stage ? 'active' : 'pending';
          return (
            <div key={s.label} className={`fcid-voice-progress-step fcid-voice-progress-step--${state}`}>
              <span className="fcid-voice-progress-dot" />
              <span className="fcid-voice-progress-label">{s.label}</span>
            </div>
          );
        })}
      </div>
      <div className="fcid-voice-progress-elapsed">
        AI 분석 중… <strong>{elapsedSec}</strong>초 경과
      </div>
    </div>
  );
}

/**
 * AI 코칭 카테고리. 백엔드는 voiceTone/contentInsight/mood/storyConnection/recommendedScript 필드의 JSON 을 저장.
 * legacy 응답(plain text)은 recommendedScript 만 채워서 폴백.
 */
const AI_COACHING_CATEGORIES = [
  { key: 'voiceTone', label: '목소리 톤' },
  { key: 'contentInsight', label: '대화 내용' },
  { key: 'mood', label: '분위기·라포' },
  { key: 'storyConnection', label: '스토리 연결' },
  { key: 'recommendedScript', label: '추천 멘트' },
] as const;

type AiCoachingKey = (typeof AI_COACHING_CATEGORIES)[number]['key'];

function parseAiCoaching(raw: string): Partial<Record<AiCoachingKey, string>> {
  if (!raw) return {};
  const trimmed = raw.trim();
  if (!trimmed.startsWith('{')) return { recommendedScript: trimmed };
  try {
    const obj = JSON.parse(trimmed) as Record<string, unknown>;
    const out: Partial<Record<AiCoachingKey, string>> = {};
    for (const { key } of AI_COACHING_CATEGORIES) {
      const v = obj[key];
      if (typeof v === 'string' && v.trim()) out[key] = v.trim();
    }
    return Object.keys(out).length > 0 ? out : { recommendedScript: trimmed };
  } catch {
    return { recommendedScript: trimmed };
  }
}

export default function PlannerCustomerDetail() {
  const navigate = useNavigate();
  const { id } = useParams<{ id: string }>();
  const [searchParams] = useSearchParams();
  const customerId = Number(id);
  const rec = useRecording();
  const recordingThisCustomer =
    rec.target?.customerId === customerId &&
    (rec.status === 'recording' || rec.status === 'paused' || rec.status === 'finalizing');

  const [customer, setCustomer] = useState<PlannerCustomerDetailDto | null>(null);
  const [customerLoading, setCustomerLoading] = useState(true);
  const [customerError, setCustomerError] = useState(false);

  const [activeTab, setActiveTab] = useState<CustomerDetailTab>('consult');
  const [timelineTab, setTimelineTab] = useState<'contact' | 'voice' | 'report'>('contact');
  const [contactInput, setContactInput] = useState('');
  const [submittingContact, setSubmittingContact] = useState(false);
  const [contactTranscribing, setContactTranscribing] = useState(false);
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

  const handleContactVoiceTranscribe = async (file: File) => {
    if (contactTranscribing) return;
    try {
      setContactTranscribing(true);
      await plannerApi.customer.contact.voiceTranscribe(customerId, file);
      await fetchTimeline();
      // 접촉이력 추가 → AI 재계산 (백그라운드)
      void triggerAi(true);
    } catch (err) {
      alert('음성 분석 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setContactTranscribing(false);
    }
  };

  const submitContact = async () => {
    const v = contactInput.trim();
    if (!v || submittingContact) return;
    try {
      setSubmittingContact(true);
      await plannerApi.customer.contact.create(
        customerId,
        { content: v, contactedAt: new Date().toISOString(), contactType },
        null
      );
      setContactInput('');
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
  const [voiceFiles, setVoiceFiles] = useState<PlannerCustomerVoiceItem[]>([]);
  const [voiceUploading, setVoiceUploading] = useState(false);
  const [selectedVoiceId, setSelectedVoiceId] = useState<number | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);
  /**
   * 음성 분석 폴링 중인 voiceId.
   * processing 상태로 응답 받으면 set → 3초마다 getOne → ready/failed 면 unset.
   * unmount/탭 전환 시 cleanup.
   */
  const [pollingVoiceId, setPollingVoiceId] = useState<number | null>(null);
  /** processing 시각으로부터의 경과 시간(초). 1초 간격 tick. */
  const [analyzeElapsed, setAnalyzeElapsed] = useState<number>(0);

  const fetchVoiceList = useCallback(async () => {
    if (!customerId || Number.isNaN(customerId)) return;
    try {
      const res = await plannerApi.customer.voice.getList(customerId);
      const list = (res.data as unknown as PlannerCustomerVoiceItem[]) ?? [];
      setVoiceFiles(list);
      setSelectedVoiceId((prev) =>
        prev != null && list.some((v) => v.id === prev) ? prev : list[0]?.id ?? null,
      );
      // 다른 세션·탭·새로고침으로 진행 중인 분석이 있으면 자동 폴링 재개
      const stillProcessing = list.find((v) => v.analysisStatus === 'processing');
      if (stillProcessing) {
        setPollingVoiceId(stillProcessing.id);
        setAnalyzeElapsed(0);
      }
    } catch (err) {
      console.error(err);
    }
  }, [customerId]);

  // 음성분석 탭 진입 시 목록 로드 (탭 전환 시점에 lazy fetch)
  useEffect(() => {
    if (timelineTab === 'voice') void fetchVoiceList();
  }, [timelineTab, fetchVoiceList]);

  // 녹음 종료 후 "음성 분석 보기"(?tab=voice) 로 진입하면 음성탭 자동 오픈
  useEffect(() => {
    if (searchParams.get('tab') === 'voice') {
      setActiveTab('consult');
      setTimelineTab('voice');
    }
  }, [searchParams]);

  // 상담 녹음 시작 — 전역 store 로 위임 (페이지 이동해도 녹음 유지)
  const handleStartRecording = async () => {
    if (!customer) return;
    if (recordingStore.isBusy()) {
      if (rec.target?.customerId === customerId) return; // 이미 이 고객 녹음 중
      alert(`${rec.target?.customerName ?? '다른 고객'} 님 상담이 녹음 중입니다. 먼저 종료해 주세요.`);
      return;
    }
    try {
      await recordingStore.start({ customerId, customerName: customer.name });
    } catch (err) {
      alert(err instanceof Error ? err.message : '녹음을 시작할 수 없습니다.');
    }
  };

  const probeAudioDuration = (file: File): Promise<number | undefined> =>
    new Promise((resolve) => {
      const url = URL.createObjectURL(file);
      const audio = new Audio();
      audio.preload = 'metadata';
      let settled = false;
      const finish = (d?: number) => {
        if (settled) return;
        settled = true;
        URL.revokeObjectURL(url);
        resolve(d != null && isFinite(d) && d > 0 ? d : undefined);
      };
      audio.addEventListener('loadedmetadata', () => {
        if (isFinite(audio.duration) && audio.duration > 0) finish(audio.duration);
        else {
          audio.currentTime = 1e10;
          audio.addEventListener('durationchange', () => {
            if (isFinite(audio.duration) && audio.duration > 0) finish(audio.duration);
          });
        }
      });
      audio.addEventListener('error', () => finish(undefined));
      audio.src = url;
      setTimeout(() => finish(undefined), 5000);
    });

  const handleMp3Upload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files ?? []);
    e.target.value = '';
    if (files.length === 0 || !customerId) return;
    setVoiceUploading(true);
    try {
      let lastId: number | null = null;
      for (const file of files) {
        const duration = await probeAudioDuration(file);
        const res = await plannerApi.customer.voice.upload(customerId, file, duration ?? null);
        const newId = (res.data as unknown as { id: number } | null)?.id;
        if (typeof newId === 'number') lastId = newId;
      }
      // 마지막 업로드한 파일로 포커싱 이동 → 추천 스크립트 자동으로 빈 상태 (아직 미분석)
      if (lastId != null) setSelectedVoiceId(lastId);
      await fetchVoiceList();
    } catch (err) {
      alert('업로드 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setVoiceUploading(false);
    }
  };

  const removeVoice = async (voiceId: number) => {
    if (!confirm('이 음성 파일을 삭제하시겠습니까?')) return;
    try {
      await plannerApi.customer.voice.remove(customerId, voiceId);
      await fetchVoiceList();
    } catch (err) {
      alert('삭제 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  const downloadVoice = async (voiceId: number) => {
    try {
      const res = await plannerApi.customer.voice.downloadUrl(customerId, voiceId);
      const url = (res.data as unknown as { url: string } | null)?.url;
      if (url) window.open(url, '_blank');
      else alert('다운로드 URL 발급에 실패했습니다.');
    } catch (err) {
      alert('다운로드 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  const formatFileSize = (bytes: number | null) => {
    if (bytes == null) return '--';
    const mb = bytes / (1024 * 1024);
    if (mb >= 1) return `${mb.toFixed(1)} MB`;
    const kb = bytes / 1024;
    return `${kb.toFixed(0)} KB`;
  };
  const formatDuration = (seconds: number | null | undefined) => {
    if (seconds == null || !isFinite(seconds)) return '--';
    const m = Math.floor(seconds / 60);
    const s = Math.floor(seconds % 60);
    return `${m}분 ${s}초`;
  };

  const selectedVoice =
    voiceFiles.find((v) => v.id === selectedVoiceId) ?? voiceFiles[0] ?? null;
  const aiScript = selectedVoice?.aiAnalysisResult ?? '';
  const aiCoaching = useMemo(() => parseAiCoaching(aiScript), [aiScript]);
  const aiCoachingHasAny = AI_COACHING_CATEGORIES.some((c) => aiCoaching[c.key]);
  const [coachingDownloading, setCoachingDownloading] = useState(false);

  const downloadAiCoachingPdf = async () => {
    if (!aiCoachingHasAny || !selectedVoice || coachingDownloading) return;
    setCoachingDownloading(true);
    try {
      const now = new Date();
      const pad = (n: number) => String(n).padStart(2, '0');
      const generatedAtLabel =
        `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())} ` +
        `${pad(now.getHours())}:${pad(now.getMinutes())}`;
      const customerName = customer?.name?.trim() || '고객';
      const blob = await pdf(
        <AiCoachingPdfDocument
          customerName={customerName}
          recordedAtLabel={selectedVoice.registeredAt ?? undefined}
          generatedAtLabel={generatedAtLabel}
          coaching={aiCoaching}
        />
      ).toBlob();
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `AI코칭_${customerName}_${(selectedVoice.registeredAt ?? generatedAtLabel).replace(/[: ]/g, '_')}.pdf`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (err) {
      console.error('[ai-coaching-pdf]', err);
      alert('PDF 생성에 실패했습니다.');
    } finally {
      setCoachingDownloading(false);
    }
  };

  /**
   * 분석 lazy 트리거. POST /analyze 는 즉시 PROCESSING 응답 반환.
   * processing 응답 받으면 pollingVoiceId 세팅 → 별도 effect 에서 3초마다 getOne.
   * ready/failed 도달 시 폴링 해제 + (첫 분석이면) timeline 새로고침.
   */
  const handleAnalyze = async () => {
    const target = selectedVoice;
    if (!target) {
      alert('분석할 음성 파일을 업로드해주세요.');
      return;
    }
    // 이미 polling 중이면 idempotent (백엔드도 멱등)
    if (pollingVoiceId === target.id) return;
    try {
      const res = await plannerApi.customer.voice.analyze(customerId, target.id);
      const updated = res.data as unknown as PlannerCustomerVoiceItem;
      setVoiceFiles((prev) => prev.map((v) => (v.id === updated.id ? updated : v)));
      setSelectedVoiceId(updated.id);
      if (updated.analysisStatus === 'processing') {
        setPollingVoiceId(updated.id);
        setAnalyzeElapsed(0);
      } else if (updated.analysisStatus === 'failed') {
        alert('분석 실패: ' + (updated.analysisError ?? '알 수 없는 오류'));
      }
      // ready 인 경우는 백그라운드 처리가 매우 빨리 끝났을 때 (드뭄). 아래 polling effect 에서도 잡힘.
    } catch (err) {
      alert('분석 실패: ' + (err instanceof Error ? err.message : '알 수 없는 오류'));
    }
  };

  // 폴링: pollingVoiceId 있으면 3초마다 getOne. ready/failed 도착 시 stop.
  useEffect(() => {
    if (pollingVoiceId == null) return;
    let cancelled = false;
    const tick = async () => {
      try {
        const res = await plannerApi.customer.voice.getOne(customerId, pollingVoiceId);
        if (cancelled) return;
        const updated = res.data as unknown as PlannerCustomerVoiceItem;
        const wasFirstAnalysis =
          voiceFiles.find((v) => v.id === updated.id)?.analyzedAt == null
          && updated.analyzedAt != null;
        setVoiceFiles((prev) => prev.map((v) => (v.id === updated.id ? updated : v)));
        if (updated.analysisStatus === 'ready') {
          setPollingVoiceId(null);
          if (wasFirstAnalysis) void fetchTimeline(); // 서버가 transcript 를 접촉이력에 자동 INSERT 했으므로
        } else if (updated.analysisStatus === 'failed') {
          setPollingVoiceId(null);
          alert('분석 실패: ' + (updated.analysisError ?? '서버가 응답하지 못했습니다'));
        }
      } catch (err) {
        // 단발 실패는 무시 (네트워크 등). 다음 tick 에서 재시도.
        console.warn('voice poll fail:', err);
      }
    };
    // 즉시 1번 + 3초 간격
    void tick();
    const handle = window.setInterval(() => { void tick(); }, 3000);
    return () => { cancelled = true; window.clearInterval(handle); };
  }, [pollingVoiceId, customerId, voiceFiles, fetchTimeline]);

  // 경과 시간 ticker: pollingVoiceId 있는 동안만 1초 간격으로 +1
  useEffect(() => {
    if (pollingVoiceId == null) return;
    const handle = window.setInterval(() => setAnalyzeElapsed((s) => s + 1), 1000);
    return () => window.clearInterval(handle);
  }, [pollingVoiceId]);

  // 탭 떠나면 폴링 중단 (불필요한 트래픽 방지). 백엔드는 그대로 진행되므로 다시 들어오면 list 에서 상태 복원.
  useEffect(() => {
    if (timelineTab !== 'voice' && pollingVoiceId != null) {
      setPollingVoiceId(null);
    }
  }, [timelineTab, pollingVoiceId]);

  /** 현재 선택된 voice 가 polling 대상 + processing 상태인지. UI 분기용. */
  const voiceAnalyzing = pollingVoiceId != null
    && selectedVoice?.id === pollingVoiceId
    && selectedVoice?.analysisStatus === 'processing';
  const [newMemo, setNewMemo] = useState('');
  const [memoSaving, setMemoSaving] = useState(false);
  const [statusSaving, setStatusSaving] = useState(false);

  // customer.memo 가 바뀌면 textarea도 동기화 (서버 fetch 결과 반영)
  useEffect(() => {
    setNewMemo(customer?.memo ?? '');
  }, [customer?.memo]);

  // 메모 dirty 여부 (저장 버튼 활성화 조건)
  const memoDirty = (newMemo ?? '') !== (customer?.memo ?? '');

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
      // 깜빡임 방지: 전체 refetch 대신 customer 로컬 state의 memo만 갱신
      setCustomer((prev) => prev ? { ...prev, memo: newMemo.trim() || null } : prev);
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

  // 첫 로드(customer 없음 + loading)일 때만 loading 화면. refetch 중에는 기존 화면 유지 → 깜빡임 방지
  if (customerLoading && !customer) {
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
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcc-content">
        <div className="fcid-back-row">
          <div className="fcid-back" onClick={() => navigate('/planner/customers')}>
            <span className="fcid-back-icon"><ArrowLeftIcon /></span>
            <span className="fcid-back-text">뒤로 가기</span>
          </div>
          <div className="fcid-back-row-actions">
            <button
              type="button"
              className={`fcid-rec-btn${recordingThisCustomer ? ' fcid-rec-btn--live' : ''}`}
              onClick={() => void handleStartRecording()}
              disabled={recordingThisCustomer}
              title="고객 상담 내용을 노트북 마이크로 녹음합니다 (녹음 중 페이지 이동 가능)"
            >
              <MicIcon size={14} />
              <span>{recordingThisCustomer ? '상담 녹음 중…' : '상담 녹음'}</span>
            </button>
            <a
              className="fcid-plan-doc-btn"
              href="/dbstore/db-planning-document.pdf"
              download="재무설계DB_META광고_기획서.pdf"
            >
              <DownloadIcon size={14} />
              <span>DB 기획서 다운로드</span>
            </a>
          </div>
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
                <div className="fcc-modal-kv-label">지역</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">
                  {customer.region || '-'}
                </div>
              </div>
              <div className="fcc-modal-kv-row">
                <div className="fcc-modal-kv-label">주소</div>
                <div className="fcc-modal-kv-input fcc-modal-kv-input--filled">
                  {[customer.addressMain, customer.addressDetail].filter(Boolean).join(' ') || '-'}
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
                    {customer.progressStatus === '취소' && (
                      <span
                        style={{
                          marginLeft: 8,
                          padding: '3px 10px',
                          borderRadius: 12,
                          fontSize: 11,
                          fontWeight: 600,
                          background: 'rgba(148,163,184,0.18)',
                          color: '#94a3b8',
                          border: '1px solid rgba(148,163,184,0.30)',
                        }}
                      >
                        취소 상태
                      </span>
                    )}
                  </div>
                  {customer.progressStatus !== '취소' && (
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
                  )}
                </div>

                <div className="fcc-modal-coach-list">
                  <div className="fcc-modal-coach-item">
                    <div style={{ width: '100%' }}>
                      <div
                        className="fcc-modal-coach-title"
                        style={{ fontSize: 16, display: 'inline-flex', alignItems: 'center', gap: 8 }}
                      >
                        오늘의 액션
                        {customer.todayRecommendedContact &&
                          customer.todayRecommendedContact !== '-' && !aiLoading && (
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

                      {aiLoading ? (
                        <div
                          style={{
                            marginTop: 12,
                            display: 'flex',
                            alignItems: 'center',
                            gap: 10,
                            padding: '14px 16px',
                            background: 'rgba(105,89,244,0.06)',
                            border: '1px dashed rgba(105,89,244,0.30)',
                            borderRadius: 8,
                            color: 'var(--accent)',
                            fontSize: 14,
                          }}
                        >
                          <span
                            aria-hidden="true"
                            style={{
                              display: 'inline-block',
                              width: 16,
                              height: 16,
                              border: '2px solid rgba(105,89,244,0.30)',
                              borderTopColor: 'var(--accent)',
                              borderRadius: '50%',
                              animation: 'spin 0.9s linear infinite',
                            }}
                          />
                          <span>AI 분석 중입니다... (보통 3~5초)</span>
                        </div>
                      ) : (
                        <div className="fcc-modal-coach-desc" style={{ fontSize: 14, lineHeight: 1.6, marginTop: 6 }}>
                          {customer.todayAction ||
                            (customer.progressStatus === '취소'
                              ? "이미 '취소' 상태인 고객입니다. 오늘 별도 액션은 불필요합니다."
                              : '아직 추천이 없습니다. 잠시만 기다리시면 자동으로 분석됩니다.')}
                        </div>
                      )}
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
                  <button
                    type="button"
                    className={`fcdd-tab${timelineTab === 'report' ? ' active' : ''}`}
                    onClick={() => setTimelineTab('report')}
                  >
                    보고서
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
                        accept="audio/mpeg,audio/mp3,audio/wav,audio/x-wav,audio/mp4,audio/x-m4a,audio/m4a,.mp3,.wav,.m4a"
                        hidden
                        onChange={(e) => {
                          const f = e.target.files?.[0];
                          e.target.value = '';
                          if (f) void handleContactVoiceTranscribe(f);
                        }}
                      />
                      <button
                        type="button"
                        className="fcid-contact-attach"
                        aria-label="음성 분석"
                        title="음성 파일을 분석해 통화 요약을 접촉이력에 추가합니다"
                        onClick={() => contactFileRef.current?.click()}
                        disabled={contactTranscribing}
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
                    {contactTranscribing && (
                      <div className="fcid-contact-transcribing">음성 분석 중...</div>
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
                          disabled={voiceUploading}
                        >
                          <img src={cloudUploadIconUrl} alt="" className="fcid-voice-upload-icon" />
                          {voiceUploading ? '업로드 중...' : '직접 업로드'}
                        </button>
                        <span className="fcid-voice-upload-hint">MP3, WAV, M4A 확장자, 최대 20MB</span>
                      </div>
                      <div className="fcid-voice-files">
                        {voiceFiles.length === 0 ? (
                          <div className="fcid-voice-files-empty">업로드된 파일이 없습니다.</div>
                        ) : (
                          voiceFiles.map((f) => {
                            const active = selectedVoice?.id === f.id;
                            return (
                              <div
                                key={f.id}
                                className={`fcid-voice-file${active ? ' is-active' : ''}`}
                                onClick={() => setSelectedVoiceId(f.id)}
                              >
                                <div className="fcid-voice-file-info">
                                  <div className="fcid-voice-file-name" title={f.fileName}>{f.fileName}</div>
                                  <div className="fcid-voice-file-meta">
                                    {formatFileSize(f.fileSize)} • {formatDuration(f.durationSeconds)}
                                    {f.analyzedAt ? ` • 분석 ${f.analyzedAt}` : ''}
                                  </div>
                                </div>
                                <button
                                  type="button"
                                  className="fcid-voice-file-download"
                                  aria-label="원본 다운로드"
                                  title="원본 음성 파일 다운로드"
                                  onClick={(e) => {
                                    e.stopPropagation();
                                    void downloadVoice(f.id);
                                  }}
                                >
                                  <DownloadIcon size={18} />
                                </button>
                                <button
                                  type="button"
                                  className="fcid-voice-file-remove"
                                  aria-label="삭제"
                                  onClick={(e) => {
                                    e.stopPropagation();
                                    void removeVoice(f.id);
                                  }}
                                >
                                  <img src={trashIconUrl} alt="" width={32} height={32} />
                                </button>
                              </div>
                            );
                          })
                        )}
                      </div>
                      <button
                        type="button"
                        className="fcid-voice-analyze"
                        onClick={() => void handleAnalyze()}
                        disabled={voiceAnalyzing || !selectedVoice}
                      >
                        <span>
                          {voiceAnalyzing
                            ? '분석 중…'
                            : selectedVoice?.analysisStatus === 'ready'
                              ? '다시 분석하기'
                              : selectedVoice?.analysisStatus === 'failed'
                                ? '다시 시도'
                                : '음성 분석하기'}
                        </span>
                        <ArrowRightIcon size={16} />
                      </button>
                    </div>
                    <div className="fcid-voice-right">
                      <div className={`fcid-voice-script${aiScript || voiceAnalyzing ? '' : ' is-empty'}`}>
                        <div className="fcid-voice-script-title">
                          <span className="fcid-voice-script-title-text">
                            <img src={aiInsightIconUrl} alt="" className="fcid-voice-script-icon" />
                            AI 코칭
                          </span>
                          {aiCoachingHasAny && !voiceAnalyzing && (
                            <button
                              type="button"
                              className="fcid-voice-coaching-pdf-btn"
                              onClick={() => void downloadAiCoachingPdf()}
                              disabled={coachingDownloading}
                              title="PDF로 다운로드"
                            >
                              <DownloadIcon size={14} />
                              <span>{coachingDownloading ? '생성 중…' : 'PDF 다운로드'}</span>
                            </button>
                          )}
                        </div>
                        {voiceAnalyzing ? (
                          <VoiceAnalyzeProgress elapsedSec={analyzeElapsed} />
                        ) : aiCoachingHasAny ? (
                          <div className="fcid-voice-script-body fcid-voice-coaching">
                            {AI_COACHING_CATEGORIES.map((cat) => {
                              const text = aiCoaching[cat.key];
                              if (!text) return null;
                              return (
                                <section key={cat.key} className="fcid-voice-coaching-section">
                                  <h4 className="fcid-voice-coaching-label">{cat.label}</h4>
                                  <p className="fcid-voice-coaching-text">{text}</p>
                                </section>
                              );
                            })}
                          </div>
                        ) : (
                          <div className="fcid-voice-script-body">
                            음성분석을 시작하면 AI 코칭이 표시됩니다.
                          </div>
                        )}
                        {selectedVoice?.analysisStatus === 'failed' && !voiceAnalyzing && (
                          <div className="fcid-voice-script-error">
                            지난 분석이 실패했습니다: {selectedVoice.analysisError ?? '알 수 없는 오류'}
                          </div>
                        )}
                      </div>
                    </div>
                  </div>
                )}

                {timelineTab === 'report' && (
                  <CustomerReportsCard customerId={Number(id)} />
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
                    disabled={!memoDirty || memoSaving}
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

/**
 * 보고서 카드 — AI 보험 분석 등에서 생성된 PDF 목록.
 * 매칭: customerId(FC_고객 FK) OR (고객명+휴대전화 normalize) 둘 다 합산.
 */
function CustomerReportsCard({ customerId }: { customerId: number }) {
  const PAGE_SIZE = 5;
  const [items, setItems] = useState<import('../../types').PlannerReportArchiveItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(0);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await plannerApi.reportArchive.listByCustomer(customerId);
      setItems(res.data);
    } catch (e) {
      console.warn('[reports] fetch failed', e);
    } finally {
      setLoading(false);
    }
  }, [customerId]);

  useEffect(() => { void fetchList(); }, [fetchList]);

  // 0-indexed 페이지 — 교육/특강 페이지네이션 패턴과 동일
  const totalPages = Math.max(1, Math.ceil(items.length / PAGE_SIZE));
  useEffect(() => { if (page > totalPages - 1) setPage(Math.max(0, totalPages - 1)); }, [page, totalPages]);
  const visibleItems = items.slice(page * PAGE_SIZE, (page + 1) * PAGE_SIZE);
  // 페이지 버튼 목록 (현재±2 + 처음/끝 + ellipsis)
  const pageButtons = useMemo<(number | string)[]>(() => {
    if (totalPages <= 1) return [];
    const out: (number | string)[] = [];
    const last = totalPages - 1;
    const win = 2;
    for (let i = 0; i <= last; i++) {
      if (i === 0 || i === last || (i >= page - win && i <= page + win)) {
        out.push(i);
      } else if (out[out.length - 1] !== '...') {
        out.push('...');
      }
    }
    return out;
  }, [totalPages, page]);

  const handleDownload = async (id: number) => {
    try {
      const res = await plannerApi.reportArchive.downloadUrl(id);
      window.open(res.data.url, '_blank');
    } catch (e: any) {
      alert(e?.response?.data?.message || '다운로드 URL 발급에 실패했습니다.');
    }
  };

  const handlePreview = async (id: number) => {
    try {
      const res = await plannerApi.reportArchive.previewUrl(id);
      window.open(res.data.url, '_blank');
    } catch (e: any) {
      alert(e?.response?.data?.message || '미리보기 URL 발급에 실패했습니다.');
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('이 보고서를 삭제하시겠습니까?')) return;
    try {
      await plannerApi.reportArchive.remove(id);
      void fetchList();
    } catch (e: any) {
      alert(e?.response?.data?.message || '삭제에 실패했습니다.');
    }
  };

  const formatSize = (b: number): string => {
    if (b < 1024) return `${b} B`;
    if (b < 1024 * 1024) return `${(b / 1024).toFixed(1)} KB`;
    return `${(b / (1024 * 1024)).toFixed(1)} MB`;
  };

  return (
    <div className="fcid-status-card" style={{ marginTop: 16 }}>
      <div className="fcid-memo-head">
        <div className="fcid-memo-head-title">보고서</div>
      </div>
      {loading ? (
        <p style={{ color: 'var(--text-muted)', fontSize: 13, margin: '8px 0 0' }}>불러오는 중...</p>
      ) : items.length === 0 ? (
        <p style={{ color: 'var(--text-muted)', fontSize: 13, margin: '8px 0 0' }}>
          발급된 보고서가 없습니다. AI 보험 분석에서 보고서를 생성하면 자동으로 저장됩니다.
        </p>
      ) : (
        <>
          <ul className="fcid-report-list">
            {visibleItems.map((r) => (
              <li key={r.id} className="fcid-report-item">
                <img src="/customers/report-pdf.png" alt="" className="fcid-report-icon" />
                <div className="fcid-report-meta">
                  <div className="fcid-report-title">
                    {r.reportType}
                    {!r.linkedById && (
                      <span className="fcid-report-tag" title="이름+휴대전화 매칭">매칭</span>
                    )}
                  </div>
                  <div className="fcid-report-sub">
                    {r.issuedAt} · {formatSize(r.fileSize)}
                    {r.pageCount != null && ` · ${r.pageCount}p`}
                  </div>
                </div>
                <div className="fcid-report-actions">
                  <button type="button" className="fcid-report-action" onClick={() => handlePreview(r.id)}>
                    미리보기
                  </button>
                  <button type="button" className="fcid-report-action" onClick={() => handleDownload(r.id)}>
                    다운로드
                  </button>
                  <button type="button" className="fcid-report-action fcid-report-action--danger" onClick={() => handleDelete(r.id)}>
                    삭제
                  </button>
                </div>
              </li>
            ))}
          </ul>
          {pageButtons.length > 0 && (
            <div className="fce-pagination">
              <button
                type="button"
                className="fce-page-btn fce-page-btn--nav"
                disabled={page === 0}
                onClick={() => page > 0 && setPage(page - 1)}
                aria-label="이전 페이지"
              >
                <ChevronLeftIcon />
              </button>
              {pageButtons.map((p, i) =>
                typeof p === 'number' ? (
                  <button
                    key={i}
                    type="button"
                    className={`fce-page-btn${p === page ? ' fce-page-btn--active' : ''}`}
                    onClick={() => setPage(p)}
                  >
                    {p + 1}
                  </button>
                ) : (
                  <span key={i} className="fce-page-btn fce-page-btn--ellipsis">...</span>
                )
              )}
              <button
                type="button"
                className="fce-page-btn fce-page-btn--nav"
                disabled={page >= totalPages - 1}
                onClick={() => page < totalPages - 1 && setPage(page + 1)}
                aria-label="다음 페이지"
              >
                <ChevronRightIcon />
              </button>
            </div>
          )}
        </>
      )}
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

