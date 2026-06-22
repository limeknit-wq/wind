import { useDeferredValue, useEffect, useMemo, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { PDFDownloadLink, pdf } from '@react-pdf/renderer';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import ReportPreviewPanel from '../../components/fc/insurance_report/PreviewPanel';
import Report, { ALL_SECTION_KEYS, type ReportSectionKey } from '../../components/fc/insurance_report/Report';
import { buildReport } from '../../components/fc/insurance_report/mapper';
import { computeSaju } from '../../components/fc/insurance_report/engines/saju-engine';
import { plannerApi } from '../../api/100_planner';
import type { ContractInfoData, HealthCheckupData } from '../../api/codef';
import type { InsuranceReport, SajuResult } from '../../types/insurance_report';
import { stripPhoneNumber } from '../../utils/phone';
import aiInsightIconUrl from '../../assets/ai_insight.png';

interface SectionOption {
  key: ReportSectionKey;
  label: string;
  desc: string;
  pages: number;
}

const SECTIONS: SectionOption[] = [
  { key: 'holdings',             label: '보유계약 리스트',           desc: '보유계약 요약 + 상세',           pages: 8 },
  { key: 'treatment',            label: '진료 및 투약 내역',         desc: '병원 방문 + 처방약 동선',        pages: 2 },
  { key: 'bioAge',               label: '생체나이 분석',             desc: '건강검진 기반 생체나이',         pages: 2 },
  // ── advanced 전용 (survey 없으면 자동 제외) ──
  { key: 'surveySummary',        label: '설문 응답 요약',            desc: '사전 설문 10문항 정리',          pages: 1 },
  { key: 'financeCoaching',      label: '재무·자산 코칭',            desc: '현금흐름·대차·은퇴 시뮬',        pages: 3 },
  { key: 'careerAnalysis',       label: '직업·커리어 분석',          desc: '직군 리스크 + 시나리오',         pages: 2 },
  { key: 'personalityAnalysis',  label: '성향·가치관 분석',          desc: '6대 축 + 의사결정 스타일',       pages: 1 },
  { key: 'familyAnalysis',       label: '가족·관계 분석',            desc: '구성원 + 샌드위치 + 결론',        pages: 1 },
  // ────────────────────────────────────────
  { key: 'overall',              label: '종합 분석',                 desc: '질병·암·의료비·노후',           pages: 5 },
  { key: 'health',               label: '건강분석 (정밀 검진 추천)', desc: '검진 우선순위 추천',             pages: 2 },
  { key: 'diseaseRisk',          label: '질병 위험도 & 보장 분석',  desc: '9종 질병별 분석',                pages: 10 },
  { key: 'cancerRisk',           label: '암 위험도 & 보장 분석',    desc: '10종 암별 분석',                 pages: 11 },
  { key: 'recommended',          label: '이번달 추천 상품',          desc: '부족 담보 기반 추천',            pages: 2 },
  { key: 'recommendedFc',        label: '이번달 추천 상품 (FC 전용)', desc: '시책·수수료 포함 — 고객 비공개', pages: 1 },
  { key: 'keyConcernCoaching',   label: '핵심 고민 & AI 코칭',       desc: 'Q10 + 4과제 + 생애 타임라인',    pages: 2 },
  { key: 'saju',                 label: '사주풀이',                  desc: '연간 운세 분석',                 pages: 2 },
  { key: 'appendix',             label: '부록',                      desc: '통계 · 약관 참고자료',           pages: 3 },
];

/** advanced 전용 키 — 기본 분석에서는 패널에서도 숨김. */
const ADVANCED_SECTION_KEYS: ReadonlySet<ReportSectionKey> = new Set([
  'surveySummary', 'financeCoaching', 'careerAnalysis',
  'personalityAnalysis', 'familyAnalysis', 'keyConcernCoaching',
]);

const FIXED_PAGES = 4; // 표지 + 소개 + 위험도 가이드 + 목차

// PlannerInsuranceDesign 에서 보고서 다운로드 버튼 누를 때 넘기는 state 형태.
interface ReportState {
  health: HealthCheckupData;
  treatment?: unknown;
  contract?: ContractInfoData | null;
  customer: {
    name?: string;
    gender?: '남' | '여';
    birthDate?: string; // YYYYMMDD
    /** 표시/저장용 휴대전화 (입력 형식 무관) */
    phone?: string;
    /** 고객 검색 모달에서 선택했으면 FC_고객.id */
    customerId?: number;
    /** 사주풀이용 — "양력"/"음력"/null. */
    calendarType?: string;
    /** 사주풀이 시주 산출용 (0~23). null 가능. */
    birthHour?: number | null;
    /** 보조 (분, 0~59). */
    birthMinute?: number | null;
  };
  /** 고급 분석 — 사전 설문 응답 봉투. 없으면 자동 'basic' 모드. */
  survey?: import('../../types/insurance_report').SurveyEnvelope;
  /** AdvancedReport 백엔드 캐시 키 (UUID v4 hex 32자). */
  surveyToken?: string;
  /** 'advanced' 면 신규 6개 INDEX 활성. */
  analysisLevel?: 'basic' | 'advanced';
}

const SAJU_TIMEOUT_MS = 120_000;
const LOADING_STAGE_BOUNDARIES_SEC = [25, 70]; // 0~24s 보험, 25~69s 건강, 70~120s 사주 (Phase C 토정비결 추가 반영)

/**
 * 보고서 생성 중 로딩 상태 — 사주 enrichment 대기 동안 표시.
 *
 * 시각 표현:
 * - 펄스 글로우 AI 아이콘 (메인 시선 끌기)
 * - 단계 chip 3개 (보험 → 건강 → 사주) — elapsed 기준 자동 진행
 * - 진행 바 (15초 기준 % 채움)
 * - 경과 시간 카운터
 *
 * 단계 시간은 추정치 — 실제 작업은 사주 외 거의 즉시 완료되지만 사용자 인지 부담 완화용 단계 표시.
 */
function ReportLoadingState({ isAdvanced }: { isAdvanced?: boolean }) {
  const [elapsedSec, setElapsedSec] = useState(0);
  useEffect(() => {
    const handle = window.setInterval(() => setElapsedSec((s) => s + 1), 1000);
    return () => window.clearInterval(handle);
  }, []);
  const totalSec = SAJU_TIMEOUT_MS / 1000;
  const pct = Math.min(100, Math.round((elapsedSec / totalSec) * 100));
  // 고급 분석은 4-stage (사주 + AI 멘토링 코칭 병렬), 기본은 3-stage.
  const boundaries = isAdvanced ? [20, 50, 85] : LOADING_STAGE_BOUNDARIES_SEC;
  const currentStage =
    isAdvanced
      ? (elapsedSec < boundaries[0] ? 0
          : elapsedSec < boundaries[1] ? 1
            : elapsedSec < boundaries[2] ? 2
              : 3)
      : (elapsedSec < boundaries[0] ? 0
          : elapsedSec < boundaries[1] ? 1
            : 2);
  const stages = isAdvanced ? [
    { label: '보험 계약 데이터 정리' },
    { label: '건강검진·진료 분석' },
    { label: 'AI 사주풀이 생성' },
    { label: 'AI 멘토링 코칭 생성 (재무·직업·가족·핵심고민)' },
  ] : [
    { label: '보험 계약 데이터 정리' },
    { label: '건강검진·진료 분석' },
    { label: 'AI 사주풀이 생성' },
  ];
  return (
    <div className="fcir-loading">
      <div className="fcir-loading-orb">
        <div className="fcir-loading-orb-pulse" aria-hidden="true" />
        <img src={aiInsightIconUrl} alt="" className="fcir-loading-orb-icon" />
      </div>
      <h3 className="fcir-loading-title">AI가 보고서를 만들고 있어요</h3>
      <p className="fcir-loading-desc">사주풀이까지 분석한 뒤 미리보기가 나타납니다.</p>
      <ul className="fcir-loading-steps">
        {stages.map((s, i) => {
          const state = i < currentStage ? 'done' : i === currentStage ? 'active' : 'pending';
          return (
            <li key={s.label} className={`fcir-loading-step fcir-loading-step--${state}`}>
              <span className="fcir-loading-step-dot" aria-hidden="true">
                {state === 'done' ? '✓' : ''}
              </span>
              <span>{s.label}</span>
            </li>
          );
        })}
      </ul>
      <div className="fcir-loading-progress" role="progressbar" aria-valuemin={0} aria-valuemax={100} aria-valuenow={pct}>
        <div className="fcir-loading-progress-bar" style={{ width: `${pct}%` }} />
      </div>
      <div className="fcir-loading-elapsed">
        최대 {totalSec}초 · <strong>{elapsedSec}s</strong>
      </div>
    </div>
  );
}

export default function PlannerInsuranceReport() {
  const navigate = useNavigate();
  const location = useLocation();
  const state = location.state as ReportState | null;

  // 데이터 없이 직접 진입한 경우 — Design 으로 안내.
  // (새로고침 시 navigate state 가 보존되긴 하지만 안전망)
  const hasData = !!state?.health;

  const baseReport: InsuranceReport | null = useMemo(() => {
    if (!hasData || !state) return null;
    return buildReport({
      health: state.health,
      contract: state.contract ?? undefined,
      treatment: state.treatment,
      survey: state.survey,
      analysisLevel: state.analysisLevel,
      customer: {
        ...(state.customer ?? {}),
        // 사주풀이용 — Design 단계에서 customer 풀세트가 들어왔으면 그대로 전달.
        // 없으면 백엔드가 양력+시주미상 처리.
      },
    });
  }, [hasData, state]);

  // 사주풀이 비동기 enrichment.
  // PDF 는 사주 완료(또는 timeout) 후 1회만 렌더링 → react-pdf 중복 생성 회피.
  const [saju, setSaju] = useState<SajuResult | null>(null);
  const [sajuReady, setSajuReady] = useState(false);  // 사주 도착 OR timeout
  useEffect(() => {
    if (!baseReport) return;
    let cancelled = false;
    setSaju(null);
    setSajuReady(false);
    const timeout = setTimeout(() => { if (!cancelled) setSajuReady(true); }, SAJU_TIMEOUT_MS);
    computeSaju(baseReport)
      .then((result) => {
        if (cancelled) return;
        setSaju(result ?? null);
      })
      .finally(() => {
        if (!cancelled) setSajuReady(true);
        clearTimeout(timeout);
      });
    return () => { cancelled = true; clearTimeout(timeout); };
  }, [baseReport]);

  // 고급 분석 enrichment — 3-way Gemini Pro. analysisLevel==='advanced' + survey 둘 다 있어야 호출.
  // 사주풀이와 동일 패턴 (lazy + 3s 폴링, 120s timeout). PENDING 상태에선 3초 간격 재호출.
  const [advanced, setAdvanced] = useState<import('../../types/insurance_report').AdvancedReportData | null>(null);
  const [advancedReady, setAdvancedReady] = useState(false);
  useEffect(() => {
    if (!baseReport) return;
    if (baseReport.analysisLevel !== 'advanced' || !baseReport.survey) {
      setAdvanced(null);
      setAdvancedReady(true);
      return;
    }
    const surveyToken = state?.surveyToken ?? null;
    if (!surveyToken) {
      setAdvanced(null);
      setAdvancedReady(true);
      return;
    }

    let cancelled = false;
    setAdvanced(null);
    setAdvancedReady(false);
    const timeout = setTimeout(() => { if (!cancelled) setAdvancedReady(true); }, SAJU_TIMEOUT_MS);

    const body = {
      surveyToken,
      customer: baseReport.customer as unknown as Record<string, unknown>,
      survey: baseReport.survey as unknown as Record<string, unknown>,
      bioAge: baseReport.estimates as unknown as Record<string, unknown>,
      contractSummary: baseReport.insurance?.totals as unknown as Record<string, unknown>,
    };
    const poll = () => {
      if (cancelled) return;
      plannerApi.advancedReport.trigger(body)
        .then((res) => {
          if (cancelled) return;
          const data = res.data;
          if (data.status === 'READY') {
            setAdvanced({
              surveySummary: data.surveySummary as any,
              personality: data.personality as any,
              finance: data.finance as any,
              career: data.career as any,
              family: data.family as any,
              coreConcern: data.coreConcern as any,
            });
            setAdvancedReady(true);
            clearTimeout(timeout);
          } else if (data.status === 'FAILED') {
            setAdvanced(null);
            setAdvancedReady(true);
            clearTimeout(timeout);
          } else {
            // PENDING — 3초 후 폴링
            setTimeout(poll, 3000);
          }
        })
        .catch(() => {
          if (!cancelled) {
            setAdvanced(null);
            setAdvancedReady(true);
            clearTimeout(timeout);
          }
        });
    };
    poll();
    return () => { cancelled = true; clearTimeout(timeout); };
  }, [baseReport, state]);

  // ★ sajuReady && advancedReady 둘 다 true 일 때만 객체 생성.
  // 한 쪽만 먼저 도착하면 reportWithSaju 가 새 객체로 두 번 변경 → PDFViewer 가 두 번 렌더 (사용자 인지: "리프레시").
  // 둘 다 ready 후 한 번만 합치면 PDFViewer 도 한 번만 마운트.
  const reportWithSaju: InsuranceReport | null = useMemo(() => {
    if (!baseReport) return null;
    if (!sajuReady || !advancedReady) return null;
    const estimates = { ...baseReport.estimates };
    if (saju) estimates.saju = saju;
    if (advanced) estimates.advanced = advanced;
    return { ...baseReport, estimates };
  }, [baseReport, saju, advanced, sajuReady, advancedReady]);

  // 출력 항목 — 초기 전체 선택. 단 recommendedFc 는 시책·수수료 포함이라 고객 노출 위험 → 기본 OFF.
  const [enabledSections, setEnabledSections] = useState<Set<ReportSectionKey>>(
    () => {
      const s = new Set(ALL_SECTION_KEYS);
      s.delete('recommendedFc');
      return s;
    },
  );
  const toggleSection = (key: ReportSectionKey) => {
    setEnabledSections((prev) => {
      const next = new Set(prev);
      if (next.has(key)) next.delete(key); else next.add(key);
      return next;
    });
  };
  const allOn = enabledSections.size === ALL_SECTION_KEYS.length;
  const toggleAll = () => {
    setEnabledSections(allOn ? new Set() : new Set(ALL_SECTION_KEYS));
  };
  const estimatedPages = useMemo(
    () => FIXED_PAGES + SECTIONS.reduce((sum, s) => sum + (enabledSections.has(s.key) ? s.pages : 0), 0),
    [enabledSections],
  );

  // PDF 재생성은 무겁다 — 체크박스 UI 즉시 반응을 위해 deferred 값을 PDF 측에만 전달.
  // enabledSections 가 바뀌면 UI 는 즉시 갱신, PDFViewer / 다운로드 문서는 React 가
  // 한가할 때 (보통 한 프레임 뒤) 새 값으로 재생성된다.
  const deferredEnabledSections = useDeferredValue(enabledSections);

  // 토글 → PDFViewer iframe 재생성 진행 중 indicator.
  // 두 단계로 판정:
  //   (1) deferred 가 아직 catch-up 안 함 → 분명히 재생성 중
  //   (2) catch-up 직후에도 iframe 이 새 document 받아 렌더 끝낼 시간(IFRAME_SETTLE_MS) 필요
  // → 고정 timer 가 아니라 "deferred 격차 + 표시 마감 윈도우" 의 합으로 결정 (실 rebuild 길이에 자연스럽게 맞춤)
  const [isRebuilding, setIsRebuilding] = useState(false);
  const rebuildClearTimerRef = useRef<number | null>(null);
  useEffect(() => {
    const IFRAME_SETTLE_MS = 2500;
    const caughtUp = deferredEnabledSections === enabledSections;
    if (!caughtUp) {
      setIsRebuilding(true);
      if (rebuildClearTimerRef.current != null) {
        window.clearTimeout(rebuildClearTimerRef.current);
        rebuildClearTimerRef.current = null;
      }
      return;
    }
    if (!isRebuilding) return; // 정상 idle 상태 — 무시
    // deferred 가 막 catch-up → settling timer 시작
    if (rebuildClearTimerRef.current != null) window.clearTimeout(rebuildClearTimerRef.current);
    rebuildClearTimerRef.current = window.setTimeout(() => {
      setIsRebuilding(false);
      rebuildClearTimerRef.current = null;
    }, IFRAME_SETTLE_MS);
    return () => {
      if (rebuildClearTimerRef.current != null) {
        window.clearTimeout(rebuildClearTimerRef.current);
        rebuildClearTimerRef.current = null;
      }
    };
  }, [enabledSections, deferredEnabledSections, isRebuilding]);

  // 다운로드용 Report 엘리먼트 — 사주 + 선택 항목 변동 시에만 재생성
  const downloadFileName = useMemo(
    () => `보장분석_${reportWithSaju?.customer.name || 'report'}_${new Date().toISOString().slice(0, 10).replace(/-/g, '')}.pdf`,
    [reportWithSaju?.customer.name],
  );
  const downloadDocument = useMemo(
    () => (reportWithSaju ? <Report report={reportWithSaju} enabledSections={deferredEnabledSections} /> : null),
    [reportWithSaju, deferredEnabledSections],
  );
  const canGenerate = sajuReady && advancedReady && !!reportWithSaju && enabledSections.size > 0;

  // 사주 완료 후 1회 자동 저장 (PDF blob → POST /reports). 중복 방지 ref.
  // PreviewPanel 의 PDFViewer 가 완전히 paint 끝낼 시간을 확보하기 위해 10초 지연
  // (16-INDEX advanced 보고서는 ~50p 이라 PDFViewer paint 자체가 수 초 소요).
  // 동시 PDF 생성 시 메인 스레드 경쟁으로 미리보기가 "다시 paint 되는 것처럼" 보임 → 회피.
  // 자동 저장은 "전체 항목" 기준으로 한 번만 — 사용자가 패널을 만져도 보관용 원본은 풀 버전
  const savedRef = useRef(false);
  useEffect(() => {
    if (!sajuReady || !advancedReady || !reportWithSaju || savedRef.current) return;
    if (!state?.customer?.name || !state?.customer?.phone) return;
    savedRef.current = true;
    const archiveDelayMs = state?.analysisLevel === 'advanced' ? 12000 : 6000;
    const handle = setTimeout(async () => {
      try {
        const blob = await pdf(<Report report={reportWithSaju} />).toBlob();
        await plannerApi.reportArchive.upload({
          file: blob,
          customerName: state.customer.name!,
          customerPhone: stripPhoneNumber(state.customer.phone!),
          customerId: state.customer.customerId ?? null,
          reportType: state?.analysisLevel === 'advanced'
            ? 'AI · 빅데이터 기반 복합융질 퍼스널 멘토링 보고서'
            : 'AI · 빅데이터 기반 복합융질 보장분석 보고서',
        });
        // eslint-disable-next-line no-console
        console.log('[report-archive] 자동 저장 완료');
      } catch (e) {
        // 저장 실패는 미리보기/다운로드와 별개 — 조용히 경고 (savedRef true 라 재시도 X)
        // eslint-disable-next-line no-console
        console.warn('[report-archive] 자동 저장 실패', e);
      }
    }, archiveDelayMs);
    return () => clearTimeout(handle);
  }, [sajuReady, advancedReady, reportWithSaju, state]);

  return (
    <div className="fcid-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '설계 요청', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: 'AI 보험 분석', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: '보고서 출력' },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcid-content fcir-page-content">
        <PlannerPageHeader
          title="AI 보험분석 보고서 출력"
          subtitle="건강검진 + 보험계약 데이터로 PDF 보고서를 생성합니다."
          rightAction={
            canGenerate && downloadDocument ? (
              <PDFDownloadLink
                document={downloadDocument}
                fileName={downloadFileName}
                className="fcc-register-btn"
              >
                {({ loading }) => (
                  <>
                    <img src="/insurance-analysis/create.svg" alt="" className="fcc-register-btn-icon" />
                    <span>{loading ? 'PDF 생성 중...' : '보고서 다운로드'}</span>
                  </>
                )}
              </PDFDownloadLink>
            ) : (
              <button type="button" className="fcc-register-btn" disabled>
                <img src="/insurance-analysis/create.svg" alt="" className="fcc-register-btn-icon" />
                <span>보고서 다운로드</span>
              </button>
            )
          }
        />

        {!hasData && (
          <div className="fcid-card">
            <h2 className="fcid-card-title">데이터가 없습니다</h2>
            <p className="fcid-credit-desc">
              보고서를 생성하려면 먼저 건강검진 데이터를 가져와야 합니다.
            </p>
            <button
              type="button"
              className="fcid-credit-auth-btn"
              style={{ maxWidth: 240, marginTop: 16 }}
              onClick={() => navigate('/planner/claim/ai-analysis/design')}
            >
              데이터 연결 화면으로
            </button>
          </div>
        )}

        {/* baseReport 만 있으면 패널 + 로딩 표시. PDFViewer 는 reportWithSaju(ready 둘 다 OK) 일 때만 마운트. */}
        {hasData && baseReport && (
          <div className="fcir-layout">
            <aside className="fcid-card fcir-output-panel">
              <div className="fcir-output-header">
                <div>
                  <h2 className="fcid-card-title">출력 항목 설정</h2>
                  <p className="fcir-output-subtitle">
                    필요한 분석 항목만 선택해 맞춤형 보고서를 제작하세요.
                  </p>
                </div>
                <button
                  type="button"
                  className={`fcir-toggle-all ${allOn ? 'is-on' : ''}`}
                  onClick={toggleAll}
                >
                  {allOn ? '전체 해제' : '전체 선택'}
                </button>
              </div>

              <ul className="fcir-output-list">
                {SECTIONS
                  .filter((s) => state?.analysisLevel === 'advanced' || !ADVANCED_SECTION_KEYS.has(s.key))
                  .map((s) => {
                  const checked = enabledSections.has(s.key);
                  return (
                    <li key={s.key}>
                      <label className={`fcir-output-item ${checked ? 'is-checked' : ''}`}>
                        <input
                          type="checkbox"
                          checked={checked}
                          onChange={() => toggleSection(s.key)}
                        />
                        <span className="fcir-output-check" aria-hidden />
                        <span className="fcir-output-meta">
                          <span className="fcir-output-label">{s.label}</span>
                          <span className="fcir-output-desc">{s.desc}</span>
                        </span>
                        <span className="fcir-output-pages">{s.pages}p</span>
                      </label>
                    </li>
                  );
                })}
              </ul>

              <div className="fcir-output-footer">
                <span>{enabledSections.size}개 항목 선택</span>
              </div>
            </aside>

            <div className="fcid-card fcir-preview-card">
              <h2 className="fcid-card-title">미리보기</h2>
              {!sajuReady || !advancedReady || !reportWithSaju ? (
                <ReportLoadingState isAdvanced={state?.analysisLevel === 'advanced'} />
              ) : enabledSections.size === 0 ? (
                <div style={{ padding: 48, textAlign: 'center', color: 'var(--text-muted)' }}>
                  포함할 항목을 1개 이상 선택해 주세요.
                </div>
              ) : (
                <div className="fcir-preview-wrap">
                  {/* 토글 → PDF 재생성 진행 중 가운데 오버레이 + indeterminate 진행바 */}
                  {isRebuilding && (
                    <div className="fcir-rebuild-overlay" role="status" aria-live="polite">
                      <div className="fcir-rebuild-card">
                        <div className="fcir-rebuild-title">보고서를 다시 만드는 중이에요</div>
                        <div className="fcir-rebuild-desc">출력 항목 변경을 반영하고 있어요.</div>
                        <div className="fcir-rebuild-bar">
                          <div className="fcir-rebuild-bar-track" />
                        </div>
                      </div>
                    </div>
                  )}
                  <ReportPreviewPanel
                    report={reportWithSaju}
                    enriching={false}
                    enabledSections={deferredEnabledSections}
                  />
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
