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

interface SectionOption {
  key: ReportSectionKey;
  label: string;
  desc: string;
  pages: number;
}

const SECTIONS: SectionOption[] = [
  { key: 'holdings',    label: '보유계약 리스트',           desc: '보유계약 요약 + 상세',           pages: 8 },
  { key: 'treatment',   label: '진료 및 투약 내역',         desc: '병원 방문 + 처방약 동선',        pages: 2 },
  { key: 'bioAge',      label: '생체나이 분석',             desc: '건강검진 기반 생체나이',         pages: 2 },
  { key: 'overall',     label: '종합 분석',                 desc: '질병·암·의료비·노후',           pages: 5 },
  { key: 'health',      label: '건강분석 (정밀 검진 추천)', desc: '검진 우선순위 추천',             pages: 2 },
  { key: 'diseaseRisk', label: '질병 위험도 & 보장 분석',  desc: '9종 질병별 분석',                pages: 10 },
  { key: 'cancerRisk',  label: '암 위험도 & 보장 분석',    desc: '10종 암별 분석',                 pages: 11 },
  { key: 'recommended', label: '이번달 추천 상품',          desc: '부족 담보 기반 추천',            pages: 2 },
  { key: 'saju',        label: '사주풀이',                  desc: '연간 운세 분석',                 pages: 2 },
  { key: 'appendix',    label: '부록',                      desc: '통계 · 약관 참고자료',           pages: 3 },
];

const FIXED_PAGES = 4; // 표지 + 소개 + 위험도 가이드 + 목차

// PlannerInsuranceDesign 에서 보고서 생성하기 버튼 누를 때 넘기는 state 형태.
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
  };
}

const SAJU_TIMEOUT_MS = 15_000;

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
      customer: state.customer ?? {},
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

  const reportWithSaju: InsuranceReport | null = useMemo(() => {
    if (!baseReport) return null;
    if (!saju) return baseReport;
    return { ...baseReport, estimates: { ...baseReport.estimates, saju } };
  }, [baseReport, saju]);

  // 출력 항목 — 초기 전체 선택, 사용자가 토글하면 해당 INDEX만 PDF 에 포함
  const [enabledSections, setEnabledSections] = useState<Set<ReportSectionKey>>(
    () => new Set(ALL_SECTION_KEYS),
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

  // 다운로드용 Report 엘리먼트 — 사주 + 선택 항목 변동 시에만 재생성
  const downloadFileName = useMemo(
    () => `보장분석_${reportWithSaju?.customer.name || 'report'}_${new Date().toISOString().slice(0, 10).replace(/-/g, '')}.pdf`,
    [reportWithSaju?.customer.name],
  );
  const downloadDocument = useMemo(
    () => (reportWithSaju ? <Report report={reportWithSaju} enabledSections={deferredEnabledSections} /> : null),
    [reportWithSaju, deferredEnabledSections],
  );
  const canGenerate = sajuReady && !!reportWithSaju && enabledSections.size > 0;

  // 사주 완료 후 1회 자동 저장 (PDF blob → POST /reports). 중복 방지 ref.
  // PreviewPanel 의 PDFViewer 가 먼저 자리 잡도록 3초 지연 — 동시 PDF 생성 시 메인 스레드
  // 경쟁으로 미리보기/다운로드가 지연되는 문제 회피.
  // 자동 저장은 "전체 항목" 기준으로 한 번만 — 사용자가 패널을 만져도 보관용 원본은 풀 버전
  const savedRef = useRef(false);
  useEffect(() => {
    if (!sajuReady || !reportWithSaju || savedRef.current) return;
    if (!state?.customer?.name || !state?.customer?.phone) return;
    savedRef.current = true;
    const handle = setTimeout(async () => {
      try {
        const blob = await pdf(<Report report={reportWithSaju} />).toBlob();
        await plannerApi.reportArchive.upload({
          file: blob,
          customerName: state.customer.name!,
          customerPhone: stripPhoneNumber(state.customer.phone!),
          customerId: state.customer.customerId ?? null,
          reportType: 'AI보험분석',
        });
        // eslint-disable-next-line no-console
        console.log('[report-archive] 자동 저장 완료');
      } catch (e) {
        // 저장 실패는 미리보기/다운로드와 별개 — 조용히 경고 (savedRef true 라 재시도 X)
        // eslint-disable-next-line no-console
        console.warn('[report-archive] 자동 저장 실패', e);
      }
    }, 3000);
    return () => clearTimeout(handle);
  }, [sajuReady, reportWithSaju, state]);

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
                    <span>{loading ? 'PDF 생성 중...' : '보고서 생성하기'}</span>
                  </>
                )}
              </PDFDownloadLink>
            ) : (
              <button type="button" className="fcc-register-btn" disabled>
                <img src="/insurance-analysis/create.svg" alt="" className="fcc-register-btn-icon" />
                <span>보고서 생성하기</span>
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

        {hasData && reportWithSaju && (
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
                {SECTIONS.map((s) => {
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
                <strong>예상 페이지: {estimatedPages}p</strong>
              </div>
            </aside>

            <div className="fcid-card fcir-preview-card">
              <h2 className="fcid-card-title">미리보기</h2>
              {!sajuReady ? (
                <div style={{ padding: 48, textAlign: 'center', color: 'var(--text-muted)' }}>
                  보고서를 생성중입니다... (최대 15초)
                </div>
              ) : enabledSections.size === 0 ? (
                <div style={{ padding: 48, textAlign: 'center', color: 'var(--text-muted)' }}>
                  포함할 항목을 1개 이상 선택해 주세요.
                </div>
              ) : (
                <ReportPreviewPanel
                  report={reportWithSaju}
                  enriching={false}
                  enabledSections={deferredEnabledSections}
                />
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
