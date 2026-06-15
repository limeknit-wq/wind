import { useEffect, useState } from 'react';
import FcModal from './FcModal';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerSurveyListItem,
  PlannerSurveyDetail,
  PlannerSurveyResponseEnvelope,
} from '../../types';

/**
 * AI 사전 설문지 — 발송 / 불러오기 2-tab 모달.
 *
 * - 좌측 고객정보(이름·휴대전화)는 부모(PlannerInsuranceDesign)가 prefill 로 넘김
 * - 탭1 "알림톡 발송": 입력값으로 즉시 발송, 결과 배너 표시
 * - 탭2 "불러오기": 이름·전화 정확 일치 + 완료 응답만 노출, 선택 후 적용
 * - 적용 시 onApply(detail) — 부모가 응답을 보유했다가 보고서 생성 시 navigate state 로 전달 (Phase D)
 */
export interface PlannerSurveyModalProps {
  open: boolean;
  onClose: () => void;
  prefillName: string;
  prefillPhone: string;
  prefillBirth?: string;            // YYYY-MM-DD
  /** 응답 적용 시 호출 (탭2). 부모는 envelope 보유 + 모달 닫음. */
  onApply: (detail: PlannerSurveyDetail) => void;
  /** 현재 적용 중인 응답 id (있으면 표시용). */
  appliedId?: number | null;
}

type Tab = 'send' | 'load';
type SendStatus = 'idle' | 'sending' | 'success' | 'fail';

export default function PlannerSurveyModal({
  open, onClose, prefillName, prefillPhone, prefillBirth, onApply, appliedId,
}: PlannerSurveyModalProps) {
  const [tab, setTab] = useState<Tab>('send');

  // ── 발송 탭 state ──
  const [sendStatus, setSendStatus] = useState<SendStatus>('idle');
  const [sendError, setSendError] = useState<string | null>(null);
  const [sendUrl, setSendUrl] = useState<string | null>(null);

  // ── 불러오기 탭 state ──
  const [matches, setMatches] = useState<PlannerSurveyListItem[]>([]);
  const [matchLoading, setMatchLoading] = useState(false);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [applyBusy, setApplyBusy] = useState(false);
  const [applyError, setApplyError] = useState<string | null>(null);

  const nameOk = prefillName.trim().length > 0;
  const phoneOk = prefillPhone.replace(/\D/g, '').length >= 10;
  const customerReady = nameOk && phoneOk;

  // 모달 열릴 때마다 리셋
  useEffect(() => {
    if (!open) return;
    setTab('send');
    setSendStatus('idle');
    setSendError(null);
    setSendUrl(null);
    setSelectedId(appliedId ?? null);
    setApplyError(null);
  }, [open, appliedId]);

  // 불러오기 탭 진입 시 또는 prefill 변경 시 매칭 자동 조회
  useEffect(() => {
    if (!open || tab !== 'load') return;
    if (!customerReady) {
      setMatches([]);
      return;
    }
    setMatchLoading(true);
    plannerApi.survey.match({
      customerName: prefillName.trim(),
      phone: prefillPhone.replace(/\D/g, ''),
    })
      .then((res) => setMatches(res.data ?? []))
      .catch(() => setMatches([]))
      .finally(() => setMatchLoading(false));
  }, [open, tab, customerReady, prefillName, prefillPhone]);

  const handleSend = () => {
    if (!customerReady) {
      setSendError('좌측 고객정보 이름·휴대전화를 먼저 입력해 주세요.');
      setSendStatus('fail');
      return;
    }
    setSendStatus('sending');
    setSendError(null);
    setSendUrl(null);
    plannerApi.survey.send({
      customerName: prefillName.trim(),
      phone: prefillPhone,
      birthDate: prefillBirth || undefined,
    })
      .then((res) => {
        const data = res.data;
        if (data.alimtalkStatus === 'SENT') {
          setSendStatus('success');
          setSendUrl(data.surveyUrl);
        } else {
          setSendStatus('fail');
          setSendError(data.alimtalkError || `발송 실패 (${data.alimtalkStatus ?? 'unknown'})`);
          setSendUrl(data.surveyUrl);  // URL 은 발급됐으므로 노출
        }
      })
      .catch((e: any) => {
        setSendStatus('fail');
        setSendError(e?.response?.data?.message || e?.message || '발송 중 오류가 발생했습니다.');
      });
  };

  const handleApply = () => {
    if (selectedId == null) {
      setApplyError('적용할 응답을 선택해 주세요.');
      return;
    }
    setApplyBusy(true);
    setApplyError(null);
    plannerApi.survey.getDetail(selectedId)
      .then((res) => {
        onApply(res.data);
        onClose();
      })
      .catch((e: any) => {
        setApplyError(e?.response?.data?.message || e?.message || '응답을 불러오지 못했습니다.');
      })
      .finally(() => setApplyBusy(false));
  };

  const renderSendTab = () => (
    <div className="fcsurvey-tab-body">
      <div className="fcsurvey-prefill-card">
        <div className="fcsurvey-prefill-row">
          <span className="fcsurvey-prefill-label">고객명</span>
          <span className="fcsurvey-prefill-value">{prefillName || '-'}</span>
        </div>
        <div className="fcsurvey-prefill-row">
          <span className="fcsurvey-prefill-label">휴대전화</span>
          <span className="fcsurvey-prefill-value">{prefillPhone || '-'}</span>
        </div>
        <div className="fcsurvey-prefill-row">
          <span className="fcsurvey-prefill-label">생년월일</span>
          <span className="fcsurvey-prefill-value">{prefillBirth || '미입력 (선택)'}</span>
        </div>
      </div>

      <p className="fcsurvey-help">
        위 정보로 카카오 알림톡이 발송됩니다. 고객이 설문지를 제출하면 "불러오기" 탭에서 확인할 수 있어요.
      </p>

      {sendStatus === 'success' && (
        <div className="fcsurvey-banner fcsurvey-banner--success">
          <span>✓ 알림톡을 발송했어요.</span>
          {sendUrl && (
            <span className="fcsurvey-banner-sub">{sendUrl}</span>
          )}
        </div>
      )}
      {sendStatus === 'fail' && (
        <div className="fcsurvey-banner fcsurvey-banner--error">
          <span>발송에 실패했어요{sendError ? ` — ${sendError}` : ''}</span>
          {sendUrl && (
            <span className="fcsurvey-banner-sub">설문지 링크는 발급됨: {sendUrl}</span>
          )}
        </div>
      )}
    </div>
  );

  const renderLoadTab = () => (
    <div className="fcsurvey-tab-body">
      {!customerReady && (
        <p className="fcsurvey-empty">좌측 고객정보 이름·휴대전화를 먼저 입력해 주세요.</p>
      )}
      {customerReady && matchLoading && (
        <p className="fcsurvey-empty">불러오는 중...</p>
      )}
      {customerReady && !matchLoading && matches.length === 0 && (
        <p className="fcsurvey-empty">
          이 고객의 완료된 설문지가 없어요. 발송 탭에서 알림톡을 먼저 보내주세요.
        </p>
      )}
      {customerReady && !matchLoading && matches.length > 0 && (
        <div className="fcsurvey-list">
          {matches.map((item) => (
            <label
              key={item.id}
              className={`fcsurvey-list-item${selectedId === item.id ? ' is-selected' : ''}`}
            >
              <input
                type="radio"
                name="fcsurvey-pick"
                checked={selectedId === item.id}
                onChange={() => setSelectedId(item.id)}
              />
              <div className="fcsurvey-list-meta">
                <div className="fcsurvey-list-row">
                  <span className="fcsurvey-list-date">제출 {formatDateTime(item.completedAt ?? item.sentAt)}</span>
                  {appliedId === item.id && (
                    <span className="fcsurvey-list-applied">적용 중</span>
                  )}
                </div>
                <div className="fcsurvey-list-sub">
                  발송 {formatDateTime(item.sentAt)} · 만료 {formatDateTime(item.expiresAt)}
                </div>
              </div>
            </label>
          ))}
        </div>
      )}
      {applyError && (
        <div className="fcsurvey-banner fcsurvey-banner--error">{applyError}</div>
      )}
    </div>
  );

  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="AI 멘토링 고객 사전 설문지"
      size="md"
      className="fcsurvey-modal"
      footer={
        tab === 'send' ? (
          <>
            <button type="button" className="fcia-modal-cancel" onClick={onClose}>닫기</button>
            <button
              type="button"
              className="fcia-modal-confirm"
              onClick={handleSend}
              disabled={!customerReady || sendStatus === 'sending'}
            >
              {sendStatus === 'sending' ? '발송 중...' : '알림톡 보내기'}
            </button>
          </>
        ) : (
          <>
            <button type="button" className="fcia-modal-cancel" onClick={onClose}>닫기</button>
            <button
              type="button"
              className="fcia-modal-confirm"
              onClick={handleApply}
              disabled={selectedId == null || applyBusy}
            >
              {applyBusy ? '적용 중...' : '선택 응답 적용'}
            </button>
          </>
        )
      }
    >
      <div className="fcsurvey-tabs">
        <button
          type="button"
          className={`fcsurvey-tab${tab === 'send' ? ' is-active' : ''}`}
          onClick={() => setTab('send')}
        >
          알림톡 보내기
        </button>
        <button
          type="button"
          className={`fcsurvey-tab${tab === 'load' ? ' is-active' : ''}`}
          onClick={() => setTab('load')}
        >
          불러오기
        </button>
      </div>
      {tab === 'send' ? renderSendTab() : renderLoadTab()}
    </FcModal>
  );
}

function formatDateTime(iso: string | null | undefined): string {
  if (!iso) return '-';
  // ISO_LOCAL_DATE_TIME (yyyy-MM-ddTHH:mm:ss[.SSS]) → "yyyy-MM-dd HH:mm"
  const m = iso.match(/^(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2})/);
  return m ? `${m[1]} ${m[2]}` : iso;
}

/** 헬퍼 — 부모가 envelope 만 받고 싶을 때 편하게 추출. */
export function extractEnvelope(detail: PlannerSurveyDetail): PlannerSurveyResponseEnvelope | null {
  return detail.response ?? null;
}
